import 'package:pro_lsp/pro_lsp.dart';
import 'package:test/test.dart';

import 'support/connection_harness.dart';

void main() {
  group('LspConnection request-id correlation', () {
    late ConnectionHarness h;

    setUp(() => h = ConnectionHarness());
    tearDown(() => h.dispose());

    test(
      'malformed requests rejected pre-dispatch do not leak active entries',
      () async {
        await h.initialize();
        expect(h.connection.activeRequestCount, 0);

        final bad1 = h.rawOutgoing.firstWhere(
          (m) => m is Map && (m['error'] as Map?)?['code'] == -32600,
        );
        h
          ..feed(<String, dynamic>{
            // missing "jsonrpc"
            'id': 100,
            'method': 'textDocument/hover',
            'params': <String, dynamic>{'x': 1},
          })
          ..feed(<String, dynamic>{
            'jsonrpc': '1.0', // wrong version
            'id': 101,
            'method': 'textDocument/hover',
            'params': <String, dynamic>{'x': 1},
          })
          ..feed(<String, dynamic>{
            'jsonrpc': '2.0',
            'id': <int>[1, 2], // invalid id type
            'method': 'textDocument/hover',
            'params': <String, dynamic>{'x': 1},
          });

        await bad1;

        h.connection.registerRequestHandler(
          RequestMethod.hover,
          (params, context) async => <String, dynamic>{'contents': 'ok'},
        );
        await h.sendRequest(
          200,
          'textDocument/hover',
          <String, dynamic>{'x': 1},
        );

        expect(h.connection.activeRequestCount, 0);
      },
    );

    test(
      r'a dispatched request correlates $/cancelRequest and cleans up',
      () async {
        await h.initialize();

        final started = <void>[];
        h.connection.registerRequestHandler(RequestMethod.hover, (
          params,
          context,
        ) async {
          started.add(null);
          await context.cancellationToken.onCancelled.first;
          context.cancellationToken.throwIfCancelled();
          return <String, dynamic>{'contents': 'unreachable'};
        });

        final response = h.responseFor(7);
        h.feed(<String, dynamic>{
          'jsonrpc': '2.0',
          'id': 7,
          'method': 'textDocument/hover',
          'params': <String, dynamic>{'x': 1},
        });

        await Future<void>.delayed(Duration.zero);
        expect(started, hasLength(1));
        expect(h.connection.activeRequestCount, 1);

        h.feed(<String, dynamic>{
          'jsonrpc': '2.0',
          'method': r'$/cancelRequest',
          'params': <String, dynamic>{'id': 7},
        });

        final r = await response;
        expect((r['error'] as Map)['code'], LspErrorCodes.requestCancelled);
        expect(h.connection.activeRequestCount, 0);
      },
    );

    test(
      'parameterless request (no params key) preserves id, isNotification == '
      'false, and supports cancellation',
      () async {
        await h.initialize();

        Object? seenId;
        bool? seenIsNotification;
        h.connection.registerRequestHandler(
          RequestMethod.codeLensRefresh,
          (params, context) async {
            seenId = context.id;
            seenIsNotification = context.isNotification;
            await context.cancellationToken.onCancelled.first;
            context.cancellationToken.throwIfCancelled();
            return null;
          },
        );

        final response = h.responseFor(55);
        // Intentionally omit 'params' completely.
        h.feed(<String, dynamic>{
          'jsonrpc': '2.0',
          'id': 55,
          'method': 'workspace/codeLens/refresh',
        });

        await Future<void>.delayed(Duration.zero);
        expect(seenId, 55);
        expect(seenIsNotification, isFalse);

        h.feed(<String, dynamic>{
          'jsonrpc': '2.0',
          'method': r'$/cancelRequest',
          'params': <String, dynamic>{'id': 55},
        });

        final r = await response;
        expect((r['error'] as Map)['code'], LspErrorCodes.requestCancelled);
        expect(h.connection.activeRequestCount, 0);
      },
    );
  });
}
