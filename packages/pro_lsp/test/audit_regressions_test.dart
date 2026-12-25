import 'dart:async';
import 'dart:convert';

import 'package:pro_lsp/pro_lsp.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:test/test.dart';

/// Regression tests verifying every critical fix from the code audit.
void main() {
  group('Audit regressions — runtime & protocol', () {
    test(
      'second initialize request while initialized is rejected with '
      'invalidRequest and keeps state initialized',
      () async {
        final controller = StreamChannelController<Object?>();
        var initCalls = 0;
        final server = LspServer.fromJsonChannel(controller.local)
          ..general.onInitialize((params, context) {
            initCalls++;
            return const InitializeResult(capabilities: ServerCapabilities());
          });
        unawaited(server.listen());
        addTearDown(server.close);

        final client = LspClient.fromJsonChannel(controller.foreign);
        addTearDown(client.close);

        await client.start(capabilities: const ClientCapabilities());
        expect(initCalls, 1);
        expect(server.state, LspState.initialized);

        await expectLater(
          client.server.general.initialize(
            const InitializeParams(
              processId: null,
              rootUri: null,
              capabilities: ClientCapabilities(),
            ),
          ),
          throwsA(
            isA<LspException>().having(
              (e) => e.code,
              'code',
              LspErrorCodes.invalidRequest,
            ),
          ),
        );

        expect(initCalls, 1);
        expect(server.state, LspState.initialized);
      },
    );

    test(
      'notification register → unregister → re-register works cleanly',
      () async {
        final controller = StreamChannelController<Object?>();
        final server = LspServer.fromJsonChannel(controller.local)
          ..general.onInitialize(
            (params, context) =>
                const InitializeResult(capabilities: ServerCapabilities()),
          );
        final client = LspClient.fromJsonChannel(controller.foreign);
        addTearDown(client.close);

        final firstSeen = <String>[];
        final unsub1 = client.window.onLogMessage((params, context) {
          firstSeen.add(params.message);
        });

        unawaited(server.listen());
        await client.start(capabilities: const ClientCapabilities());

        unsub1();

        final secondSeen = Completer<String>();
        final unsub2 = client.window.onLogMessage((params, context) {
          secondSeen.complete(params.message);
        });

        server.client.window.logMessage(
          const LogMessageParams(
            type: MessageType.info,
            message: 'after-resub',
          ),
        );

        expect(
          await secondSeen.future.timeout(const Duration(seconds: 3)),
          'after-resub',
        );
        expect(firstSeen, isEmpty);
        unsub2();
      },
    );

    test(
      'client notification handlers return working unsubscribe callback',
      () async {
        final controller = StreamChannelController<Object?>();
        final server = LspServer.fromJsonChannel(controller.local)
          ..general.onInitialize(
            (params, context) =>
                const InitializeResult(capabilities: ServerCapabilities()),
          );
        final client = LspClient.fromJsonChannel(controller.foreign);
        addTearDown(client.close);

        var count = 0;
        final done = Completer<void>();
        final unsub = client.textDocument.onPublishDiagnostics((p, c) {
          count++;
        });
        client.window.onLogMessage((p, c) {
          if (!done.isCompleted) {
            done.complete();
          }
        });

        unawaited(server.listen());
        await client.start(capabilities: const ClientCapabilities());

        unsub();
        server.client.textDocument.publishDiagnostics(
          const PublishDiagnosticsParams(
            uri: 'file:///a.dart',
            diagnostics: [],
          ),
        );
        server.client.window.logMessage(
          const LogMessageParams(type: MessageType.info, message: 'barrier'),
        );
        await done.future.timeout(const Duration(seconds: 3));
        expect(count, 0);
      },
    );

    test(
      'workspace/configuration round-trips null entries inside List<LSPAny>',
      () async {
        final controller = StreamChannelController<Object?>();
        final gotConfig = Completer<List<LSPAny>>();
        final server = LspServer.fromJsonChannel(controller.local);
        server
          ..general.onInitialize(
            (params, context) =>
                const InitializeResult(capabilities: ServerCapabilities()),
          )
          ..textDocument.onDidOpen((params, context) async {
            final config = await server.client.workspace.configuration(
              const ConfigurationParams(
                items: [
                  ConfigurationItem(section: 'missing'),
                  ConfigurationItem(section: 'enabled'),
                ],
              ),
            );
            gotConfig.complete(config);
          });
        unawaited(server.listen());
        addTearDown(server.close);

        final client = LspClient.fromJsonChannel(controller.foreign)
          ..workspace.onConfiguration(
            (params, context) => [
              LSPAny.nullValue(),
              const LSPAny.bool(true),
            ],
          );
        addTearDown(client.close);

        await client.start(capabilities: const ClientCapabilities());
        client.server.textDocument.didOpen(
          const DidOpenTextDocumentParams(
            textDocument: TextDocumentItem(
              uri: 'file:///a.dart',
              languageId: LanguageKind.dart,
              version: 1,
              text: '',
            ),
          ),
        );

        final config = await gotConfig.future.timeout(
          const Duration(seconds: 3),
        );
        expect(config, hasLength(2));
        expect(config[0].isNull, isTrue);
        expect(config[1].asBool, isTrue);
      },
    );

    test(
      'LspClient accepts server→client logMessage, progress, and '
      'showMessageRequest sent during initialize handshake',
      () async {
        final controller = StreamChannelController<Object?>();
        final logReceived = Completer<String>();
        final progressReceived = Completer<ProgressToken>();
        final msgAction = Completer<String?>();

        final server = LspServer.fromJsonChannel(controller.local);
        server.general.onInitialize((params, context) async {
          server.client.window.logMessage(
            const LogMessageParams(type: MessageType.info, message: 'boot'),
          );
          server.client.general.progress(
            const ProgressParams(
              token: ProgressToken.string('init-tok'),
              value: LSPAny.string('starting'),
            ),
          );
          final choice = await server.client.window.showMessageRequest(
            const ShowMessageRequestParams(
              type: MessageType.info,
              message: 'Continue?',
            ),
          );
          msgAction.complete(choice?.title);
          return const InitializeResult(capabilities: ServerCapabilities());
        });
        unawaited(server.listen());
        addTearDown(server.close);

        final client = LspClient.fromJsonChannel(controller.foreign)
          ..window.onLogMessage(
            (params, context) => logReceived.complete(params.message),
          )
          ..general.onProgress(
            (params, context) => progressReceived.complete(params.token),
          )
          ..window.onShowMessageRequest(
            (params, context) => const MessageActionItem(title: 'Yes'),
          );
        addTearDown(client.close);

        await client.start(capabilities: const ClientCapabilities());

        expect(await logReceived.future, 'boot');
        expect(
          await progressReceived.future,
          const ProgressToken.string('init-tok'),
        );
        expect(await msgAction.future, 'Yes');
      },
    );

    test(
      'LspClient.shutdown performs shutdown, exit, and closes server cleanly',
      () async {
        final controller = StreamChannelController<Object?>();
        var shutdownCalled = false;
        final exited = Completer<void>();

        final server = LspServer.fromJsonChannel(controller.local)
          ..general.onInitialize(
            (params, context) =>
                const InitializeResult(capabilities: ServerCapabilities()),
          )
          ..general.onShutdown((context) {
            shutdownCalled = true;
          })
          ..general.onExit((context) {
            exited.complete();
          });
        final serverDone = server.listen();

        final client = LspClient.fromJsonChannel(controller.foreign);
        await client.start(capabilities: const ClientCapabilities());

        await client.shutdown();
        await exited.future.timeout(const Duration(seconds: 3));
        await serverDone.timeout(const Duration(seconds: 3));

        expect(shutdownCalled, isTrue);
        expect(server.state, LspState.exited);
        expect(client.state, LspState.exited);
      },
    );

    test(
      'middleware can resolve DI services via LspIncomingRequest.resolve',
      () async {
        final controller = StreamChannelController<Object?>();
        String? resolvedTag;
        final server = LspServer.fromJsonChannel(controller.local)
          ..register<String>('my-service')
          ..addMiddleware(
            LspMiddleware.fromFunction((req, next) {
              resolvedTag = req.resolve<String>();
              return next(req);
            }),
          )
          ..general.onInitialize(
            (params, context) =>
                const InitializeResult(capabilities: ServerCapabilities()),
          );
        unawaited(server.listen());
        addTearDown(server.close);

        final client = LspClient.fromJsonChannel(controller.foreign);
        addTearDown(client.close);
        await client.start(capabilities: const ClientCapabilities());

        expect(resolvedTag, 'my-service');
      },
    );

    test('server.inferCapabilities detects registered providers', () {
      final server =
          LspServer.fromJsonChannel(
              StreamChannelController<Object?>().local,
            )
            ..textDocument.onHover((p, c) => null)
            ..textDocument.onSignatureHelp((p, c) => null)
            ..textDocument.onCodeLens((p, c) => null)
            ..textDocument.onDocumentLink((p, c) => null)
            ..workspace.onSymbol((p, c) => SymbolResult.nullValue())
            ..textDocument.onSemanticTokensFull((p, c) => null);
      addTearDown(server.close);

      final caps = server.inferCapabilities(
        semanticTokensLegend: const SemanticTokensLegend(
          tokenTypes: ['keyword'],
          tokenModifiers: [],
        ),
      );
      expect(caps.positionEncoding, PositionEncodingKind.utf16);
      expect(caps.hoverProvider, isNotNull);
      expect(caps.signatureHelpProvider, isNotNull);
      expect(caps.codeLensProvider, isNotNull);
      expect(caps.documentLinkProvider, isNotNull);
      expect(caps.workspaceSymbolProvider, isNotNull);
      expect(caps.semanticTokensProvider, isNotNull);
      expect(caps.definitionProvider, isNull);
    });

    test(
      'malformed JSON body over LspByteStreamChannel sends JSON-RPC -32700 '
      'Parse error response',
      () async {
        final incoming = StreamController<List<int>>();
        final outgoing = StreamController<List<int>>.broadcast();
        final byteChannel = StreamChannel<List<int>>(
          incoming.stream,
          outgoing.sink,
        );
        final framedOut = LspByteStreamChannel.fromByteChannel(
          StreamChannel<List<int>>(
            outgoing.stream,
            StreamController<List<int>>().sink,
          ),
        );
        final server = LspServer.fromChannel(byteChannel);
        unawaited(server.listen());
        addTearDown(() async {
          await server.close();
          await framedOut.cleanup();
          await incoming.close();
          await outgoing.close();
        });

        final responseFuture = framedOut.channel.stream.first;
        final badBody = utf8.encode('{broken json');
        final frame = [
          ...ascii.encode('Content-Length: ${badBody.length}\r\n\r\n'),
          ...badBody,
        ];
        incoming.add(frame);

        final resp =
            (await responseFuture.timeout(const Duration(seconds: 3)))!
                as Map<String, dynamic>;
        expect(resp['jsonrpc'], '2.0');
        expect(resp['id'], isNull);
        expect((resp['error'] as Map)['code'], LspErrorCodes.parseError);
      },
    );
  });

  group('Audit regressions — byte transport framing', () {
    test('rejects spoofed X-Content-Length header', () async {
      final incoming = StreamController<List<int>>();
      final result = LspByteStreamChannel.fromByteChannel(
        StreamChannel<List<int>>(
          incoming.stream,
          StreamController<List<int>>().sink,
        ),
      );
      addTearDown(incoming.close);

      final err = Completer<Object>();
      result.channel.stream.listen((_) {}, onError: err.complete);

      incoming.add(ascii.encode('X-Content-Length: 5\r\n\r\nhello'));
      expect(await err.future, isA<FormatException>());
    });

    test('rejects trailing garbage after Content-Length digits', () async {
      final incoming = StreamController<List<int>>();
      final result = LspByteStreamChannel.fromByteChannel(
        StreamChannel<List<int>>(
          incoming.stream,
          StreamController<List<int>>().sink,
        ),
      );
      addTearDown(incoming.close);

      final err = Completer<Object>();
      result.channel.stream.listen((_) {}, onError: err.complete);

      incoming.add(ascii.encode('Content-Length: 10abc\r\n\r\n0123456789'));
      expect(await err.future, isA<FormatException>());
    });

    test(
      'round-trips outgoing payload larger than 64KB without corruption',
      () async {
        final incoming = StreamController<List<int>>();
        final outgoing = StreamController<List<int>>();
        final sender = LspByteStreamChannel.fromByteChannel(
          StreamChannel<List<int>>(incoming.stream, outgoing.sink),
        );
        final receiver = LspByteStreamChannel.fromByteChannel(
          StreamChannel<List<int>>(
            outgoing.stream,
            StreamController<List<int>>().sink,
          ),
        );
        addTearDown(() async {
          await sender.cleanup();
          await receiver.cleanup();
          await incoming.close();
          await outgoing.close();
        });

        final bigText = 'a' * (120 * 1024);
        final received = receiver.channel.stream.first;
        sender.channel.sink.add(<String, Object?>{
          'jsonrpc': '2.0',
          'method': 'big',
          'params': {'text': bigText},
        });

        final msg =
            (await received.timeout(const Duration(seconds: 3)))!
                as Map<String, dynamic>;
        expect((msg['params'] as Map)['text'], bigText);
      },
    );
  });

  group('Audit regressions — generated unions & discriminators', () {
    test(
      'HoverContents.markupContent does not masquerade as MarkedString '
      '(extension type erasure fix)',
      () {
        final hover = HoverContents.markupContent(
          const MarkupContent(kind: MarkupKind.markdown, value: '**hi**'),
        );
        expect(hover.isMarkupContent, isTrue);
        expect(hover.asMarkupContent?.value, '**hi**');
        expect(hover.isMarkedString, isFalse);
        expect(hover.asMarkedString, isNull);
        expect(hover.isMarkedStringList, isFalse);
        expect(hover.asMarkedStringList, isNull);

        final matched = hover.when(
          markupContent: (mc) => 'markup:${mc.value}',
          markedString: (ms) => 'marked',
          markedStringList: (list) => 'list',
        );
        expect(matched, 'markup:**hi**');
      },
    );

    test(
      'DocumentFilter matches NotebookCellTextDocumentFilter even when '
      'language is present',
      () {
        final filter = DocumentFilter.notebookCellTextDocumentFilter(
          const NotebookCellTextDocumentFilter(
            notebook: NotebookCellTextDocumentFilterNotebook.string('jupyter'),
            language: 'python',
          ),
        );
        final kind = filter.when(
          textDocumentFilter: (_) => 'text',
          notebookCellTextDocumentFilter: (nb) => 'notebook:${nb.language}',
        );
        expect(kind, 'notebook:python');
      },
    );

    test(
      'WorkspaceEditDocumentChangesItem discriminates CreateFile, RenameFile, '
      'and DeleteFile accurately',
      () {
        final create = WorkspaceEditDocumentChangesItem.createFile(
          const CreateFile(uri: 'file:///new.dart'),
        );
        final rename = WorkspaceEditDocumentChangesItem.renameFile(
          const RenameFile(
            oldUri: 'file:///old.dart',
            newUri: 'file:///new.dart',
          ),
        );
        final delete = WorkspaceEditDocumentChangesItem.deleteFile(
          const DeleteFile(uri: 'file:///gone.dart'),
        );

        expect(create.isCreateFile, isTrue);
        expect(create.isDeleteFile, isFalse);
        expect(create.isRenameFile, isFalse);

        expect(rename.isRenameFile, isTrue);
        expect(rename.isCreateFile, isFalse);
        expect(rename.isDeleteFile, isFalse);

        expect(delete.isDeleteFile, isTrue);
        expect(delete.isCreateFile, isFalse);
        expect(delete.isRenameFile, isFalse);
      },
    );

    test(
      'TextDocumentFilter and NotebookDocumentFilter preserve all 3 branches',
      () {
        final byLang = TextDocumentFilter.language(
          const TextDocumentFilterLanguage(language: 'dart'),
        );
        final byScheme = TextDocumentFilter.scheme(
          const TextDocumentFilterScheme(scheme: 'file'),
        );
        final byPattern = TextDocumentFilter.pattern(
          const TextDocumentFilterPattern(
            pattern: GlobPattern.pattern('**/*.dart'),
          ),
        );

        expect(byLang.asLanguage?.language, 'dart');
        expect(byScheme.asScheme?.scheme, 'file');
        expect(byPattern.asPattern?.pattern.asPattern, '**/*.dart');

        final nbByType = NotebookDocumentFilter.notebookType(
          const NotebookDocumentFilterNotebookType(notebookType: 'jupyter'),
        );
        final nbByScheme = NotebookDocumentFilter.scheme(
          const NotebookDocumentFilterScheme(scheme: 'file'),
        );
        final nbByPattern = NotebookDocumentFilter.pattern(
          const NotebookDocumentFilterPattern(
            pattern: GlobPattern.pattern('**/*.ipynb'),
          ),
        );

        expect(nbByType.asNotebookType?.notebookType, 'jupyter');
        expect(nbByScheme.asScheme?.scheme, 'file');
        expect(nbByPattern.asPattern?.pattern.asPattern, '**/*.ipynb');
      },
    );
  });

  group('Audit round 2 — typed models, perf, edge cases & DX', () {
    test('newly lifted models round-trip through JSON', () {
      const range = Range(
        start: Position(line: 1, character: 2),
        end: Position(line: 1, character: 5),
      );

      final item = CodeActionResultItem.codeAction(
        const CodeAction(title: 'Organize'),
      );
      expect(
        CodeActionResultItem.fromJson(item.toJson()).asCodeAction?.title,
        'Organize',
      );

      final report = RelatedFullDocumentDiagnosticReport(
        items: const [],
        relatedDocuments: {
          'file:///b.dart': .fullDocumentDiagnosticReport(
            const FullDocumentDiagnosticReport(items: []),
          ),
          'file:///c.dart': .unchangedDocumentDiagnosticReport(
            const UnchangedDocumentDiagnosticReport(resultId: 'r1'),
          ),
        },
      );
      final reportBack = RelatedFullDocumentDiagnosticReport.fromJson(
        report.toJson(),
      );
      expect(
        reportBack
            .relatedDocuments!['file:///b.dart']!
            .isFullDocumentDiagnosticReport,
        isTrue,
      );
      expect(
        reportBack
            .relatedDocuments!['file:///c.dart']!
            .asUnchangedDocumentDiagnosticReport
            ?.resultId,
        'r1',
      );

      final list = CompletionList(
        isIncomplete: false,
        items: const [],
        itemDefaults: CompletionItemDefaults(
          editRange: .editRangeWithInsertReplace(
            const EditRangeWithInsertReplace(insert: range, replace: range),
          ),
        ),
      );
      final listBack = CompletionList.fromJson(list.toJson());
      expect(
        listBack.itemDefaults?.editRange?.asEditRangeWithInsertReplace?.insert,
        range,
      );

      final semCaps = SemanticTokensClientCapabilities(
        requests: ClientSemanticTokensRequestOptions(
          range: const .bool(true),
          full: .clientSemanticTokensRequestFullDelta(
            const ClientSemanticTokensRequestFullDelta(delta: true),
          ),
        ),
        tokenTypes: const ['keyword'],
        tokenModifiers: const [],
        formats: const [TokenFormat.relative],
      );
      final semCapsBack = SemanticTokensClientCapabilities.fromJson(
        semCaps.toJson(),
      );
      expect(semCapsBack.requests.range?.asBool, isTrue);
      expect(
        semCapsBack
            .requests
            .full
            ?.asClientSemanticTokensRequestFullDelta
            ?.delta,
        isTrue,
      );

      final nbChange = NotebookDocumentChangeEvent(
        cells: NotebookDocumentCellChanges(
          textContent: [
            NotebookDocumentCellContentChanges(
              document: const VersionedTextDocumentIdentifier(
                uri: 'file:///cell.py',
                version: 1,
              ),
              changes: [
                .textDocumentContentChangeWholeDocument(
                  const TextDocumentContentChangeWholeDocument(
                    text: 'print(1)',
                  ),
                ),
              ],
            ),
          ],
        ),
      );
      final nbChangeBack = NotebookDocumentChangeEvent.fromJson(
        nbChange.toJson(),
      );
      expect(
        nbChangeBack.cells?.textContent?.single.document.uri,
        'file:///cell.py',
      );

      const nbFilter = NotebookDocumentFilterWithNotebook(
        notebook: .string('jupyter'),
        cells: [NotebookCellLanguage(language: 'python')],
      );
      final selector =
          // Generated union type + factory identifier exceeds 80 columns.
          // ignore: lines_longer_than_80_chars
          NotebookDocumentSyncOptionsNotebookSelectorItem.notebookDocumentFilterWithNotebook(
            nbFilter,
          );
      final selectorBack =
          NotebookDocumentSyncOptionsNotebookSelectorItem.fromJson(
            selector.toJson(),
          );
      expect(
        selectorBack.asNotebookDocumentFilterWithNotebook?.notebook.asString,
        'jupyter',
      );
      expect(
        selectorBack
            .asNotebookDocumentFilterWithNotebook
            ?.cells
            ?.single
            .language,
        'python',
      );
    });

    test('synchronous FutureOr handlers work with middleware', () async {
      final controller = StreamChannelController<Object?>();
      final seenNotifs = <String>[];
      var middlewareCalls = 0;

      final server = LspServer.fromJsonChannel(controller.local)
        ..addMiddleware(
          LspMiddleware.fromFunction((req, next) {
            middlewareCalls++;
            return next(req);
          }),
        )
        ..general.onInitialize(
          (params, context) =>
              const InitializeResult(capabilities: ServerCapabilities()),
        )
        ..textDocument.onHover(
          (params, context) => 'sync hover'.toMarkdownHover(),
        )
        ..textDocument.onDidOpen(
          (params, context) => seenNotifs.add(params.textDocument.uri),
        );
      unawaited(server.listen());
      addTearDown(server.close);

      final client = LspClient.fromJsonChannel(controller.foreign);
      addTearDown(client.close);

      await client.start(capabilities: const ClientCapabilities());
      client.server.textDocument.didOpen(
        const DidOpenTextDocumentParams(
          textDocument: TextDocumentItem(
            uri: 'file:///sync.dart',
            languageId: LanguageKind.dart,
            version: 1,
            text: '',
          ),
        ),
      );

      final hover = await client.server.textDocument.hover(
        const HoverParams(
          textDocument: TextDocumentIdentifier(uri: 'file:///sync.dart'),
          position: Position(line: 0, character: 0),
        ),
      );
      expect(hover?.contents.asMarkupContent?.value, 'sync hover');
      expect(seenNotifs, ['file:///sync.dart']);
      expect(middlewareCalls, greaterThanOrEqualTo(3));
    });

    test(
      'fused UTF-8 JSON decoder handles split multi-byte chunks, errors, and '
      'direct ASCII Content-Length headers',
      () async {
        final incoming = StreamController<List<int>>();
        final outgoing = StreamController<List<int>>();
        final sender = LspByteStreamChannel.fromByteChannel(
          StreamChannel<List<int>>(incoming.stream, outgoing.sink),
        );
        final receiver = LspByteStreamChannel.fromByteChannel(
          StreamChannel<List<int>>(
            outgoing.stream,
            StreamController<List<int>>().sink,
          ),
        );
        addTearDown(() async {
          await sender.cleanup();
          await receiver.cleanup();
          await incoming.close();
          await outgoing.close();
        });

        final events = <Object?>[];
        final errors = <Object>[];
        final done = Completer<void>();
        receiver.channel.stream.listen(
          (event) {
            events.add(event);
            if (events.length == 3 && !done.isCompleted) {
              done.complete();
            }
          },
          onError: errors.add,
        );

        // 1) Multi-byte UTF-8 Cyrillic + emoji split 1 byte at a time.
        final payload = utf8.encode('{"msg":"Привет 🚀"}');
        final frame1 = [
          ...ascii.encode('Content-Length: ${payload.length}\r\n\r\n'),
          ...payload,
        ];
        for (final b in frame1) {
          outgoing.add([b]);
        }

        // 2) Invalid JSON followed by invalid UTF-8, then valid messages.
        final badJson = ascii.encode('{bad');
        outgoing
          ..add(ascii.encode('Content-Length: ${badJson.length}\r\n\r\n'))
          ..add(badJson)
          ..add(ascii.encode('Content-Length: 2\r\n\r\n'))
          ..add([0xff, 0xfe]);

        // 3) Direct ASCII framing for 1-digit, ~2KB, and >64KB payloads.
        sender.channel.sink
          ..add(<String, Object?>{})
          ..add(<String, Object?>{'data': 'x' * 2048});

        await done.future.timeout(const Duration(seconds: 3));
        expect(errors, hasLength(2));
        expect(errors[0], isA<FormatException>());
        expect(errors[1], isA<FormatException>());
        expect((events[0]! as Map)['msg'], 'Привет 🚀');
        expect(events[1], isEmpty);
        expect((events[2]! as Map)['data'], 'x' * 2048);
      },
    );

    test('lazy CancellationToken handles all lifecycle orders', () async {
      // Cancel without ever accessing onCancelled.
      final t1 = CancellationToken()
        ..cancel()
        ..dispose();
      expect(t1.isCancelled, isTrue);
      expect(await t1.onCancelled.isEmpty, isTrue);

      // Subscribe before cancel.
      final t2 = CancellationToken();
      final fired = Completer<void>();
      t2.onCancelled.listen((_) => fired.complete());
      t2.cancel();
      await fired.future.timeout(const Duration(seconds: 2));
      t2.dispose();

      // Access onCancelled after dispose without cancel.
      final t3 = CancellationToken()..dispose();
      expect(await t3.onCancelled.isEmpty, isTrue);
    });

    test('outgoing request timeout cleans up pending request entry', () async {
      final controller = StreamChannelController<Object?>();
      final server = LspServer.fromJsonChannel(controller.local)
        ..general.onInitialize(
          (params, context) =>
              const InitializeResult(capabilities: ServerCapabilities()),
        )
        ..textDocument.onHover((params, context) async {
          await context.cancellationToken.onCancelled.first;
          throw LspException.requestCancelled('cancelled');
        });
      unawaited(server.listen());
      addTearDown(server.close);

      final client = LspClient.fromJsonChannel(controller.foreign);
      addTearDown(client.close);

      await client.start(capabilities: const ClientCapabilities());
      await expectLater(
        client.server.textDocument.hover(
          const HoverParams(
            textDocument: TextDocumentIdentifier(uri: 'file:///slow.dart'),
            position: Position(line: 0, character: 0),
          ),
          timeout: const Duration(milliseconds: 50),
        ),
        throwsA(
          isA<LspException>().having(
            (e) => e.code,
            'code',
            LspErrorCodes.requestCancelled,
          ),
        ),
      );
      expect(client.connection.pendingOutgoingRequestCount, 0);
    });

    test(
      'duplicate in-flight incoming request id is rejected without disrupting '
      'the active request',
      () async {
        final incoming = StreamController<Object?>();
        final outgoing = StreamController<Object?>.broadcast();
        final conn = LspConnection(
          StreamChannel<Object?>(incoming.stream, outgoing.sink),
        );
        final releaseFirst = Completer<void>();
        final firstStarted = Completer<void>();
        conn
          ..registerRequestHandler(
            RequestMethod.initialize,
            (params, context) => <String, Object?>{
              'capabilities': <String, Object?>{},
            },
          )
          ..registerRequestHandler(RequestMethod.hover, (p, context) async {
            if (!firstStarted.isCompleted) {
              firstStarted.complete();
            }
            await releaseFirst.future;
            return context.cancellationToken.isCancelled
                ? 'cancelled'
                : {'contents': 'ok'};
          });
        unawaited(conn.listen());
        addTearDown(() async {
          await conn.close();
          await incoming.close();
          await outgoing.close();
        });

        final responses = <Map<String, Object?>>[];
        outgoing.stream.listen((e) {
          responses.add(e! as Map<String, Object?>);
        });

        incoming.add({
          'jsonrpc': '2.0',
          'id': 1,
          'method': 'initialize',
          'params': {'capabilities': <String, Object?>{}},
        });
        await Future<void>.delayed(Duration.zero);

        incoming.add({
          'jsonrpc': '2.0',
          'id': 42,
          'method': 'textDocument/hover',
          'params': {
            'textDocument': {'uri': 'file:///a.dart'},
            'position': {'line': 0, 'character': 0},
          },
        });
        await firstStarted.future.timeout(const Duration(seconds: 2));

        // Duplicate id 42 while first request 42 is still in flight.
        incoming.add({
          'jsonrpc': '2.0',
          'id': 42,
          'method': 'textDocument/hover',
          'params': {
            'textDocument': {'uri': 'file:///a.dart'},
            'position': {'line': 0, 'character': 0},
          },
        });
        await Future<void>.delayed(Duration.zero);

        final dupError = responses.lastWhere((m) => m['id'] == 42);
        expect(
          (dupError['error']! as Map)['code'],
          LspErrorCodes.invalidRequest,
        );
        expect(conn.activeRequestCount, 1);

        releaseFirst.complete();
        await Future<void>.delayed(Duration.zero);
        expect(conn.activeRequestCount, 0);
        final firstOk = responses.lastWhere(
          (m) => m['id'] == 42 && m.containsKey('result'),
        );
        expect((firstOk['result']! as Map)['contents'], 'ok');
      },
    );

    test(
      'client shutdown failure reverts client state to initialized',
      () async {
        final controller = StreamChannelController<Object?>();
        final server = LspServer.fromJsonChannel(controller.local)
          ..general.onInitialize(
            (params, context) =>
                const InitializeResult(capabilities: ServerCapabilities()),
          )
          ..general.onShutdown((context) {
            throw LspException.internalError('shutdown failed');
          });
        unawaited(server.listen());
        addTearDown(server.close);

        final client = LspClient.fromJsonChannel(controller.foreign);
        addTearDown(client.close);

        await client.start(capabilities: const ClientCapabilities());
        expect(client.state, LspState.initialized);

        await expectLater(
          client.server.general.shutdown(),
          throwsA(
            isA<LspException>().having(
              (e) => e.code,
              'code',
              LspErrorCodes.internalError,
            ),
          ),
        );
        expect(client.state, LspState.initialized);
      },
    );

    test(
      'expanded CapabilitiesInferer, LspEndpoint custom methods, and '
      'model_extensions work end-to-end',
      () async {
        final controller = StreamChannelController<Object?>();
        final server = LspServer.fromJsonChannel(controller.local)
          ..general.onInitialize(
            (params, context) =>
                const InitializeResult(capabilities: ServerCapabilities()),
          )
          ..textDocument.onCompletion((p, c) => CompletionResult.nullValue())
          ..completionItem.onResolve((p, c) => p)
          ..textDocument.onCodeAction((p, c) => null)
          ..codeAction.onResolve((p, c) => p)
          ..textDocument.onCodeLens((p, c) => null)
          ..codeLens.onResolve((p, c) => p)
          ..textDocument.onDocumentLink((p, c) => null)
          ..documentLink.onResolve((p, c) => p)
          ..textDocument.onInlayHint((p, c) => null)
          ..inlayHint.onResolve((p, c) => p)
          ..workspace.onSymbol((p, c) => SymbolResult.nullValue())
          ..workspaceSymbol.onResolve((p, c) => p)
          ..textDocument.onRename((p, c) => null)
          ..textDocument.onPrepareRename((p, c) => null)
          ..workspace.onDiagnostic(
            (p, c) => const WorkspaceDiagnosticReport(items: []),
          )
          ..workspace.onWillCreateFiles((p, c) => null)
          ..workspace.onDidDeleteFiles((p, c) {})
          ..textDocument.onWillSave((p, c) {})
          ..textDocument.onWillSaveWaitUntil((p, c) => null)
          ..textDocument.onDidSave((p, c) {})
          ..workspace.onExecuteCommand((p, c) => null)
          ..onCustomRequest(
            'custom/ping',
            (params, context) => {'echo': params},
          );

        final caps = server.inferCapabilities(executeCommands: ['my.cmd']);
        expect(caps.completionProvider?.resolveProvider, isTrue);
        expect(
          caps.codeActionProvider?.asCodeActionOptions?.resolveProvider,
          isTrue,
        );
        expect(caps.codeLensProvider?.resolveProvider, isTrue);
        expect(caps.documentLinkProvider?.resolveProvider, isTrue);
        expect(
          caps.inlayHintProvider?.asInlayHintOptions?.resolveProvider,
          isTrue,
        );
        expect(
          caps
              .workspaceSymbolProvider
              ?.asWorkspaceSymbolOptions
              ?.resolveProvider,
          isTrue,
        );
        expect(caps.renameProvider?.asRenameOptions?.prepareProvider, isTrue);
        expect(
          caps.diagnosticProvider?.asDiagnosticOptions?.workspaceDiagnostics,
          isTrue,
        );
        expect(caps.workspace?.fileOperations?.willCreate, isNotNull);
        expect(caps.workspace?.fileOperations?.didDelete, isNotNull);
        expect(caps.workspace?.fileOperations?.didCreate, isNull);
        expect(caps.workspace?.fileOperations?.willRename, isNull);
        expect(caps.executeCommandProvider?.commands, ['my.cmd']);
        final sync = caps.textDocumentSync?.asTextDocumentSyncOptions;
        expect(sync?.willSave, isTrue);
        expect(sync?.willSaveWaitUntil, isTrue);
        expect(sync?.save?.asBool, isTrue);

        expect(
          const LSPMethod.custom('x'),
          equals(const CustomLspMethod('x')),
        );
        expect(const CustomLspMethod('x').toString(), 'CustomLspMethod(x)');

        final progressReceived = <ProgressParams>[];
        final client = LspClient.fromJsonChannel(controller.foreign)
          ..general.onProgress((params, context) {
            progressReceived.add(params);
          });
        final customNotif = Completer<Object?>();
        client.onCustomNotification('custom/event', (params, context) {
          customNotif.complete(params);
        });

        unawaited(server.listen());
        addTearDown(server.close);
        addTearDown(client.close);

        await client.start(capabilities: const ClientCapabilities());
        final pong = await client.sendCustomRequest(
          'custom/ping',
          params: 'hi',
        );
        expect(pong, {'echo': 'hi'});

        server.sendCustomNotification('custom/event', {'ok': true});
        expect(await customNotif.future, {'ok': true});

        const token = ProgressToken.string('job-1');
        server.client
          ..beginProgress(token, title: 'Indexing', percentage: 0)
          ..reportProgress(token, message: 'half', percentage: 50)
          ..endProgress(token, message: 'done');
        await Future<void>.delayed(Duration.zero);
        expect(progressReceived, hasLength(3));
        expect(progressReceived[0].asWorkDoneBegin?.title, 'Indexing');
        expect(progressReceived[1].asWorkDoneReport?.percentage, 50);
        expect(progressReceived[2].asWorkDoneEnd?.message, 'done');

        const p1 = Position(line: 1, character: 2);
        const p2 = Position(line: 1, character: 5);
        const p3 = Position(line: 2, character: 0);
        expect(p1 < p2, isTrue);
        expect(p2 <= p3, isTrue);
        expect(p3 > p2, isTrue);
        expect(p1 >= p1, isTrue);
        expect(p1.compareTo(p1), 0);

        const r1 = Range(start: p1, end: p2);
        const r2 = Range(start: p1, end: p3);
        const collapsed = Range(start: p1, end: p1);
        expect(collapsed.isCollapsed, isTrue);
        expect(r1.isCollapsed, isFalse);
        expect(r1.contains(const Position(line: 1, character: 3)), isTrue);
        expect(r2.containsRange(r1), isTrue);
        expect(r1.overlaps(r2), isTrue);
        expect(
          'plain'.toPlainTextHover().contents.asMarkupContent?.value,
          'plain',
        );
      },
    );

    test(
      'DefinitionResult and DeclarationResult serialize and decode '
      'LocationLink lists accurately',
      () {
        const range = Range(
          start: Position(line: 0, character: 0),
          end: Position(line: 0, character: 4),
        );
        const link = LocationLink(
          targetUri: 'file:///target.dart',
          targetRange: range,
          targetSelectionRange: range,
        );
        const loc = Location(uri: 'file:///loc.dart', range: range);

        final linkResult = DefinitionResult.definitionLinkList([link]);
        final linkJson = linkResult.toJson()! as List;
        expect(linkJson.single, isA<Map<String, dynamic>>());

        final decodedLink = DefinitionResult.fromJson(linkJson);
        expect(decodedLink.isDefinitionLinkList, isTrue);
        expect(decodedLink.isDefinition, isFalse);
        expect(
          decodedLink.asDefinitionLinkList!.single.targetUri,
          'file:///target.dart',
        );
        expect(
          decodedLink.when(
            definition: (_) => 'def',
            definitionLinkList: (links) => 'links:${links.single.targetUri}',
            nullValue: () => 'null',
          ),
          'links:file:///target.dart',
        );

        final decodedLoc = DefinitionResult.fromJson([loc.toJson()]);
        expect(decodedLoc.isDefinition, isTrue);
        expect(decodedLoc.isDefinitionLinkList, isFalse);
        expect(
          decodedLoc.when(
            definition: (d) => 'def:${d.asLocationList!.single.uri}',
            definitionLinkList: (_) => 'links',
            nullValue: () => 'null',
          ),
          'def:file:///loc.dart',
        );

        final declResult = DeclarationResult.declarationLinkList([link]);
        final decodedDecl = DeclarationResult.fromJson(declResult.toJson());
        expect(decodedDecl.isDeclarationLinkList, isTrue);
        expect(decodedDecl.isDeclaration, isFalse);
        expect(
          decodedDecl.asDeclarationLinkList!.single.targetUri,
          'file:///target.dart',
        );
      },
    );

    test(
      'CodeActionResultItem distinguishes CodeAction with embedded Command '
      'from standalone Command',
      () {
        const cmd = Command(title: 'Run', command: 'dart.fix');
        final actionWithCmd = CodeActionResultItem.codeAction(
          const CodeAction(title: 'Fix', command: cmd),
        );
        final decodedAction = CodeActionResultItem.fromJson(
          actionWithCmd.toJson(),
        );
        expect(decodedAction.isCodeAction, isTrue);
        expect(decodedAction.isCommand, isFalse);
        expect(decodedAction.asCommand, isNull);
        expect(decodedAction.asCodeAction?.command?.command, 'dart.fix');
        expect(
          decodedAction.when(
            command: (_) => 'command',
            codeAction: (a) => 'action:${a.command?.command}',
          ),
          'action:dart.fix',
        );

        final cmdItem = CodeActionResultItem.command(cmd);
        final decodedCmd = CodeActionResultItem.fromJson(cmdItem.toJson());
        expect(decodedCmd.isCommand, isTrue);
        expect(decodedCmd.isCodeAction, isFalse);
        expect(decodedCmd.asCommand?.command, 'dart.fix');
      },
    );

    test(
      'null list-union results do not throw on is* getters',
      () {
        final docNull = DocumentSymbolResult.nullValue();
        expect(docNull.isSymbolInformationList, isFalse);
        expect(docNull.isDocumentSymbolList, isFalse);

        final symNull = SymbolResult.nullValue();
        expect(symNull.isSymbolInformationList, isFalse);
        expect(symNull.isWorkspaceSymbolList, isFalse);

        final defNull = DefinitionResult.nullValue();
        expect(defNull.isDefinition, isFalse);
        expect(defNull.isDefinitionLinkList, isFalse);
      },
    );

    test(
      'SymbolResult discriminates lazy WorkspaceSymbol without range',
      () {
        final ws = WorkspaceSymbol(
          name: 'MyClass',
          kind: SymbolKind.class$,
          location: WorkspaceSymbolLocation.locationUriOnly(
            const LocationUriOnly(uri: 'file:///a.dart'),
          ),
        );
        final decoded = SymbolResult.fromJson([ws.toJson()]);
        expect(decoded.isSymbolInformationList, isFalse);
        expect(decoded.isWorkspaceSymbolList, isTrue);
        expect(
          decoded.when(
            symbolInformationList: (_) => 'symInfo',
            workspaceSymbolList: (items) =>
                'ws:${items.single.location.asLocationUriOnly?.uri}',
            nullValue: () => 'null',
          ),
          'ws:file:///a.dart',
        );
      },
    );
  });
}
