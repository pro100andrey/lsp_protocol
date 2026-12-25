import 'package:lsp_generator/src/generator/client_api_generator.dart';
import 'package:lsp_generator/src/generator/generator_helpers.dart';
import 'package:lsp_generator/src/generator/model_generator.dart';
import 'package:lsp_generator/src/generator/resolver.dart';
import 'package:lsp_generator/src/generator/server_api_generator.dart';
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

  group(
    'Round 2 codegen — inline union lifting, FutureOr, CustomLspMethod',
    () {
      test(
        'lifts nested inline unions in MapType, InlineRecord, List<Union> '
        'request results, and preserves List<InlineRecord> types',
        () {
          const protocol = MetaProtocol(
            metaData: MetaData(version: '3.17.0'),
            requests: [
              MetaRequest(
                method: 'textDocument/sample',
                messageDirection: MessageDirection.clientToServer,
                result: MetaReference.or(
                  kind: TypeKind.or,
                  items: [
                    MetaReference.array(
                      kind: TypeKind.array,
                      element: MetaReference.or(
                        kind: TypeKind.or,
                        items: [
                          MetaReference.type(
                            kind: TypeKind.reference,
                            name: 'Alpha',
                          ),
                          MetaReference.type(
                            kind: TypeKind.reference,
                            name: 'Beta',
                          ),
                        ],
                      ),
                    ),
                    MetaReference.base(kind: TypeKind.base$, name: 'null'),
                  ],
                ),
              ),
            ],
            notifications: [
              MetaNotification(
                method: 'test/ping',
                messageDirection: MessageDirection.clientToServer,
              ),
            ],
            structures: [
              MetaStructure(name: 'Alpha', properties: []),
              MetaStructure(name: 'Beta', properties: []),
              MetaStructure(
                name: 'Holder',
                properties: [
                  MetaProperty(
                    name: 'related',
                    type: MetaReference.map(
                      kind: TypeKind.map,
                      key: MetaReference.base(
                        kind: TypeKind.base$,
                        name: 'string',
                      ),
                      value: MetaReference.or(
                        kind: TypeKind.or,
                        items: [
                          MetaReference.type(
                            kind: TypeKind.reference,
                            name: 'Alpha',
                          ),
                          MetaReference.type(
                            kind: TypeKind.reference,
                            name: 'Beta',
                          ),
                        ],
                      ),
                    ),
                  ),
                  MetaProperty(
                    name: 'nested',
                    type: MetaReference.literal(
                      kind: TypeKind.literal,
                      value: MetaLiteral(
                        properties: [
                          MetaProperty(
                            name: 'flag',
                            type: MetaReference.or(
                              kind: TypeKind.or,
                              items: [
                                MetaReference.base(
                                  kind: TypeKind.base$,
                                  name: 'boolean',
                                ),
                                MetaReference.literal(
                                  kind: TypeKind.literal,
                                  value: MetaLiteral(
                                    properties: [
                                      MetaProperty(
                                        name: 'delta',
                                        type: MetaReference.base(
                                          kind: TypeKind.base$,
                                          name: 'boolean',
                                        ),
                                        optional: true,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MetaProperty(
                            name: 'entries',
                            type: MetaReference.array(
                              kind: TypeKind.array,
                              element: MetaReference.literal(
                                kind: TypeKind.literal,
                                value: MetaLiteral(
                                  properties: [
                                    MetaProperty(
                                      name: 'label',
                                      type: MetaReference.base(
                                        kind: TypeKind.base$,
                                        name: 'string',
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
            enumerations: [],
            typeAliases: [],
          );

          final resolved = ModelResolver().resolve(protocol);
          final mg = ModelGenerator(resolved);
          final commonSrc = formatLibrary(mg.buildStructuresCommon());
          final unionsSrc = formatLibrary(mg.buildUnions());
          final methodsSrc = formatLibrary(mg.buildNotificationMethods());
          final serverSrc = formatLibrary(
            ServerApiGenerator(resolved).buildServerApi(),
          );
          final clientSrc = formatLibrary(
            ClientApiGenerator(resolved).buildClientApi(),
          );

          expect(
            commonSrc,
            contains('Map<String, HolderRelatedValue> related'),
          );
          expect(commonSrc, contains('HolderNestedFlag flag'));
          expect(commonSrc, contains('List<({String label})> entries'));
          expect(
            unionsSrc,
            contains('extension type const HolderRelatedValue'),
          );
          expect(unionsSrc, contains('extension type const HolderNestedFlag'));
          expect(unionsSrc, contains('extension type const SampleResultItem'));
          expect(
            serverSrc,
            contains('FutureOr<List<SampleResultItem>?> Function('),
          );
          expect(serverSrc, contains('[for (final e in result) e.toJson()]'));
          expect(
            clientSrc,
            contains('Future<List<SampleResultItem>?> sample('),
          );
          expect(
            clientSrc,
            contains(
              '[for (final e in raw as List) '
              'SampleResultItem.fromJson(e as Object)]',
            ),
          );
          expect(methodsSrc, contains('final class CustomLspMethod'));
          expect(
            methodsSrc,
            contains('const factory LSPMethod.custom(String value)'),
          );
        },
      );
    },
  );
}
