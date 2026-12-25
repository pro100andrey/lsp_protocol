import 'dart:async';
import 'dart:collection';

import 'package:meta/meta.dart';
import 'package:stream_channel/stream_channel.dart';

import '../../pro_lsp.dart' show LspServer;
import '../generated/models/methods.dart';
import 'cancellation_token.dart';
import 'json_rpc_peer.dart';
import 'lsp_exception.dart';
import 'lsp_request.dart';
import 'lsp_state.dart';
import 'middleware.dart';

/// Signature for multicast notification handlers.
typedef LspNotificationHandler =
    FutureOr<void> Function(Object? params, LspRequest context);

/// Signature for request handlers.
typedef LspRequestHandler =
    FutureOr<Object?> Function(Object? params, LspRequest context);

/// Low-level LSP connection backed by an internal JSON-RPC 2.0 peer.
///
/// Wraps a [StreamChannel<Object?>] carrying JSON-RPC 2.0 messages and exposes
/// typed helpers for registering method handlers and sending outgoing messages.
///
/// ## Lifecycle
///
/// The connection progresses through the following states:
///
/// 1. [LspState.uninitialized] — initial state
/// 2. [LspState.initializing] — `initialize` request in flight
/// 3. [LspState.initialized] — `initialize` completed
/// 4. [LspState.shuttingDown] — `shutdown` request in flight
/// 5. [LspState.exited] — `exit` notification sent/received
///
/// State transitions are enforced by [_verifyState] according to [role].
///
/// ## Cancellation
///
/// Request cancellation is tracked via [CancellationToken] instances created
/// per request using the exact JSON-RPC wire ID (including parameterless
/// requests such as `shutdown` and `workspace/*/refresh`).
///
/// ## Services
///
/// [LspConnection] provides a simple service container via [register],
/// [resolve], and [tryResolve]. Services are available to all handlers
/// and middlewares registered on this connection.
///
/// ## Middleware
///
/// Middlewares added via [addMiddleware] wrap all request and notification
/// handlers. They are composed via [composeMiddlewares] and receive the same
/// [LspRequest] context as handlers.
///
/// ## Multicast Notifications
///
/// Notifications support multiple handlers. Each call to
/// [registerNotificationHandler] adds a handler, and all registered handlers
/// are invoked sequentially. Removing the last handler and later registering a
/// new one works cleanly.
///
/// [LspConnection] is the single dependency injected into all generated
/// handler and sender classes. You rarely interact with it directly — the
/// typed [LspServer] / `LspClient` API is the preferred entry point.
final class LspConnection {
  LspConnection(StreamChannel<Object?> channel, {this.role = .server}) {
    _peer = JsonRpcPeer(
      channel,
      onRequest: _handleIncomingRequest,
      onNotification: _handleIncomingNotification,
      onCancelRequest: _cancelRequest,
      onError: (error, stackTrace) => onError?.call(error, stackTrace),
    );

    // Register $/cancelRequest handler so incoming cancellations are not
    // treated as unknown notifications and can still be observed if needed.
    registerNotificationHandler(
      NotificationMethod.cancelRequest,
      (params, context) {},
    );
  }

  /// Protocol role governing state-machine validation rules.
  final LspRole role;

  late final JsonRpcPeer _peer;

  /// The set of LSP methods that currently have a registered handler.
  Set<LSPMethod> get registeredMethods =>
      UnmodifiableSetView(_registeredMethods);

  final Set<LSPMethod> _registeredMethods = {};
  final Map<String, ({LSPMethod method, LspRequestHandler handler})>
  _requestHandlers = {};
  final Map<String, ({LSPMethod method, List<LspNotificationHandler> handlers})>
  _notificationHandlers = {};

  /// Simple service container mapping types to their implementations.
  final Map<Type, Object> _services = {};

  /// Registers a service in the connection context.
  void register<T extends Object>(T service) {
    _services[T] = service;
  }

  /// Resolves a registered service. Throws [StateError] if not found.
  T resolve<T extends Object>() {
    final service = _services[T];
    if (service == null) {
      throw StateError('Service of type $T is not registered.');
    }

    return service as T;
  }

  /// Tries to resolve a registered service, returns `null` if not found.
  T? tryResolve<T extends Object>() => _services[T] as T?;

  // Lifecycle & State

  LspState _state = .uninitialized;

  /// Gets the current lifecycle state of this connection.
  LspState get state => _state;

  /// Validates that incoming [method] is allowed in the current [_state] for
  /// this connection's [role].
  void _verifyState(LSPMethod method, {required bool isNotification}) {
    if (isNotification) {
      final allowed = switch (role) {
        .server =>
          method is NotificationMethod && _state.isNotificationAllowed(method),
        .client =>
          method is NotificationMethod &&
              _state.isClientNotificationAllowed(method),
      };
      // Custom (non-spec) notifications are allowed once initialized.
      if (allowed ||
          (method is! NotificationMethod && _state == .initialized)) {
        return;
      }
      throw LspException.invalidRequest(
        'Notification ${method.value} is not allowed in state $_state',
      );
    }

    final allowed = switch (role) {
      .server => method is RequestMethod && _state.isRequestAllowed(method),
      .client =>
        method is RequestMethod && _state.isClientRequestAllowed(method),
    };
    // Custom (non-spec) requests are allowed once initialized.
    if (allowed || (method is! RequestMethod && _state == .initialized)) {
      return;
    }
    if (_state == .uninitialized || _state == .initializing) {
      throw LspException.serverNotInitialized(
        'Server is not initialized. Request: ${method.value}',
      );
    }
    throw LspException.invalidRequest(
      'Request ${method.value} is not allowed in state $_state',
    );
  }

  /// Marks this connection [LspState.initialized] manually.
  ///
  /// When [role] is [LspRole.client], outgoing `initialize` automatically
  /// transitions the state machine, so this is only needed when driving a
  /// custom handshake without calling `sendRequest(RequestMethod.initialize)`.
  void markInitialized() => _state = .initialized;

  // Middleware & Error Handling

  final List<LspMiddleware> _middlewares = [];
  Future<Object?> Function(LspRequest request, LspNext target)?
  _compiledMiddlewares;

  /// Gets an unmodifiable list of registered middlewares.
  List<LspMiddleware> get middlewares => List.unmodifiable(_middlewares);

  /// Adds a middleware to this connection.
  void addMiddleware(LspMiddleware middleware) {
    _middlewares.add(middleware);
    _rebuildMiddlewareChain();
  }

  void _rebuildMiddlewareChain() {
    if (_middlewares.isEmpty) {
      _compiledMiddlewares = null;
      return;
    }
    Future<Object?> chain(LspRequest request, LspNext target) =>
        target(request);
    var current = chain;
    for (var i = _middlewares.length - 1; i >= 0; i--) {
      final mw = _middlewares[i];
      final nextChain = current;
      current = (request, target) =>
          mw(request, (nextReq) => nextChain(nextReq, target));
    }
    _compiledMiddlewares = current;
  }

  /// Optional error callback to intercept unhandled exceptions.
  void Function(Object error, StackTrace stackTrace)? onError;

  // Cancellation Tracking

  final _activeCancellations = <Object, CancellationToken>{};

  /// Number of currently active incoming requests tracked for cancellation.
  @visibleForTesting
  int get activeRequestCount => _activeCancellations.length;

  /// Number of pending outgoing requests awaiting a peer response.
  @visibleForTesting
  int get pendingOutgoingRequestCount => _peer.pendingOutgoingRequestCount;

  void _cancelRequest(Object id) {
    _activeCancellations[id]?.cancel();
  }

  // Handler registration

  /// Registers a handler for an LSP *request* (replaces any previous handler).
  void registerRequestHandler(
    RequestMethod method,
    LspRequestHandler handler,
  ) => _registerRequestHandler(method, handler);

  /// Registers a handler for a *custom* (non-spec) request method.
  void registerCustomRequestHandler(
    LSPMethod method,
    LspRequestHandler handler,
  ) => _registerRequestHandler(method, handler);

  void _registerRequestHandler(LSPMethod method, LspRequestHandler handler) {
    _registeredMethods.add(method);
    _requestHandlers[method.value] = (method: method, handler: handler);
  }

  /// Registers a handler for an LSP *notification*.
  ///
  /// Supports multicast; returns a function that unregisters this handler.
  void Function() registerNotificationHandler(
    NotificationMethod method,
    LspNotificationHandler handler,
  ) => _registerNotificationHandler(method, handler);

  /// Registers a handler for a *custom* (non-spec) notification method.
  ///
  /// Supports multicast; returns a function that unregisters this handler.
  void Function() registerCustomNotificationHandler(
    LSPMethod method,
    LspNotificationHandler handler,
  ) => _registerNotificationHandler(method, handler);

  void Function() _registerNotificationHandler(
    LSPMethod method,
    LspNotificationHandler handler,
  ) {
    final methodStr = method.value;
    _registeredMethods.add(method);

    final entry = _notificationHandlers[methodStr];
    _notificationHandlers[methodStr] = (
      method: method,
      handlers: entry == null ? [handler] : [...entry.handlers, handler],
    );

    return () {
      final current = _notificationHandlers[methodStr];
      if (current != null) {
        final next = List<LspNotificationHandler>.of(current.handlers)
          ..remove(handler);
        if (next.isEmpty) {
          _notificationHandlers.remove(methodStr);
          _registeredMethods.remove(method);
        } else {
          _notificationHandlers[methodStr] = (
            method: current.method,
            handlers: next,
          );
        }
      }
    };
  }

  // Incoming dispatch

  Future<Object?> _handleIncomingRequest(
    String methodStr,
    Object requestId,
    Object? rawVal,
  ) async {
    final entry = _requestHandlers[methodStr];
    if (entry == null) {
      throw LspException.methodNotFound('Method not found: $methodStr');
    }

    final method = entry.method;
    final handler = entry.handler;
    if (_activeCancellations.containsKey(requestId)) {
      throw LspException.invalidRequest(
        'Duplicate in-flight request id: $requestId',
      );
    }
    final token = CancellationToken();
    _activeCancellations[requestId] = token;

    final context = LspRequest(
      method: methodStr,
      cancellationToken: token,
      id: requestId,
      connection: this,
      params: rawVal,
    );

    var transitioned = false;
    try {
      _verifyState(method, isNotification: false);

      if (role == .server) {
        final nextState = switch (method) {
          RequestMethod.initialize => LspState.initializing,
          RequestMethod.shutdown => LspState.shuttingDown,
          _ => _state,
        };
        if (nextState != _state) {
          _state = nextState;
          transitioned = true;
        }
      }

      final response = await runZoned(
        () {
          final runner = _compiledMiddlewares;
          if (runner == null) {
            context.seal();
            return handler(context.params, context);
          }

          // Middleware and the handler share one request context: whatever
          // flows through `next` is exactly what the handler receives. The
          // request is sealed at handler entry so params can only be rewritten
          // during the middleware phase, before `next`.
          return runner(
            context,
            (req) => Future<Object?>.sync(() {
              req.seal();
              return handler(req.params, req);
            }),
          );
        },
        zoneValues: {#cancellationToken: token},
      );

      if (role == .server && method == RequestMethod.initialize) {
        _state = .initialized;
      }

      return response;
    } on LspException {
      if (transitioned) {
        _revertStateOnFailure(method);
      }
      rethrow;
    } on Object {
      if (transitioned) {
        _revertStateOnFailure(method);
      }
      rethrow;
    } finally {
      if (identical(_activeCancellations[requestId], token)) {
        _activeCancellations.remove(requestId);
      }
      token.dispose();
    }
  }

  Future<void> _handleIncomingNotification(
    String methodStr,
    Object? rawVal,
  ) async {
    final entry = _notificationHandlers[methodStr];
    if (entry == null) {
      return;
    }

    final method = entry.method;
    // Copy-on-write lists in _notificationHandlers mean we can iterate
    // entry.handlers directly without copying on the hot path.
    final handlers = entry.handlers;
    final context = LspRequest(
      method: methodStr,
      cancellationToken: CancellationToken.noop,
      connection: this,
      params: rawVal,
    );

    try {
      _verifyState(method, isNotification: true);

      if (role == .server && method == NotificationMethod.exit) {
        _state = .exited;
      }

      final runner = _compiledMiddlewares;
      if (runner == null) {
        context.seal();
        await _runNotificationHandlers(handlers, context.params, context);
      } else {
        await runner(context, (req) async {
          // Multicast handlers share one sealed request; params can't be
          // rewritten between them.
          req.seal();
          await _runNotificationHandlers(handlers, req.params, req);
          return null;
        });
      }

      if (role == .server && method == NotificationMethod.exit) {
        await close();
      }
    } on LspException catch (e, stackTrace) {
      onError?.call(e, stackTrace);
    } on Object catch (e, stackTrace) {
      onError?.call(e, stackTrace);
    }
  }

  Future<void> _runNotificationHandlers(
    List<LspNotificationHandler> handlers,
    Object? params,
    LspRequest context,
  ) async {
    for (final h in handlers) {
      try {
        await h(params, context);
      } on Object catch (e, stackTrace) {
        onError?.call(e, stackTrace);
      }
    }
  }

  // Outgoing

  /// Sends a notification to the peer (no response expected).
  void sendNotification(NotificationMethod method, [Object? params]) {
    if (role == .client && method == NotificationMethod.exit) {
      _state = .exited;
    }
    _peer.sendNotification(method.value, params);
  }

  /// Sends a *custom* (non-spec) notification by its wire [method] name.
  void sendCustomNotification(String method, [Object? params]) =>
      _peer.sendNotification(method, params);

  /// Sends a request to the peer and returns the decoded response value.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort automatically after a duration. Peer error responses
  /// surface as [LspException].
  Future<Object?> sendRequest(
    RequestMethod method,
    Object? params, {
    CancellationToken? token,
    Duration? timeout,
  }) => _sendRequest(method.value, params, token: token, timeout: timeout);

  /// Sends a *custom* (non-spec) request by its wire [method] name.
  Future<Object?> sendCustomRequest(
    String method,
    Object? params, {
    CancellationToken? token,
    Duration? timeout,
  }) => _sendRequest(method, params, token: token, timeout: timeout);

  Future<Object?> _sendRequest(
    String method,
    Object? params, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    final isClientInit =
        role == .client && method == RequestMethod.initialize.value;
    final isClientShutdown =
        role == .client && method == RequestMethod.shutdown.value;

    if (isClientInit) {
      _state = .initializing;
    } else if (isClientShutdown) {
      _state = .shuttingDown;
    }

    final (:id, response: responseFuture) = _peer.sendRequest(method, params);

    StreamSubscription<void>? cancelSub;
    if (token != null) {
      if (token.isCancelled) {
        _sendCancel(id);
      } else {
        cancelSub = token.onCancelled.listen((_) => _sendCancel(id));
      }
    }

    try {
      final result = timeout == null
          ? await responseFuture
          : await responseFuture.timeout(
              timeout,
              onTimeout: () {
                _peer.abandonRequest(id);
                _sendCancel(id);
                throw LspException.requestCancelled(
                  'Request $method timed out after $timeout',
                );
              },
            );

      if (isClientInit) {
        _state = .initialized;
      }
      return result;
    } on Object {
      if (isClientInit && _state == .initializing) {
        _state = .uninitialized;
      } else if (isClientShutdown && _state == .shuttingDown) {
        _state = .initialized;
      }
      rethrow;
    } finally {
      await cancelSub?.cancel();
    }
  }

  void _sendCancel(Object id) {
    if (_closed) {
      return;
    }
    _peer.sendNotification(NotificationMethod.cancelRequest.value, {
      'id': id,
    });
  }

  // Lifecycle

  var _closed = false;
  Future<void>? _closeFuture;

  /// Starts processing incoming messages. Returns when the channel closes.
  Future<void> listen() => _peer.listen();

  /// Closes the underlying channel and stops processing. Idempotent.
  Future<void> close() => _closeFuture ??= _close();

  Future<void> _close() {
    _closed = true;
    _activeCancellations.clear();
    _requestHandlers.clear();
    _notificationHandlers.clear();
    _registeredMethods.clear();
    _middlewares.clear();
    _compiledMiddlewares = null;
    _services.clear();
    return _peer.close();
  }

  void _revertStateOnFailure(LSPMethod method) {
    if (role != .server) {
      return;
    }
    if (method == RequestMethod.initialize) {
      _state = .uninitialized;
    } else if (method == RequestMethod.shutdown) {
      _state = .initialized;
    }
  }
}
