import 'dart:async';

import 'package:stream_channel/stream_channel.dart';

import '../transport/lsp_byte_stream_channel.dart';
import 'lsp_connection.dart';
import 'lsp_state.dart';
import 'middleware.dart';

/// Shared base for `LspServer` and `LspClient`.
///
/// Both endpoints wrap an [LspConnection] and expose the same lifecycle surface
/// (dependency injection, middleware, state, error handling, and disposal).
abstract base class LspEndpoint {
  LspEndpoint(
    LspByteStreamChannelResult result, {
    required LspRole role,
  }) : connection = LspConnection(result.channel, role: role),
       _cleanup = result.cleanup;

  LspEndpoint.fromJsonChannel(
    StreamChannel<Object?> channel, {
    required LspRole role,
  }) : connection = LspConnection(channel, role: role),
       _cleanup = null;

  /// The underlying low-level [LspConnection].
  final LspConnection connection;

  final FutureOr<void> Function()? _cleanup;

  /// Registers a service in this endpoint's connection context.
  ///
  /// Services are keyed by the **static** type argument [T] and are available
  /// to all handlers and middleware via [resolve] / [tryResolve].
  void register<T extends Object>(T service) => connection.register<T>(service);

  /// Resolves a registered service from this endpoint's connection context.
  ///
  /// Throws [StateError] if no service of type [T] is registered.
  T resolve<T extends Object>() => connection.resolve<T>();

  /// Tries to resolve a registered service, returns `null` if not found.
  T? tryResolve<T extends Object>() => connection.tryResolve<T>();

  /// Registered middleware list for request/notification interception.
  List<LspMiddleware> get middlewares => connection.middlewares;

  /// Adds a middleware to this endpoint.
  ///
  /// Middlewares are executed in the order they are added.
  void addMiddleware(LspMiddleware middleware) =>
      connection.addMiddleware(middleware);

  /// Gets the current lifecycle state of this endpoint.
  LspState get state => connection.state;

  /// Gets the error callback triggered on unhandled exceptions in handlers.
  void Function(Object error, StackTrace stackTrace)? get onError =>
      connection.onError;

  /// Sets the error callback triggered on unhandled exceptions in handlers.
  set onError(void Function(Object error, StackTrace stackTrace)? value) =>
      connection.onError = value;

  /// Hook for subclasses to run their own teardown before the transport is
  /// closed. Runs first inside [close]; the default is a no-op.
  Future<void> beforeClose() async {}

  /// Closes the connection and the underlying byte transport.
  Future<void> close() async {
    await beforeClose();
    await connection.close();
    await _cleanup?.call();
  }
}
