import 'package:meta/meta.dart';

import 'lsp_exception.dart';

/// Parses JSON parameters using the provided `fromJson` deserializer.
///
/// Throws an [LspException.invalidParams] if parsing fails.
///
/// Internal helper used by generated handler wrappers.
@internal
T parseParams<T>(dynamic json, T Function(Map<String, dynamic> json) fromJson) {
  try {
    final map = json == null
        ? const <String, dynamic>{}
        : json as Map<String, dynamic>;
    return fromJson(map);
  } catch (e) {
    throw LspException.invalidParams(
      'Invalid parameters for $T: $e',
    );
  }
}
