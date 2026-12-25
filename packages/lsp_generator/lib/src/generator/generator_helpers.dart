import 'dart:io';

import 'package:code_builder/code_builder.dart';
import 'package:dart_style/dart_style.dart';

import '../models/resolved_type.dart';
import 'type_ref_helpers.dart';

/// Adds helpers that complement [Expression] from `code_builder`.
extension ExpressionX on Expression {
  /// Returns `this as [type]` **without** wrapping parentheses.
  ///
  /// Use instead of [Expression.asA] when the cast is a terminal expression
  /// (record field, return value, argument) and parentheses are unnecessary.
  /// Keep using [Expression.asA] when chaining further (`.property()`, etc.).
  Expression bareAsA(Expression type) {
    final e = DartEmitter();

    return CodeExpression(
      .new('${accept(e)} as ${type.accept(e)}'),
    );
  }
}

/// Generates an if-else statement as code.
Code ifStatement(Expression condition, Block ifBlock, [Block? elseBlock]) {
  final emitter = DartEmitter();
  final conditionV = condition.accept(emitter);
  final ifBlockV = ifBlock.accept(emitter);
  final elseBlockV = elseBlock?.accept(emitter);

  final ifElse =
      'if($conditionV){$ifBlockV}'
      '${elseBlockV != null ? 'else {$elseBlockV}' : ''}';

  return .new(ifElse);
}

/// Formats and emits a [Library] as a string.
String formatLibrary(Library lib) {
  final emitter = DartEmitter.scoped(
    orderDirectives: true,
    useNullSafetySyntax: true,
  );

  final formatter = DartFormatter(
    languageVersion: DartFormatter.latestLanguageVersion,
  );

  return formatter.format(lib.accept(emitter).toString());
}

/// Formats and emits a [Library] as a string, falling back to unformatted
/// output if the formatter fails.
String emitLibrary(Library lib) {
  try {
    return formatLibrary(lib);
  } on Object catch (e) {
    stderr.writeln(
      'warning: dart_style failed to format a generated library; emitting '
      'unformatted output. Cause: $e',
    );
    final emitter = DartEmitter.scoped(
      orderDirectives: true,
      useNullSafetySyntax: true,
    );
    return '${lib.accept(emitter)}';
  }
}

/// Set of names that must not be used as bare identifiers in generated code.
const reservedDartKeywords = {
  // Dart reserved words — illegal as identifiers anywhere.
  'assert',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'default',
  'do',
  'else',
  'enum',
  'extends',
  'false',
  'final',
  'finally',
  'for',
  'if',
  'in',
  'is',
  'new',
  'null',
  'rethrow',
  'return',
  'super',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'var',
  'void',
  'while',
  'with',
  // Built-in identifiers kept escaped for consistency.
  'static',
  'abstract',
  'async',
  'interface',
  'operator',
  // Project-specific collisions with freezed / json_serializable generation.
  'value',
  'macro',
};

/// Ensures an identifier is valid Dart (avoids reserved words).
String safeIdentifier(String name) =>
    reservedDartKeywords.contains(name) ? '$name\$' : name;

/// Strips a leading `$` or `$/` prefix from an LSP method string.
String stripMethodPrefix(String method) => method.startsWith(r'$/')
    ? method.substring(2)
    : method.startsWith(r'$')
    ? method.substring(1)
    : method;

/// Converts an LSP method path segment to camelCase.
/// e.g. `'textDocument/didOpen'` → `'textDocumentDidOpen'`.
String toMethodCamelCase(String method) {
  final parts = stripMethodPrefix(method).split('/');
  return [
    parts.first,
    ...parts.skip(1).map((s) => s[0].toUpperCase() + s.substring(1)),
  ].join();
}

/// Maps each item in [items] to a unique Dart identifier derived from its
/// LSP method string.
///
/// Uses the method's namespace-relative camelCase name (e.g.
/// `textDocument/semanticTokens/full` → `semanticTokensFull`,
/// `window/workDoneProgress/create` → `workDoneProgressCreate`), falling back
/// to the full camelCase path on collisions (e.g. `textDocument/didOpen` vs
/// `notebookDocument/didOpen`).
Map<T, String> dartNames<T>(List<T> items, String Function(T) getMethod) {
  final candidates = {
    for (final x in items) x: namespacedMethod(getMethod(x)).$2,
  };
  final counts = <String, int>{};
  for (final name in candidates.values) {
    counts[name] = (counts[name] ?? 0) + 1;
  }

  return {
    for (final x in items)
      x: safeIdentifier(
        counts[candidates[x]!]! > 1
            ? toMethodCamelCase(getMethod(x))
            : candidates[x]!,
      ),
  };
}

/// Extracts (namespace, dartMethodName) from a wire method string.
(String, String) namespacedMethod(String method) {
  final clean = stripMethodPrefix(method);
  final slashIdx = clean.indexOf('/');
  if (slashIdx == -1) {
    return ('general', safeIdentifier(clean));
  }

  final ns = clean.substring(0, slashIdx);
  final rest = clean.substring(slashIdx + 1);
  final parts = rest.split('/');
  final camelRest = [
    parts.first,
    ...parts.skip(1).map((s) => s[0].toUpperCase() + s.substring(1)),
  ].join();

  return (ns, safeIdentifier(camelRest));
}

/// Returns the synthesized union name for a request's inline union result.
String requestResultUnionName(String method) {
  final (_, dartName) = namespacedMethod(method);
  final capitalized = dartName[0].toUpperCase() + dartName.substring(1);

  return '${capitalized}Result';
}

/// Converts [name] to lower camelCase following Effective Dart acronym rules:
/// - `'myName'` → `'myName'`
/// - `'MyName'` → `'myName'`
/// - `'UTF16'` → `'utf16'`
/// - `'LSPObject'` → `'lspObject'`
/// - `'LSPAny'` → `'lspAny'`
String toLowerCamelCase(String name) {
  if (name.isEmpty) {
    return name;
  }

  // Pure uppercase / digits (e.g. UTF16, UTF8, UTF32).
  if (!RegExp('[a-z]').hasMatch(name)) {
    return name.toLowerCase();
  }

  // Count leading uppercase letters.
  var upperRun = 0;
  while (upperRun < name.length) {
    final ch = name.codeUnitAt(upperRun);
    if (ch >= 65 && ch <= 90) {
      upperRun++;
    } else {
      break;
    }
  }

  if (upperRun == 0) {
    return name;
  }
  if (upperRun == 1) {
    return name[0].toLowerCase() + name.substring(1);
  }
  // Acronym followed by a PascalCase word (e.g. LSPObject -> lspObject).
  return name.substring(0, upperRun - 1).toLowerCase() +
      name.substring(upperRun - 1);
}

/// Capitalizes the first character of [s] (e.g. `'myName'` → `'MyName'`).
String capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Orders [items] so that required ones (per [isRequired]) come first,
/// followed by the rest, each group preserving its original relative order.
List<T> sortByRequired<T>(Iterable<T> items, bool Function(T) isRequired) => [
  ...items.where(isRequired),
  ...items.where((e) => !isRequired(e)),
];

/// Returns true if [result] represents a union type.
bool isRequestResultUnion(ResolvedType? result) {
  if (result == null) {
    return false;
  }
  return result.nonNull is UnionType;
}
