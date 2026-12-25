import 'package:code_builder/code_builder.dart';

import '../models/protocol.dart';

import 'api_generator.dart';

/// Generates the typed LSP server API (handler namespaces and
/// `ServerToClientProxy`) from a fully resolved `ResolveResult`.
final class ServerApiGenerator extends ApiGenerator {
  ServerApiGenerator(super.resolved);

  @override
  String get side => 'Server';

  @override
  String get otherSide => 'Client';

  @override
  String get proxyName => 'ServerToClientProxy';

  @override
  String get proxyExampleAccess => 'server.client';

  @override
  String get proxyExampleType => 'LspServer';

  @override
  String get proxyExampleDocsCall =>
      'server.client.window.logMessage(LogMessageParams(...));';

  @override
  MessageDirection get handlerDirection => .clientToServer;

  @override
  MessageDirection get senderDirection => .serverToClient;

  /// Builds the complete LSP server API library by delegating to [buildApi].
  Library buildServerApi() => buildApi();
}
