import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';
import 'package:mason_logger/mason_logger.dart';
import 'package:path/path.dart' as p;

import '../../common/cli_exception.dart';
import '../../emitter/generate_code.dart';
import '../../emitter/run_process.dart';
import '../../generator/resolver.dart';
import '../../models/protocol.dart';
import '../../network/fetch_lsp_license.dart';
import '../../network/fetch_lsp_model.dart';

/// CLI command that generates LSP code by fetching (or reading locally) the
/// meta-model, resolving types, generating code, and running build_runner.
final class GenerateCommand extends Command<dynamic> {
  GenerateCommand({required this.logger}) {
    argParser
      ..addOption(
        'output',
        abbr: 'o',
        help:
            'Output directory for generated files. '
            'Defaults to packages/pro_lsp.',
      )
      ..addFlag(
        'offline',
        help:
            'Read metaModel.json from the output directory instead of '
            'fetching.',
        negatable: false,
      )
      ..addOption(
        'input',
        abbr: 'i',
        help: 'Path to a local metaModel.json file (implies offline mode).',
      );
  }

  @override
  final name = 'generate';

  @override
  final description = 'Generates code for the Language Server Protocol (LSP).';

  final Logger logger;

  @override
  Future<void> run() async {
    final outputPath = argResults?['output'] as String? ?? 'packages/pro_lsp';
    final inputPath = argResults?['input'] as String?;
    final offline =
        (argResults?['offline'] as bool? ?? false) || inputPath != null;

    final MetaProtocol protocol;
    if (offline) {
      final modelPath = inputPath ?? p.join(outputPath, 'metaModel.json');
      final file = File(modelPath);
      if (!file.existsSync()) {
        throw CliException(
          'Local metaModel.json not found at $modelPath.',
          reason:
              'Pass --input <path> or run without --offline to download it.',
          code: 66,
        );
      }
      final progress = logger.progress('Reading $modelPath...');
      try {
        final jsonData =
            jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
        protocol = MetaProtocol.fromJson(jsonData);
        progress.complete('Successfully parsed');
      } catch (e) {
        progress.fail('Failed to parse $modelPath: $e');
        throw CliException(
          'Failed to parse local meta-model at $modelPath.',
          reason: 'JSON parsing error: $e',
          code: 1,
        );
      }
    } else {
      await fetchLSPLicense(outputPath, logger);
      protocol = await fetchLSPModel(outputPath, logger);
    }

    final resolved = ModelResolver().resolve(protocol);
    generateCode(resolved, outputPath);

    await runBuildRunner(outputPath, logger);
    await runAnalyzer(outputPath, logger);
  }
}
