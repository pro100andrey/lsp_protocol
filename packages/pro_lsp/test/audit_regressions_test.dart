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
          ..general.onInitialize((params, context) async {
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
            (params, context) async =>
                const InitializeResult(capabilities: ServerCapabilities()),
          );
        final client = LspClient.fromJsonChannel(controller.foreign);
        addTearDown(client.close);

        final firstSeen = <String>[];
        final unsub1 = client.window.onLogMessage((params, context) async {
          firstSeen.add(params.message);
        });

        unawaited(server.listen());
        await client.start(capabilities: const ClientCapabilities());

        unsub1();

        final secondSeen = Completer<String>();
        final unsub2 = client.window.onLogMessage((params, context) async {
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
            (params, context) async =>
                const InitializeResult(capabilities: ServerCapabilities()),
          );
        final client = LspClient.fromJsonChannel(controller.foreign);
        addTearDown(client.close);

        var count = 0;
        final done = Completer<void>();
        final unsub = client.textDocument.onPublishDiagnostics((p, c) async {
          count++;
        });
        client.window.onLogMessage((p, c) async {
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
            (params, context) async =>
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
            (params, context) async => [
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
              languageId: 'dart',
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
            (params, context) async => logReceived.complete(params.message),
          )
          ..general.onProgress(
            (params, context) async => progressReceived.complete(params.token),
          )
          ..window.onShowMessageRequest(
            (params, context) async => const MessageActionItem(title: 'Yes'),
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
            (params, context) async =>
                const InitializeResult(capabilities: ServerCapabilities()),
          )
          ..general.onShutdown((context) async {
            shutdownCalled = true;
          })
          ..general.onExit((context) async {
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
            (params, context) async =>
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
            ..textDocument.onHover((p, c) async => null)
            ..textDocument.onSignatureHelp((p, c) async => null)
            ..textDocument.onCodeLens((p, c) async => null)
            ..textDocument.onDocumentLink((p, c) async => null)
            ..workspace.onSymbol((p, c) async => SymbolResult.nullValue())
            ..textDocument.onSemanticTokensFull((p, c) async => null);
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
        final byLang = TextDocumentFilter.language(language: 'dart');
        final byScheme = TextDocumentFilter.scheme(scheme: 'file');
        final byPattern = TextDocumentFilter.pattern(pattern: '**/*.dart');

        expect(byLang.asLanguage?.language, 'dart');
        expect(byScheme.asScheme?.scheme, 'file');
        expect(byPattern.asPattern?.pattern, '**/*.dart');

        final nbByType = NotebookDocumentFilter.notebookType(
          notebookType: 'jupyter',
        );
        final nbByScheme = NotebookDocumentFilter.scheme(scheme: 'file');
        final nbByPattern = NotebookDocumentFilter.pattern(
          pattern: '**/*.ipynb',
        );

        expect(nbByType.asNotebookType?.notebookType, 'jupyter');
        expect(nbByScheme.asScheme?.scheme, 'file');
        expect(nbByPattern.asPattern?.pattern, '**/*.ipynb');
      },
    );
  });
}
