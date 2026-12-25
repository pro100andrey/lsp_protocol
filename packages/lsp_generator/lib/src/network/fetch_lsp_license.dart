import 'package:mason_logger/mason_logger.dart';

import 'http_fetcher.dart';

/// Downloads the LSP protocol license from Microsoft's official repository
/// and saves it to [outputDir] as `License-code.txt`.
Future<void> fetchLSPLicense(String outputDir, Logger logger) async {
  await downloadAndSave(
    url:
        'https://microsoft.github.io/language-server-protocol/License-code.txt',
    outputDir: outputDir,
    fileName: 'License-code.txt',
    description: 'LSP license',
    logger: logger,
  );
}
