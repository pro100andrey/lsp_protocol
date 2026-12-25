import 'dart:async';

import 'package:meta/meta.dart';
import 'package:stream_channel/stream_channel.dart';

import 'lsp_exception.dart';

/// Handler invoked for an incoming JSON-RPC 2.0 request (has an `id`).
typedef JsonRpcRequestHandler =
    Future<Object?> Function(String method, Object id, Object? params);

/// Handler invoked for an incoming JSON-RPC 2.0 notification (no `id`).
typedef JsonRpcNotificationHandler =
    Future<void> Function(String method, Object? params);

/// Lightweight, dependency-free JSON-RPC 2.0 transport peer over a
/// [StreamChannel<Object?>].
///
/// Unlike `package:json_rpc_2`, this peer:
/// - Passes the exact wire `id` directly to request handlers (including for
///   parameterless requests like `shutdown` and `workspace/*/refresh`).
/// - Handles `$/cancelRequest` immediately before dispatching sibling items.
/// - Converts stream [FormatException] errors (from byte-framing JSON/UTF-8
///   decoding failures) into JSON-RPC `-32700 Parse error` responses.
/// - Supports cleanly overriding request handlers and re-registering
///   notification dispatchers after removal.
/// - Preserves [LspException.data] verbatim without injecting a `request` key.
@internal
final class JsonRpcPeer {
  JsonRpcPeer(
    this._channel, {
    required this.onRequest,
    required this.onNotification,
    this.onCancelRequest,
    this.onError,
  });

  final StreamChannel<Object?> _channel;
  final JsonRpcRequestHandler onRequest;
  final JsonRpcNotificationHandler onNotification;
  final void Function(Object cancelId)? onCancelRequest;
  final void Function(Object error, StackTrace stackTrace)? onError;

  final _pendingRequests = <Object, Completer<Object?>>{};
  final _doneCompleter = Completer<void>();

  var _nextOutgoingId = 0;
  var _listening = false;
  var _closed = false;
  Future<void>? _closeFuture;
  StreamSubscription<Object?>? _subscription;

  static const _cancelMethod = r'$/cancelRequest';

  /// Starts reading incoming messages from the channel.
  ///
  /// Returns a future that completes when the channel closes or [close] is
  /// called.
  Future<void> listen() {
    if (_closed) {
      return _doneCompleter.future;
    }
    if (_listening) {
      throw StateError('JsonRpcPeer is already listening.');
    }
    _listening = true;

    _subscription = _channel.stream.listen(
      _handleIncoming,
      onError: _handleStreamError,
      onDone: () => unawaited(close()),
    );

    return _doneCompleter.future;
  }

  /// Sends a JSON-RPC 2.0 notification (no response expected).
  void sendNotification(String method, [Object? params]) {
    if (_closed) {
      return;
    }
    _send(<String, Object?>{
      'jsonrpc': '2.0',
      'method': method,
      'params': ?params,
    });
  }

  /// Sends a JSON-RPC 2.0 request and returns the allocated wire id alongside
  /// the response [Future].
  ({Object id, Future<Object?> response}) sendRequest(
    String method, [
    Object? params,
  ]) {
    final id = _nextOutgoingId++;
    if (_closed) {
      return (
        id: id,
        response: Future<Object?>.error(
          LspException.internalError('Connection is closed.'),
        ),
      );
    }

    final completer = Completer<Object?>();
    _pendingRequests[id] = completer;

    _send(<String, Object?>{
      'jsonrpc': '2.0',
      'id': id,
      'method': method,
      'params': ?params,
    });

    return (id: id, response: completer.future);
  }

  /// Drops a pending outgoing request (e.g. after a local timeout) so its
  /// [Completer] is released and never leaks.
  void abandonRequest(Object id) {
    _pendingRequests.remove(id);
  }

  /// Number of pending outgoing requests awaiting a peer response.
  int get pendingOutgoingRequestCount => _pendingRequests.length;

  /// Closes the peer and underlying channel sink. Idempotent.
  Future<void> close() => _closeFuture ??= _close();

  Future<void> _close() async {
    _closed = true;

    if (_pendingRequests.isNotEmpty) {
      final pending = _pendingRequests.values.toList(growable: false);
      _pendingRequests.clear();
      final err = LspException.internalError(
        'Connection closed before response was received.',
      );
      for (final completer in pending) {
        if (!completer.isCompleted) {
          completer.completeError(err);
        }
      }
    }

    await _subscription?.cancel();
    _subscription = null;

    // Do not await sink.close() unconditionally: on an in-memory
    // StreamChannelController whose remote stream has no listener (common in
    // unit tests and early teardown), sink.close() waits forever for the
    // remote side to subscribe. Still close the sink immediately and route any
    // asynchronous errors through onError.
    unawaited(
      Future<void>.sync(_channel.sink.close).catchError(
        (Object e, StackTrace st) {
          onError?.call(e, st);
        },
      ),
    );

    if (!_doneCompleter.isCompleted) {
      _doneCompleter.complete();
    }
  }

  void _send(Object message) {
    if (_closed) {
      return;
    }
    _channel.sink.add(message);
  }

  void _sendError(
    Object? id,
    int code,
    String message, [
    Object? data,
  ]) {
    _send(_errorResponse(id, code, message, data));
  }

  static Map<String, Object?> _errorResponse(
    Object? id,
    int code,
    String message, [
    Object? data,
  ]) => <String, Object?>{
    'jsonrpc': '2.0',
    'id': id,
    'error': <String, Object?>{
      'code': code,
      'message': message,
      'data': ?data,
    },
  };

  static Map<String, Object?> _resultResponse(Object id, Object? result) =>
      <String, Object?>{
        'jsonrpc': '2.0',
        'id': id,
        'result': result,
      };

  void _handleStreamError(Object error, StackTrace stackTrace) {
    if (_closed) {
      return;
    }
    if (error is FormatException) {
      _sendError(null, LspErrorCodes.parseError, 'Parse error: $error');
    }
    onError?.call(error, stackTrace);
  }

  void _handleIncoming(Object? event) {
    if (_closed) {
      return;
    }

    if (event is List) {
      if (event.isEmpty) {
        _sendError(null, LspErrorCodes.invalidRequest, 'Empty batch request.');
        return;
      }
      unawaited(_handleBatch(event));
      return;
    }

    if (event is Map) {
      final responseFuture = _handleMessage(event, interceptCancel: true);
      if (responseFuture != null) {
        unawaited(
          responseFuture.then((response) {
            if (response != null) {
              _send(response);
            }
          }),
        );
      }
      return;
    }

    _sendError(
      null,
      LspErrorCodes.invalidRequest,
      'Invalid JSON-RPC message: expected an object or array.',
    );
  }

  Future<void> _handleBatch(List<Object?> items) async {
    // First pass: trigger any $/cancelRequest notifications in the batch so
    // cancellation tokens fire immediately without waiting for sibling items.
    for (final item in items) {
      if (item is Map) {
        _maybeCancel(item);
      }
    }

    final responseFutures = <Future<Map<String, Object?>?>>[];
    for (final item in items) {
      if (item is! Map) {
        responseFutures.add(
          Future.value(
            _errorResponse(
              null,
              LspErrorCodes.invalidRequest,
              'Invalid JSON-RPC batch element: expected an object.',
            ),
          ),
        );
        continue;
      }
      final future = _handleMessage(item, interceptCancel: false);
      if (future != null) {
        responseFutures.add(future);
      }
    }

    if (responseFutures.isEmpty) {
      return;
    }

    final responses = await Future.wait(responseFutures);
    final nonNull = <Map<String, Object?>>[
      for (final r in responses) ?r,
    ];
    if (nonNull.isNotEmpty) {
      _send(nonNull);
    }
  }

  /// Handles a single JSON-RPC object.
  ///
  /// Returns a future resolving to the response object (for requests or invalid
  /// request errors), or `null` for notifications and incoming responses.
  Future<Map<String, Object?>?>? _handleMessage(
    Map<Object?, Object?> message, {
    required bool interceptCancel,
  }) {
    // Check if this is an incoming Response (no 'method', has 'result'/'error').
    if (!message.containsKey('method') &&
        (message.containsKey('result') || message.containsKey('error'))) {
      _handleResponse(message);
      return null;
    }

    if (message['jsonrpc'] != '2.0') {
      return Future.value(
        _errorResponse(
          null,
          LspErrorCodes.invalidRequest,
          'Invalid JSON-RPC version: expected "2.0".',
        ),
      );
    }

    final method = message['method'];
    if (method is! String) {
      return Future.value(
        _errorResponse(
          null,
          LspErrorCodes.invalidRequest,
          'Invalid JSON-RPC request: "method" must be a string.',
        ),
      );
    }

    final params = message['params'];
    final hasId = message.containsKey('id');

    if (hasId) {
      return switch (message['id']) {
        final String id => _dispatchRequest(method, id, params),
        final num id => _dispatchRequest(method, id, params),
        _ => Future.value(
          _errorResponse(
            null,
            LspErrorCodes.invalidRequest,
            'Invalid JSON-RPC request id: expected string or number.',
          ),
        ),
      };
    }

    // Notification.
    if (interceptCancel) {
      _maybeCancel(message);
    }
    unawaited(onNotification(method, params));
    return null;
  }

  void _maybeCancel(Map<Object?, Object?> message) {
    if (message['jsonrpc'] != '2.0') {
      return;
    }
    if (message case {
      'method': _cancelMethod,
      'params': {'id': final Object cancelId},
    } when !message.containsKey('id')) {
      onCancelRequest?.call(cancelId);
    }
  }

  void _handleResponse(Map<Object?, Object?> message) {
    final id = message['id'];
    if (id == null) {
      return;
    }
    final completer = _pendingRequests.remove(id);
    if (completer == null || completer.isCompleted) {
      return;
    }

    if (message.containsKey('error') && message['error'] != null) {
      final errorObj = message['error'];
      if (errorObj is Map) {
        final code = errorObj['code'];
        final msg = errorObj['message'];
        completer.completeError(
          LspException(
            code is int ? code : LspErrorCodes.internalError,
            msg is String ? msg : 'Unknown error',
            errorObj['data'],
          ),
        );
      } else {
        completer.completeError(
          LspException.internalError('Malformed error response: $errorObj'),
        );
      }
      return;
    }

    completer.complete(message['result']);
  }

  Future<Map<String, Object?>?> _dispatchRequest(
    String method,
    Object id,
    Object? params,
  ) async {
    try {
      final result = await onRequest(method, id, params);
      return _resultResponse(id, result);
    } on LspException catch (e) {
      return _errorResponse(id, e.code, e.message, e.data);
    } on Object catch (e, stackTrace) {
      onError?.call(e, stackTrace);
      return _errorResponse(
        id,
        LspErrorCodes.internalError,
        'Internal error processing request: $e',
      );
    }
  }
}
