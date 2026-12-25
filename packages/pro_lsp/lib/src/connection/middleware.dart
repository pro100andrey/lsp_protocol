import 'dart:async';

import 'package:meta/meta.dart';

import 'lsp_request.dart';

/// Represents an incoming LSP request or notification as seen by middleware.
///
/// [LspIncomingRequest] carries the method name, raw JSON parameters, request
/// ID, and optional [LspRequest] [context] (providing access to cancellation
/// tokens and the connection's DI container).
///
/// ## Usage in Middleware
///
/// ```dart
/// class LoggingMiddleware implements LspMiddleware {
///   @override
///   Future<Object?> call(LspIncomingRequest request, LspNext next) {
///     final logger = request.tryResolve<MyLogger>();
///     logger?.info('Handling: ${request.method}');
///     return next(request);
///   }
/// }
/// ```
final class LspIncomingRequest {
  LspIncomingRequest({
    required this.method,
    required this.params,
    this.requestId,
    this.context,
  });

  /// The JSON-RPC method name (e.g. `'textDocument/completion'`).
  final String method;

  /// The raw JSON parameters of the request/notification.
  ///
  /// This is the unprocessed value from the JSON-RPC `params` field.
  /// It may be a [Map], [List], scalar, or `null` depending on the method.
  final Object? params;

  /// The JSON-RPC request ID, or `null` for notifications.
  ///
  /// Request IDs are used to correlate requests with responses and
  /// cancellation notifications.
  final Object? requestId;

  /// The underlying request context, when dispatched through `LspConnection`.
  ///
  /// Provides access to the connection's service container and cancellation
  /// token. May be `null` in unit tests that invoke [composeMiddlewares]
  /// directly.
  final LspRequest? context;

  /// Returns `true` if this message is a notification (no request ID).
  bool get isNotification =>
      context != null ? context!.isNotification : requestId == null;

  /// Resolves a dependency registered on the connection.
  ///
  /// Throws [StateError] if [context] is `null` or no service of type [T] is
  /// registered. Prefer [tryResolve] when the service may not be present.
  T resolve<T extends Object>() {
    final ctx = context;
    if (ctx == null) {
      throw StateError(
        'Cannot resolve service $T: LspIncomingRequest has no context.',
      );
    }
    return ctx.resolve<T>();
  }

  /// Tries to resolve a dependency registered on the connection.
  ///
  /// Returns `null` if [context] is `null` or no service of type [T] is
  /// registered.
  T? tryResolve<T extends Object>() => context?.tryResolve<T>();
}

/// Function signature for invoking the next step in the middleware chain.
typedef LspNext = Future<Object?> Function(LspIncomingRequest request);

/// Interface for class-based LSP middleware / request interceptors.
///
/// Middleware are executed in the order they are added to the endpoint. Each
/// middleware calls `next` to pass control to the next middleware in the chain
/// (or the target handler if this is the last). Returning without calling
/// `next` short-circuits the chain.
abstract class LspMiddleware {
  /// Invokes the middleware with the incoming [request] and the [next] handler
  /// in the chain.
  Future<Object?> call(LspIncomingRequest request, LspNext next);

  /// Wraps a function signature into an [LspMiddleware] instance.
  static LspMiddleware fromFunction(
    Future<Object?> Function(LspIncomingRequest request, LspNext next) fn,
  ) => _FunctionalMiddleware(fn);
}

final class _FunctionalMiddleware implements LspMiddleware {
  _FunctionalMiddleware(this._fn);

  final Future<Object?> Function(LspIncomingRequest request, LspNext next) _fn;

  @override
  Future<Object?> call(LspIncomingRequest request, LspNext next) =>
      _fn(request, next);
}

/// Composes a list of [LspMiddleware] into a single handler function.
///
/// Middleware are composed in reverse order so the first middleware added is
/// the first to receive the request.
@internal
Future<Object?> Function(LspIncomingRequest) composeMiddlewares(
  List<LspMiddleware> middlewares,
  Future<Object?> Function(LspIncomingRequest) target,
) {
  var handler = target;
  for (var i = middlewares.length - 1; i >= 0; i--) {
    final middleware = middlewares[i];
    final currentHandler = handler;
    handler = (request) => middleware(request, currentHandler);
  }

  return handler;
}
