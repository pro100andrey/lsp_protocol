# Changelog

## 0.3.0

### Breaking changes

* **Upgraded the generated bindings to LSP 3.18.** Models are now generated from
  the LSP 3.18 meta-model:
  * **New requests** — dynamic text document content
    (`workspace/textDocumentContent` and `workspace/textDocumentContent/refresh`).
  * **New enumerations** — `LanguageKind`, `TraceValue`, `CodeActionTag`,
    `ApplyKind`.
  * **New structures** — `SnippetTextEdit`, `WorkspaceEditMetadata`,
    `CodeActionKindDocumentation`, `CompletionItemApplyKinds`, the
    `TextDocumentContent*` family, structured `TextDocumentFilter*` /
    `NotebookDocumentFilter*` (relative-pattern support), `WorkspaceOptions`,
    and named `ClientInfo` / `ServerInfo` capability options promoted from
    inline records.
  * **New properties** — `Command.tooltip`, `CompletionList.applyKind`,
    `CodeAction.tags`, `CodeLensClientCapabilities.resolveSupport`,
    `WorkspaceEditClientCapabilities.{metadataSupport,snippetEditSupport}`,
    `ApplyWorkspaceEditParams.metadata`,
    `DiagnosticClientCapabilities.markupMessageSupport`,
    `WorkspaceOptions.textDocumentContent`, and more.
  * **API shape changes:**
    * `InitializeResult.serverInfo` / `InitializeParams.clientInfo` (and
      `LspClient.start(clientInfo:)`) now take `ServerInfo` / `ClientInfo`
      instead of anonymous records.
    * `TextDocumentItem.languageId` is now `LanguageKind` instead of `String`.
    * `Diagnostic.message` is now the `DiagnosticMessage` union (string or
      markup).
    * `SignatureHelp.activeParameter` / `SignatureInformation.activeParameter`
      are now nullable.
    * Union accessors renamed where underlying members became named structures
      (e.g. `TextDocumentContentChangeEvent` and `WorkspaceSymbolLocation`).
* **Unified the middleware and handler request context.** `LspMiddleware` now
  receives the same `LspRequest` that handlers do, gaining `resolve<T>()` /
  `tryResolve<T>()`, `cancellationToken`, `connection`, and `isNotification`.
  The separate `LspIncomingRequest` class is removed and `requestId` is renamed
  to `id`. Params can be rewritten by mutating `request.params` before `next()`;
  the request is sealed read-only once the handler runs.
* Removed the `package:json_rpc_2` dependency in favor of an internal,
  dependency-free JSON-RPC 2.0 peer (`JsonRpcPeer`).
* Normalized acronym casing per Effective Dart in generated identifiers:
  `LSPAny.lspObject` / `LSPAny.lspArray` and `PositionEncodingKind.utf16` /
  `utf8` / `utf32`.
* Switched method enum and handler/sender names to namespace-relative camelCase
  for multi-segment paths (e.g. `semanticTokensFull`,
  `semanticTokensFullDelta`, `semanticTokensRange`, `workDoneProgressCreate`,
  `workDoneProgressCancel`, `foldingRangeRefresh`, `textDocumentDiagnostic`,
  `workspaceDiagnostic`).
* Eliminated untyped `Object` leaks by recursively lifting inline unions and
  preserving nested Dart 3 record types:
  * `textDocument/codeAction` now returns `List<CodeActionResultItem>?`
    instead of `List<Object>?`.
  * `relatedDocuments` on diagnostic reports now uses typed
    `*RelatedDocumentsValue` union maps instead of `Map<String, Object>`.
  * `CompletionList.itemDefaults.editRange` now uses
    `CompletionListItemDefaultsEditRange?`.
  * `SemanticTokensClientCapabilities.requests` now uses
    `SemanticTokensClientCapabilitiesRequestsRange?` and
    `SemanticTokensClientCapabilitiesRequestsFull?`.
  * `NotebookDocumentSyncOptionsNotebookSelectorItem` now uses typed
    `NotebookDocumentSyncOptionsNotebookSelectorItemNotebook` and
    `List<({String language})>`.
  * `NotebookDocumentChangeEvent.cells.textContent` now uses
    `List<({VersionedTextDocumentIdentifier document, List<TextDocumentContentChangeEvent> changes})>?`.
* Preserved all three branches of `TextDocumentFilter` (`language`, `scheme`,
  `pattern`) and `NotebookDocumentFilter` (`notebookType`, `scheme`,
  `pattern`).
* `Client*Handlers` notification registration methods now return
  `void Function()` unsubscribe callbacks (matching server notification
  handlers).

### Added

* Request and notification handlers now accept `FutureOr<T>` / `FutureOr<void>`,
  allowing zero-boilerplate synchronous handlers alongside `async` callbacks.
* Generated exhaustive `.when<R>(...)` and partial `.maybeWhen<R>(orElse: ..., ...)`
  pattern-matching methods on all union extension types.
* Added `LspServer.fromJsonChannel` and `LspClient.fromJsonChannel` for
  pre-decoded JSON-RPC transports (WebSockets, worker isolates, in-memory
  tests).
* Added `LspClient.shutdown({Duration? timeout})` to send `shutdown`, send
  `exit`, and close the client cleanly.
* Added `CapabilitiesInferer` and `server.inferCapabilities(...)` to auto-infer
  `ServerCapabilities` from registered handlers — including all six `*/resolve`
  providers, `prepareRename`, `workspaceDiagnostics`, all six
  `workspace.fileOperations` entries, `willSave` / `willSaveWaitUntil` /
  `didSave`, `executeCommand`, `onTypeFormatting`, and `textDocumentContent`.
* Added `CustomLspMethod` / `LSPMethod.custom(...)` and direct custom-method
  helpers on `LspEndpoint` (`onCustomRequest`, `onCustomNotification`,
  `sendCustomRequest`, `sendCustomNotification`).
* Moved DI helpers (`register`, `resolve`, `tryResolve`) onto `LspEndpoint`.
* Added `LspErrorCodes.serverCancelled` (`-32802`) and
  `LspErrorCodes.requestFailed` (`-32803`) plus matching `LspException`
  factories.
* Added ergonomics extensions in `model_extensions.dart`: `Position` comparison
  operators, `Range` helpers (`isCollapsed`, `contains`, `containsRange`,
  `overlaps`), `String` helpers (`toMarkdown`, `toPlainText`,
  `toMarkdownHover`, `toPlainTextHover`), and typed `WorkDoneProgress` helpers
  (`beginProgress`, `reportProgress`, `endProgress`, `asWorkDoneBegin`,
  `asWorkDoneReport`, `asWorkDoneEnd`).
* Emitted full `@since` version history from multi-version `sinceTags` (e.g.
  `ServerInfo`, `ClientInfo`).

### Fixed & Optimized

* Replaced `json_rpc_2` with an internal JSON-RPC 2.0 peer that propagates exact
  wire IDs for parameterless requests (`shutdown`, `workspace/*/refresh`),
  triggers `$/cancelRequest` immediately before sibling batch items, replies
  with `-32700 Parse error` on framing/JSON `FormatException`s, preserves
  `LspException.data` verbatim, and supports clean handler replacement and
  notification re-subscription.
* Hardened and accelerated `LspByteStreamChannel`: strict line-anchored
  `Content-Length` parsing, O(N) incremental header scanning, fused
  UTF-8 + JSON chunked decoding via `ByteConversionSink.addSlice`, direct ASCII
  `Content-Length` header writing, 64 KB buffer retention hysteresis, and
  zero-copy multi-chunk writes for payloads over 64 KB.
* Optimized runtime hot paths: lazy `StreamController` inside
  `CancellationToken`, copy-on-write notification handler lists, precompiled
  middleware chain, and collection-`for` list encoding/decoding in generated
  code.
* Fixed union runtime bugs: eliminated `value is ErasedExtType` checks across
  all generated unions, fixed literal tag discrimination for `CreateFile` /
  `RenameFile` / `DeleteFile`, fixed `DefinitionLink` / `DeclarationLink` alias
  serialization and decoding, fixed `CodeAction` (with embedded `command`) vs
  `Command` discrimination, fixed `WorkspaceSymbol` (without `range`) vs
  `SymbolInformation` discrimination, fixed `&&`/`||` precedence on nullable
  list-union `is*` getters, and fixed `List<LSPAny>` null handling in
  `workspace/configuration`.
* Fixed lifecycle edge cases: rejected duplicate `initialize` without resetting
  state, allowed spec-compliant server→client messages during client
  `initializing`, rejected duplicate in-flight incoming request IDs with
  `-32600 Invalid Request`, cleaned up timed-out outgoing requests via
  `abandonRequest`, and reverted client state to `initialized` if `shutdown`
  fails.
* Generator hygiene: compiled doc-comment regexes once, warned on unknown LSP
  base types, derived union nullability from a single `containsNull` source of
  truth on `ResolvedType`, unified client/server API generation via
  `SideConfig`, and split property flattening and union analysis into
  `PropertyResolver` and `UnionClassifier`.

## 0.2.1

* **Fixed: nullable-union request results crashed on a `null` response.** Typed
  senders for results whose union includes `null` (e.g. `textDocument/definition`,
  `completion`, `implementation`, `typeDefinition`, `declaration`,
  `documentSymbol`, `inlineCompletion`, `semanticTokens/full/delta`,
  `workspace/symbol`) cast the raw payload as non-null `Object` before
  `fromJson`. When the server legitimately returned `null` (e.g. nothing
  resolves under the cursor) this threw `type 'Null' is not a subtype of type
  'Object'`. The code generator now casts `raw as Object?` for unions whose
  representation is nullable, so a `null` response decodes to the union's null
  variant. Non-nullable union results (`textDocument/diagnostic`,
  `prepareRename`) are unchanged. Generated code only — no API change.

## 0.2.0

* **Fixed (behavior change): `LspClient` now receives server→client messages.**
  Previously the connection's lifecycle state advanced only on an *incoming*
  `initialize` request (the server role). A client drives the handshake by
  *sending* `initialize`, so its state stayed `uninitialized` and every incoming
  server→client message (`textDocument/publishDiagnostics`, `window/*`,
  `$/progress`, `workspace/configuration`, `window/showMessageRequest`,
  `client/registerCapability`, …) was rejected by the state machine and silently
  dropped — handlers were never invoked. `LspClient.start()` now advances its own
  state after the handshake, so these handlers fire as expected. If you relied on
  the previous (broken) behavior of these notifications never arriving, this is a
  behavior change.
* **Added:** `LspConnection.markInitialized()` — marks a connection
  `initialized` from the *client* side (the state machine only auto-advances on
  an incoming `initialize`, which a client never receives). Called automatically
  by `LspClient.start()`; exposed for callers that drive the handshake manually
  via the low-level `listen()`.
* **Added:** `LspClient.telemetry` namespace getter
  (`ClientTelemetryHandlers`), completing the set of incoming server→client
  handler namespaces on the client. Previously `telemetry/event` could only be
  handled by reaching into `connection` directly.
* Documentation restructured: `README.md` is now a concise overview (pitch,
  quick start, install) that links into a new [`doc/`](doc/README.md) tree —
  task-oriented guides plus a per-method reference covering every LSP request
  and notification with "what / when / example". Examples are distilled from the
  package's end-to-end tests, so they track the current API.
* Generated model files that contain LSP-mandated `@Deprecated` members again
  carry `ignore_for_file: remove_deprecations_in_breaking_versions`. The 0.1.2
  removal was premature — that lint only fires on a breaking version bump, which
  this release is; the deprecations come from the LSP meta-model and cannot be
  dropped. The generator now emits the ignore only for the model files that
  actually contain a deprecated member. Generated code only; no API change.

## 0.1.2

* `LspServer` now provides spec-compliant default `shutdown` and `exit`
  handlers when you don't register your own — `shutdown` succeeds and `exit`
  closes the connection. Register `general.onShutdown` / `general.onExit`
  before `listen()` to override.
* Rewrote the README around a task-oriented structure (Quick start, Core
  concepts, Building a server/client, Testing, Models, Errors, Cancellation)
  and fixed several non-compiling examples (`Hover`/union construction,
  `completionProvider`, custom transports).
* Outgoing requests can now be cancelled and time-bounded: every request sender
  (e.g. `client.server.textDocument.definition(...)`) accepts optional `token`
  (`CancellationToken`) and `timeout` (`Duration`) arguments. On cancel/timeout
  a `$/cancelRequest` notification is sent to the peer automatically.
* Peer error responses are now surfaced as a typed `LspException` (carrying the
  JSON-RPC `code`, `message`, and `data`) instead of the transport's
  `RpcException`.
* **Breaking (low-level):** `LspConnection.sendRequest`'s `params` argument is
  now a required positional parameter, and the method gained named `token` /
  `timeout` parameters. The generated typed senders are the recommended API and
  are unaffected.
* Removed a stale `ignore_for_file: remove_deprecations_in_breaking_versions`
  from the generated model files (it suppressed a lint that never fired).
  Generated code only; no API or behavior change.
* **Breaking:** `LspClient.start` no longer takes an untyped `clientInfo`
  `Map`. Pass a typed `clientInfo: (name: ..., version: ...)` record and the
  new `processId` argument separately (previously `processId` was smuggled
  inside the map). This removes a runtime cast that could throw on a malformed
  map.
* Custom (non-spec) protocol methods are now supported via
  `LspConnection.registerCustomRequestHandler` /
  `registerCustomNotificationHandler` and `sendCustomRequest` /
  `sendCustomNotification`. The typed enum-based handlers remain the
  recommended path for spec methods.
* Feature-disposal errors with no `onError` configured are now written to
  `stderr` instead of `stdout` — printing to `stdout` corrupts the JSON-RPC
  stream on the stdio transport.
* Documentation fixes: corrected the `onError` description (errors are not
  logged to stdout), the `LspFeature` example (removed a non-compiling
  custom-method snippet), and clarified that `LspClient.start` and `listen`
  are mutually exclusive entry points.

## 0.1.1

Update README.md

## 0.1.0

* Initial release of `pro_lsp`.
* Complete LSP 3.17 specification bindings generated from the Microsoft LSP meta-model.
* Pluggable feature modularization architecture (`LspFeature`) with automated register and dispose lifecycles.
* Symmetrical client/server API with namespace-grouped handlers (`general`, `textDocument`, `workspace`, `window`, etc.).
* Connection lifecycle state machine tracking to enforce protocol-compliance.
* Custom middleware support (`LspMiddleware`) for request/notification interception.
* Built-in service container (dependency injection) registry inside connection contexts.
* Stream framing transport implementation (`LspByteStreamChannel`) supporting stdio, TCP sockets, and custom streams.
