import 'package:meta/meta.dart';

import 'cancellation_token.dart';
import 'lsp_connection.dart';

/// Context object provided to every LSP middleware, request, and notification
/// handler.
///
/// [LspRequest] carries metadata about the incoming message and provides
/// access to cancellation handling, dependency resolution, and the
/// underlying [LspConnection].
///
/// Middleware may rewrite [params] before calling `next`. Once the target
/// handler begins running the request is sealed and further writes throw a
/// [StateError].
final class LspRequest {
  LspRequest({
    required this.method,
    required this.cancellationToken,
    required this.connection,
    this.id,
    Object? params,
  }) : _params = params;

  /// The LSP method name (e.g. `'textDocument/completion'`).
  final String method;

  /// Token for handling client-side request cancellation.
  ///
  /// For notifications this is [CancellationToken.noop].
  final CancellationToken cancellationToken;

  /// The JSON-RPC 2.0 request ID, or `null` for notifications.
  final Object? id;

  /// The raw JSON parameters of the request or notification.
  ///
  /// This is the unprocessed value from the JSON-RPC `params` field — a [Map],
  /// [List], or `null` depending on the method. Middleware may rewrite this
  /// before calling `next`; once the target handler begins running the request
  /// is sealed and further writes throw a [StateError].
  Object? get params => _params;
  set params(Object? value) {
    if (_sealed) {
      throw StateError(
        'LspRequest.params is read-only once the handler runs — rewrite '
        'params from middleware before calling next().',
      );
    }
    assert(
      value == null || value is Map || value is List,
      'LSP params must be a Map, List, or null.',
    );
    _params = value;
  }

  /// Returns `true` if this is a notification (no request ID).
  bool get isNotification => id == null;

  /// The underlying connection that received this request.
  final LspConnection connection;

  /// Resolves a dependency registered on the connection.
  ///
  /// Throws [StateError] if no service of type [T] is registered.
  /// Prefer [tryResolve] when the service may not be present.
  T resolve<T extends Object>() => connection.resolve<T>();

  /// Tries to resolve a dependency registered on the connection.
  ///
  /// Returns `null` if no service of type [T] is registered.
  T? tryResolve<T extends Object>() => connection.tryResolve<T>();

  Object? _params;
  var _sealed = false;

  /// Seals the request so [params] can no longer be rewritten.
  ///
  /// Called by the dispatcher at the point the target handler begins running,
  /// in every dispatch path, so the params-rewrite hook stays confined to the
  /// middleware phase. Not intended for use outside this package.
  @internal
  void seal() => _sealed = true;
}
