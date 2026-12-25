import 'dart:convert';

import 'package:mason_logger/mason_logger.dart';

import '../common/cli_exception.dart';
import '../models/protocol.dart';
import 'http_fetcher.dart';

/// The LSP specification version this generator targets.
const lspVersion = '3.18';

/// Downloads the LSP meta-model from Microsoft's official repository,
/// saves the raw JSON to `[outputDir]/metaModel.json`, and parses it into a
/// [MetaProtocol].
Future<MetaProtocol> fetchLSPModel(
  String outputDir,
  Logger logger, [
  String version = lspVersion,
]) async {
  final body = await downloadAndSave(
    url:
        'https://microsoft.github.io/language-server-protocol/specifications/lsp/$version/metaModel/metaModel.json',
    outputDir: outputDir,
    fileName: 'metaModel.json',
    description: 'LSP meta-model for version $version',
    logger: logger,
  );

  final parserProgress = logger.progress('Parsing LSP meta-model...');
  try {
    final jsonData = jsonDecode(body) as Map<String, dynamic>;
    final meta = MetaProtocol.fromJson(jsonData);
    parserProgress.complete('Successfully parsed');
    return meta;
  } catch (e) {
    parserProgress.fail('Failed to parse LSP meta-model: $e');
    throw CliException(
      'Failed to parse LSP meta-model for version $version.',
      reason: 'JSON parsing error: $e',
      code: 1,
    );
  }
}
