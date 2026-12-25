import 'package:lsp_generator/src/generator/generator_helpers.dart';
import 'package:lsp_generator/src/generator/resolver.dart';
import 'package:lsp_generator/src/models/protocol.dart';
import 'package:lsp_generator/src/models/resolved_type.dart';
import 'package:test/test.dart';

void main() {
  group('toLowerCamelCase acronym handling', () {
    test('normalizes acronyms per Effective Dart', () {
      expect(toLowerCamelCase('UTF16'), 'utf16');
      expect(toLowerCamelCase('UTF8'), 'utf8');
      expect(toLowerCamelCase('LSPObject'), 'lspObject');
      expect(toLowerCamelCase('LSPArray'), 'lspArray');
      expect(toLowerCamelCase('LSPAny'), 'lspAny');
      expect(toLowerCamelCase('Position'), 'position');
      expect(toLowerCamelCase('alreadyLower'), 'alreadyLower');
      expect(toLowerCamelCase(''), '');
    });
  });

  group('dartNames namespace-relative naming', () {
    test('keeps descriptive domain prefixes for nested paths', () {
      final names = dartNames<String>(
        [
          'textDocument/semanticTokens/full',
          'textDocument/semanticTokens/full/delta',
          'textDocument/semanticTokens/range',
          'window/workDoneProgress/create',
          'window/workDoneProgress/cancel',
          'workspace/foldingRange/refresh',
          'textDocument/didOpen',
          'notebookDocument/didOpen',
          'textDocument/hover',
        ],
        (m) => m,
      );

      expect(names['textDocument/semanticTokens/full'], 'semanticTokensFull');
      expect(
        names['textDocument/semanticTokens/full/delta'],
        'semanticTokensFullDelta',
      );
      expect(names['textDocument/semanticTokens/range'], 'semanticTokensRange');
      expect(names['window/workDoneProgress/create'], 'workDoneProgressCreate');
      expect(names['window/workDoneProgress/cancel'], 'workDoneProgressCancel');
      expect(names['workspace/foldingRange/refresh'], 'foldingRangeRefresh');
      expect(names['textDocument/didOpen'], 'textDocumentDidOpen');
      expect(names['notebookDocument/didOpen'], 'notebookDocumentDidOpen');
      expect(names['textDocument/hover'], 'hover');
    });
  });

  group('AndRef intersection resolution', () {
    test('merges structural items into an InlineRecord', () {
      const protocol = MetaProtocol(
        metaData: MetaData(version: '3.17.0'),
        requests: [
          MetaRequest(
            method: 'test/and',
            messageDirection: MessageDirection.clientToServer,
            registrationOptions: MetaReference.and(
              kind: TypeKind.and,
              items: [
                MetaReference.type(kind: TypeKind.reference, name: 'A'),
                MetaReference.type(kind: TypeKind.reference, name: 'B'),
              ],
            ),
          ),
        ],
        notifications: [],
        structures: [
          MetaStructure(
            name: 'A',
            properties: [
              MetaProperty(
                name: 'foo',
                type: MetaReference.base(kind: TypeKind.base$, name: 'string'),
              ),
            ],
          ),
          MetaStructure(
            name: 'B',
            properties: [
              MetaProperty(
                name: 'bar',
                type: MetaReference.base(kind: TypeKind.base$, name: 'integer'),
                optional: true,
              ),
            ],
          ),
        ],
        enumerations: [],
        typeAliases: [],
      );

      final resolved = ModelResolver().resolve(protocol);
      final regOpts = resolved.requests.single.registrationOptions;
      expect(regOpts, isA<InlineRecord>());
      final fields = (regOpts! as InlineRecord).fields;
      expect(fields.map((f) => f.name), ['foo', 'bar']);
    });
  });
}
