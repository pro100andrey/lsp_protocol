import 'dart:async';

import 'package:meta/meta.dart';

import 'lsp_request.dart';

/// Function signature for invoking the next step in the middleware chain.
typedef LspNext = Future<Object?> Function(LspRequest request);

/// Interface for class-based LSP middleware / request interceptors.
///
/// Middleware are executed in the order they are added to the endpoint. Each
/// middleware calls `next` to pass control to the next middleware in the chain
/// (or the target handler if this is the last). Returning without calling
/// `next` short-circuits the chain.
abstract class LspMiddleware {
  /// Invokes the middleware with the incoming [request] and the [next] handler
  /// in the chain.
  Future<Object?> call(LspRequest request, LspNext next);

  /// Wraps a function signature into an [LspMiddleware] instance.
  static LspMiddleware fromFunction(
    Future<Object?> Function(LspRequest request, LspNext next) fn,
  ) => _FunctionalMiddleware(fn);
}

final class _FunctionalMiddleware implements LspMiddleware {
  _FunctionalMiddleware(this._fn);

  final Future<Object?> Function(LspRequest request, LspNext next) _fn;

  @override
  Future<Object?> call(LspRequest request, LspNext next) => _fn(request, next);
}

/// Composes a list of [LspMiddleware] into a single handler function.
///
/// Middleware are composed in reverse order so the first middleware added is
/// the first to receive the request.
@internal
Future<Object?> Function(LspRequest) composeMiddlewares(
  List<LspMiddleware> middlewares,
  Future<Object?> Function(LspRequest) target,
) {
  var handler = target;
  for (var i = middlewares.length - 1; i >= 0; i--) {
    final middleware = middlewares[i];
    final currentHandler = handler;
    handler = (request) => middleware(request, currentHandler);
  }

  return handler;
}
