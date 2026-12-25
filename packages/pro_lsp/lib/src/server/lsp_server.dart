import 'dart:io';

import 'package:stream_channel/stream_channel.dart';

import '../connection/lsp_endpoint.dart';
import '../generated/models/methods.dart';
import '../generated/server/server_api.dart';
import '../transport/lsp_byte_stream_channel.dart';
import 'lsp_feature.dart';

export '../connection/cancellation_token.dart';
export '../connection/lsp_request.dart';
export '../connection/lsp_state.dart';
export '../connection/middleware.dart' hide composeMiddlewares;
export '../extensions/model_extensions.dart';
export '../generated/server/server_api.dart';
export 'capabilities_inferer.dart';
export 'lsp_feature.dart';

/// Top-level LSP server implementing the Language Server Protocol.
///
/// ## Quick Start
///
/// **Stdio transport (standard LSP process):**
/// ```dart
/// void main() async {
///   final server = LspServer();
///
///   server.general.onInitialize((params, context) async {
///     return const InitializeResult(
///       capabilities: ServerCapabilities(
///         hoverProvider: .bool(true),
///       ),
///       serverInfo: ServerInfo(name: 'my-dart-lsp', version: '1.0.0'),
///     );
///   });
///
///   server.textDocument.onHover((params, context) async => Hover(
///         contents: HoverContents.markupContent(
///           const MarkupContent(
///             kind: MarkupKind.markdown,
///             value: '**Hi**',
///           ),
///         ),
///       ));
///
///   await server.listen();
/// }
/// ```
///
/// **Custom byte transport (testing, TCP, pipes):**
/// ```dart
/// final server = LspServer.fromChannel(myByteChannel);
/// await server.listen();
/// ```
///
/// **Pre-decoded JSON transport (WebSockets, in-memory):**
/// ```dart
/// final server = LspServer.fromJsonChannel(myJsonChannel);
/// await server.listen();
/// ```
final class LspServer extends LspEndpoint {
  /// Creates a server using stdin/stdout as the byte transport.
  LspServer() : this._(LspByteStreamChannel.fromStdio());

  /// Creates a server from an arbitrary byte [StreamChannel].
  LspServer.fromChannel(StreamChannel<List<int>> channel)
    : this._(LspByteStreamChannel.fromByteChannel(channel));

  /// Creates a server from a pre-decoded JSON-RPC [StreamChannel<Object?>]
  /// (e.g. WebSocket frames or in-memory test channels).
  LspServer.fromJsonChannel(super.channel)
    : super.fromJsonChannel(role: .server);

  LspServer._(super.result) : super(role: .server);

  var _isListening = false;

  // Incoming handler namespaces

  /// Handlers for protocol-level methods: `initialize`, `shutdown`,
  /// `initialized`, `exit`, and `$/`.
  late final general = ServerGeneralHandlers(connection);

  /// Handlers for `textDocument/*` requests and notifications.
  late final textDocument = ServerTextDocumentHandlers(connection);

  /// Handlers for `workspace/*` requests and notifications.
  late final workspace = ServerWorkspaceHandlers(connection);

  /// Handlers for `callHierarchy/*` requests.
  late final callHierarchy = ServerCallHierarchyHandlers(connection);

  /// Handlers for `typeHierarchy/*` requests.
  late final typeHierarchy = ServerTypeHierarchyHandlers(connection);

  /// Handlers for `notebookDocument/*` notifications.
  late final notebookDocument = ServerNotebookDocumentHandlers(connection);

  /// Handlers for `completionItem/resolve`.
  late final completionItem = ServerCompletionItemHandlers(connection);

  /// Handlers for `codeAction/resolve`.
  late final codeAction = ServerCodeActionHandlers(connection);

  /// Handlers for `codeLens/resolve`.
  late final codeLens = ServerCodeLensHandlers(connection);

  /// Handlers for `documentLink/resolve`.
  late final documentLink = ServerDocumentLinkHandlers(connection);

  /// Handlers for `inlayHint/resolve`.
  late final inlayHint = ServerInlayHintHandlers(connection);

  /// Handlers for `workspaceSymbol/resolve`.
  late final workspaceSymbol = ServerWorkspaceSymbolHandlers(connection);

  /// Handlers for `window/*` client→server notifications.
  late final window = ServerWindowHandlers(connection);

  // Outgoing (server → client)

  /// Proxy for all outgoing (server → client) messages.
  late final client = ServerToClientProxy(connection);

  // Feature Lifecycle

  final List<LspFeature> _features = [];

  /// Registers a feature plugin with the server and binds its lifecycle.
  ///
  /// Features must be registered before the server starts [listen]ing.
  /// If [LspFeature.register] throws, the feature is automatically removed
  /// and the exception propagates to the caller.
  void registerFeature(LspFeature feature) {
    if (_isListening) {
      throw StateError(
        'Cannot register features after the server has started listening.',
      );
    }
    _features.add(feature);
    try {
      feature.register(this);
    } on Object catch (_) {
      _features.remove(feature);
      rethrow;
    }
  }

  // Lifecycle

  /// Starts processing incoming messages until the channel closes.
  Future<void> listen() async {
    if (_isListening) {
      throw StateError('Server has already started listening.');
    }
    _isListening = true;
    _ensureLifecycleDefaults();
    try {
      await connection.listen();
    } finally {
      await close();
    }
  }

  void _ensureLifecycleDefaults() {
    final registered = connection.registeredMethods;
    if (!registered.contains(RequestMethod.shutdown)) {
      general.onShutdown((context) {});
    }
    if (!registered.contains(NotificationMethod.exit)) {
      general.onExit((context) {});
    }
  }

  @override
  Future<void> beforeClose() async {
    for (final feature in _features) {
      try {
        await feature.dispose();
      } on Object catch (e, stackTrace) {
        final errorHandler = onError;
        if (errorHandler != null) {
          errorHandler(e, stackTrace);
        } else {
          // Fall back to stderr, never stdout: on stdio transport stdout is
          // the JSON-RPC channel.
          stderr.writeln('Error disposing feature $feature: $e\n$stackTrace');
        }
      }
    }
    _features.clear();
  }
}
