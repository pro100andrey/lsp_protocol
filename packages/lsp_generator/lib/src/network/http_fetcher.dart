import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:mason_logger/mason_logger.dart';
import 'package:path/path.dart' as p;

import '../common/cli_exception.dart';

/// Downloads text content from [url], saves it to `[outputDir]/[fileName]`,
/// and returns the downloaded response body.
Future<String> downloadAndSave({
  required String url,
  required String outputDir,
  required String fileName,
  required String description,
  required Logger logger,
}) async {
  final downloadProgress = logger.progress('Downloading $description...');
  final response = await http.get(Uri.parse(url));

  if (response.statusCode != 200) {
    downloadProgress.fail('Failed to download: ${response.statusCode}');
    throw CliException(
      'Failed to download $description.',
      reason: 'HTTP status code: ${response.statusCode}',
      code: 1,
    );
  }
  downloadProgress.complete('Successfully downloaded');

  final saveProgress = logger.progress('Saving $fileName...');
  final outDir = Directory(outputDir);
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }
  final filePath = p.join(outDir.path, fileName);
  File(filePath).writeAsStringSync(response.body);
  saveProgress.complete('Saved to $filePath');

  return response.body;
}
