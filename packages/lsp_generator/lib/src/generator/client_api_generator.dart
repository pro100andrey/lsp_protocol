import 'package:code_builder/code_builder.dart';

import '../models/protocol.dart';
import 'api_generator.dart';

/// Generates the typed LSP client API (handler namespaces and
/// `ClientToServerProxy`) from a fully resolved `ResolveResult`.
final class ClientApiGenerator extends ApiGenerator {
  ClientApiGenerator(super.resolved);

  @override
  String get side => 'Client';

  @override
  String get otherSide => 'Server';

  @override
  String get proxyName => 'ClientToServerProxy';

  @override
  String get proxyExampleAccess => 'client.server';

  @override
  String get proxyExampleType => 'LspClient';

  @override
  String get proxyExampleDocsCall =>
      'client.server.workspace.didChangeConfiguration(...);';

  @override
  MessageDirection get handlerDirection => .serverToClient;

  @override
  MessageDirection get senderDirection => .clientToServer;

  /// Builds the complete LSP client API library by delegating to [buildApi].
  Library buildClientApi() => buildApi();
}
