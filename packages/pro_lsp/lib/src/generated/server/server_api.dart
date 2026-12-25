// GENERATED — do not edit.

import 'dart:async';

import '../../connection/cancellation_token.dart';
import '../../connection/lsp_connection.dart';
import '../../connection/lsp_exception.dart';
import '../../connection/lsp_request.dart';
import '../../connection/params_parser.dart';
import '../models/structures.dart';
import '../models/unions.dart';

/// Aggregates all outgoing sender classes.
///
/// Access via `LspServer.server.client`:
/// ```dart
/// server.client.window.logMessage(LogMessageParams(...));
/// ```
extension type ServerToClientProxy(LspConnection _c) {
  /// Accesses workspace-related operations (e.g., configurations,
  /// file events) sent from the server to the client.
  ServerWorkspaceSender get workspace => ServerWorkspaceSender(_c);

  /// Accesses user interface operations (e.g., showMessage,
  /// showDocument) sent to the client's window.
  ServerWindowSender get window => ServerWindowSender(_c);

  /// Accesses client-specific capabilities and requests.
  ServerClientSender get client => ServerClientSender(_c);

  /// Sends telemetry events and logs to the client.
  ServerTelemetrySender get telemetry => ServerTelemetrySender(_c);

  /// Accesses text document operations (e.g., publishing
  /// diagnostics) sent to the client.
  ServerTextDocumentSender get textDocument => ServerTextDocumentSender(_c);

  /// Accesses general LSP lifecycle notifications or requests.
  ServerGeneralSender get general => ServerGeneralSender(_c);
}

/// Registers incoming LSP handlers for the `textDocument` namespace.
extension type ServerTextDocumentHandlers(LspConnection _c) {
  /// Registers handler for `textDocument/implementation`.
  void onImplementation(
    FutureOr<ImplementationResult> Function(
      ImplementationParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.implementation, (j, c) async {
    final params = parseParams(j, ImplementationParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `textDocument/typeDefinition`.
  void onTypeDefinition(
    FutureOr<TypeDefinitionResult> Function(
      TypeDefinitionParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.typeDefinition, (j, c) async {
    final params = parseParams(j, TypeDefinitionParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `textDocument/documentColor`.
  void onDocumentColor(
    FutureOr<List<ColorInformation>> Function(
      DocumentColorParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.documentColor, (j, c) async {
    final params = parseParams(j, DocumentColorParams.fromJson);
    final result = await handler(params, c);
    return [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/colorPresentation`.
  void onColorPresentation(
    FutureOr<List<ColorPresentation>> Function(
      ColorPresentationParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.colorPresentation, (j, c) async {
    final params = parseParams(j, ColorPresentationParams.fromJson);
    final result = await handler(params, c);
    return [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/foldingRange`.
  void onFoldingRange(
    FutureOr<List<FoldingRange>?> Function(
      FoldingRangeParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.foldingRange, (j, c) async {
    final params = parseParams(j, FoldingRangeParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/declaration`.
  void onDeclaration(
    FutureOr<DeclarationResult> Function(
      DeclarationParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.declaration, (j, c) async {
    final params = parseParams(j, DeclarationParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `textDocument/selectionRange`.
  void onSelectionRange(
    FutureOr<List<SelectionRange>?> Function(
      SelectionRangeParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.selectionRange, (j, c) async {
    final params = parseParams(j, SelectionRangeParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/prepareCallHierarchy`.
  void onPrepareCallHierarchy(
    FutureOr<List<CallHierarchyItem>?> Function(
      CallHierarchyPrepareParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.prepareCallHierarchy, (j, c) async {
    final params = parseParams(j, CallHierarchyPrepareParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/semanticTokens/full`.
  void onSemanticTokensFull(
    FutureOr<SemanticTokens?> Function(
      SemanticTokensParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.semanticTokensFull, (j, c) async {
    final params = parseParams(j, SemanticTokensParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `textDocument/semanticTokens/full/delta`.
  void onSemanticTokensFullDelta(
    FutureOr<SemanticTokensFullDeltaResult> Function(
      SemanticTokensDeltaParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.semanticTokensFullDelta, (j, c) async {
    final params = parseParams(j, SemanticTokensDeltaParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `textDocument/semanticTokens/range`.
  void onSemanticTokensRange(
    FutureOr<SemanticTokens?> Function(
      SemanticTokensRangeParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.semanticTokensRange, (j, c) async {
    final params = parseParams(j, SemanticTokensRangeParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `textDocument/linkedEditingRange`.
  void onLinkedEditingRange(
    FutureOr<LinkedEditingRanges?> Function(
      LinkedEditingRangeParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.linkedEditingRange, (j, c) async {
    final params = parseParams(j, LinkedEditingRangeParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `textDocument/moniker`.
  void onMoniker(
    FutureOr<List<Moniker>?> Function(MonikerParams params, LspRequest context)
    handler,
  ) => _c.registerRequestHandler(.moniker, (j, c) async {
    final params = parseParams(j, MonikerParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/prepareTypeHierarchy`.
  void onPrepareTypeHierarchy(
    FutureOr<List<TypeHierarchyItem>?> Function(
      TypeHierarchyPrepareParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.prepareTypeHierarchy, (j, c) async {
    final params = parseParams(j, TypeHierarchyPrepareParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/inlineValue`.
  void onInlineValue(
    FutureOr<List<InlineValue>?> Function(
      InlineValueParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.inlineValue, (j, c) async {
    final params = parseParams(j, InlineValueParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/inlayHint`.
  void onInlayHint(
    FutureOr<List<InlayHint>?> Function(
      InlayHintParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.inlayHint, (j, c) async {
    final params = parseParams(j, InlayHintParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/diagnostic`.
  void onDiagnostic(
    FutureOr<DocumentDiagnosticReport> Function(
      DocumentDiagnosticParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.textDocumentDiagnostic, (j, c) async {
    final params = parseParams(j, DocumentDiagnosticParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `textDocument/inlineCompletion`.
  void onInlineCompletion(
    FutureOr<InlineCompletionResult> Function(
      InlineCompletionParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.inlineCompletion, (j, c) async {
    final params = parseParams(j, InlineCompletionParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `textDocument/willSaveWaitUntil`.
  void onWillSaveWaitUntil(
    FutureOr<List<TextEdit>?> Function(
      WillSaveTextDocumentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.willSaveWaitUntil, (j, c) async {
    final params = parseParams(j, WillSaveTextDocumentParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/completion`.
  void onCompletion(
    FutureOr<CompletionResult> Function(
      CompletionParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.completion, (j, c) async {
    final params = parseParams(j, CompletionParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `textDocument/hover`.
  void onHover(
    FutureOr<Hover?> Function(HoverParams params, LspRequest context) handler,
  ) => _c.registerRequestHandler(.hover, (j, c) async {
    final params = parseParams(j, HoverParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `textDocument/signatureHelp`.
  void onSignatureHelp(
    FutureOr<SignatureHelp?> Function(
      SignatureHelpParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.signatureHelp, (j, c) async {
    final params = parseParams(j, SignatureHelpParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `textDocument/definition`.
  void onDefinition(
    FutureOr<DefinitionResult> Function(
      DefinitionParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.definition, (j, c) async {
    final params = parseParams(j, DefinitionParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `textDocument/references`.
  void onReferences(
    FutureOr<List<Location>?> Function(
      ReferenceParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.references, (j, c) async {
    final params = parseParams(j, ReferenceParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/documentHighlight`.
  void onDocumentHighlight(
    FutureOr<List<DocumentHighlight>?> Function(
      DocumentHighlightParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.documentHighlight, (j, c) async {
    final params = parseParams(j, DocumentHighlightParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/documentSymbol`.
  void onDocumentSymbol(
    FutureOr<DocumentSymbolResult> Function(
      DocumentSymbolParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.documentSymbol, (j, c) async {
    final params = parseParams(j, DocumentSymbolParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `textDocument/codeAction`.
  void onCodeAction(
    FutureOr<List<CodeActionResultItem>?> Function(
      CodeActionParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.codeAction, (j, c) async {
    final params = parseParams(j, CodeActionParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/codeLens`.
  void onCodeLens(
    FutureOr<List<CodeLens>?> Function(
      CodeLensParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.codeLens, (j, c) async {
    final params = parseParams(j, CodeLensParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/documentLink`.
  void onDocumentLink(
    FutureOr<List<DocumentLink>?> Function(
      DocumentLinkParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.documentLink, (j, c) async {
    final params = parseParams(j, DocumentLinkParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/formatting`.
  void onFormatting(
    FutureOr<List<TextEdit>?> Function(
      DocumentFormattingParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.formatting, (j, c) async {
    final params = parseParams(j, DocumentFormattingParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/rangeFormatting`.
  void onRangeFormatting(
    FutureOr<List<TextEdit>?> Function(
      DocumentRangeFormattingParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.rangeFormatting, (j, c) async {
    final params = parseParams(j, DocumentRangeFormattingParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/rangesFormatting`.
  void onRangesFormatting(
    FutureOr<List<TextEdit>?> Function(
      DocumentRangesFormattingParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.rangesFormatting, (j, c) async {
    final params = parseParams(j, DocumentRangesFormattingParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/onTypeFormatting`.
  void onOnTypeFormatting(
    FutureOr<List<TextEdit>?> Function(
      DocumentOnTypeFormattingParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.onTypeFormatting, (j, c) async {
    final params = parseParams(j, DocumentOnTypeFormattingParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `textDocument/rename`.
  void onRename(
    FutureOr<WorkspaceEdit?> Function(RenameParams params, LspRequest context)
    handler,
  ) => _c.registerRequestHandler(.rename, (j, c) async {
    final params = parseParams(j, RenameParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `textDocument/prepareRename`.
  void onPrepareRename(
    FutureOr<PrepareRenameResult?> Function(
      PrepareRenameParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.prepareRename, (j, c) async {
    final params = parseParams(j, PrepareRenameParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `textDocument/didOpen`.
  void Function() onDidOpen(
    FutureOr<void> Function(
      DidOpenTextDocumentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.textDocumentDidOpen, (j, c) async {
    final params = parseParams(j, DidOpenTextDocumentParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `textDocument/didChange`.
  void Function() onDidChange(
    FutureOr<void> Function(
      DidChangeTextDocumentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.textDocumentDidChange, (j, c) async {
    final params = parseParams(j, DidChangeTextDocumentParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `textDocument/didClose`.
  void Function() onDidClose(
    FutureOr<void> Function(
      DidCloseTextDocumentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.textDocumentDidClose, (j, c) async {
    final params = parseParams(j, DidCloseTextDocumentParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `textDocument/didSave`.
  void Function() onDidSave(
    FutureOr<void> Function(
      DidSaveTextDocumentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.textDocumentDidSave, (j, c) async {
    final params = parseParams(j, DidSaveTextDocumentParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `textDocument/willSave`.
  void Function() onWillSave(
    FutureOr<void> Function(
      WillSaveTextDocumentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.willSave, (j, c) async {
    final params = parseParams(j, WillSaveTextDocumentParams.fromJson);
    await handler(params, c);
  });
}

/// Registers incoming LSP handlers for the `callHierarchy` namespace.
extension type ServerCallHierarchyHandlers(LspConnection _c) {
  /// Registers handler for `callHierarchy/incomingCalls`.
  void onIncomingCalls(
    FutureOr<List<CallHierarchyIncomingCall>?> Function(
      CallHierarchyIncomingCallsParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.incomingCalls, (j, c) async {
    final params = parseParams(j, CallHierarchyIncomingCallsParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `callHierarchy/outgoingCalls`.
  void onOutgoingCalls(
    FutureOr<List<CallHierarchyOutgoingCall>?> Function(
      CallHierarchyOutgoingCallsParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.outgoingCalls, (j, c) async {
    final params = parseParams(j, CallHierarchyOutgoingCallsParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });
}

/// Registers incoming LSP handlers for the `workspace` namespace.
extension type ServerWorkspaceHandlers(LspConnection _c) {
  /// Registers handler for `workspace/willCreateFiles`.
  void onWillCreateFiles(
    FutureOr<WorkspaceEdit?> Function(
      CreateFilesParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.willCreateFiles, (j, c) async {
    final params = parseParams(j, CreateFilesParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `workspace/willRenameFiles`.
  void onWillRenameFiles(
    FutureOr<WorkspaceEdit?> Function(
      RenameFilesParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.willRenameFiles, (j, c) async {
    final params = parseParams(j, RenameFilesParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `workspace/willDeleteFiles`.
  void onWillDeleteFiles(
    FutureOr<WorkspaceEdit?> Function(
      DeleteFilesParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.willDeleteFiles, (j, c) async {
    final params = parseParams(j, DeleteFilesParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `workspace/diagnostic`.
  void onDiagnostic(
    FutureOr<WorkspaceDiagnosticReport> Function(
      WorkspaceDiagnosticParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.workspaceDiagnostic, (j, c) async {
    final params = parseParams(j, WorkspaceDiagnosticParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `workspace/textDocumentContent`.
  void onTextDocumentContent(
    FutureOr<TextDocumentContentResult> Function(
      TextDocumentContentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.textDocumentContent, (j, c) async {
    final params = parseParams(j, TextDocumentContentParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `workspace/symbol`.
  void onSymbol(
    FutureOr<SymbolResult> Function(
      WorkspaceSymbolParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.symbol, (j, c) async {
    final params = parseParams(j, WorkspaceSymbolParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `workspace/executeCommand`.
  void onExecuteCommand(
    FutureOr<LSPAny?> Function(ExecuteCommandParams params, LspRequest context)
    handler,
  ) => _c.registerRequestHandler(.executeCommand, (j, c) async {
    final params = parseParams(j, ExecuteCommandParams.fromJson);
    final result = await handler(params, c);
    return result?.toJson();
  });

  /// Registers handler for `workspace/didChangeWorkspaceFolders`.
  void Function() onDidChangeWorkspaceFolders(
    FutureOr<void> Function(
      DidChangeWorkspaceFoldersParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.didChangeWorkspaceFolders, (j, c) async {
    final params = parseParams(j, DidChangeWorkspaceFoldersParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `workspace/didCreateFiles`.
  void Function() onDidCreateFiles(
    FutureOr<void> Function(CreateFilesParams params, LspRequest context)
    handler,
  ) => _c.registerNotificationHandler(.didCreateFiles, (j, c) async {
    final params = parseParams(j, CreateFilesParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `workspace/didRenameFiles`.
  void Function() onDidRenameFiles(
    FutureOr<void> Function(RenameFilesParams params, LspRequest context)
    handler,
  ) => _c.registerNotificationHandler(.didRenameFiles, (j, c) async {
    final params = parseParams(j, RenameFilesParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `workspace/didDeleteFiles`.
  void Function() onDidDeleteFiles(
    FutureOr<void> Function(DeleteFilesParams params, LspRequest context)
    handler,
  ) => _c.registerNotificationHandler(.didDeleteFiles, (j, c) async {
    final params = parseParams(j, DeleteFilesParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `workspace/didChangeConfiguration`.
  void Function() onDidChangeConfiguration(
    FutureOr<void> Function(
      DidChangeConfigurationParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.didChangeConfiguration, (j, c) async {
    final params = parseParams(j, DidChangeConfigurationParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `workspace/didChangeWatchedFiles`.
  void Function() onDidChangeWatchedFiles(
    FutureOr<void> Function(
      DidChangeWatchedFilesParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.didChangeWatchedFiles, (j, c) async {
    final params = parseParams(j, DidChangeWatchedFilesParams.fromJson);
    await handler(params, c);
  });
}

/// Registers incoming LSP handlers for the `typeHierarchy` namespace.
extension type ServerTypeHierarchyHandlers(LspConnection _c) {
  /// Registers handler for `typeHierarchy/supertypes`.
  void onSupertypes(
    FutureOr<List<TypeHierarchyItem>?> Function(
      TypeHierarchySupertypesParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.supertypes, (j, c) async {
    final params = parseParams(j, TypeHierarchySupertypesParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });

  /// Registers handler for `typeHierarchy/subtypes`.
  void onSubtypes(
    FutureOr<List<TypeHierarchyItem>?> Function(
      TypeHierarchySubtypesParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.subtypes, (j, c) async {
    final params = parseParams(j, TypeHierarchySubtypesParams.fromJson);
    final result = await handler(params, c);
    return result == null ? null : [for (final e in result) e.toJson()];
  });
}

/// Registers incoming LSP handlers for the `inlayHint` namespace.
extension type ServerInlayHintHandlers(LspConnection _c) {
  /// Registers handler for `inlayHint/resolve`.
  void onResolve(
    FutureOr<InlayHint> Function(InlayHint params, LspRequest context) handler,
  ) => _c.registerRequestHandler(.inlayHintResolve, (j, c) async {
    final params = parseParams(j, InlayHint.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });
}

/// Registers incoming LSP handlers for the `general` namespace.
extension type ServerGeneralHandlers(LspConnection _c) {
  /// Registers handler for `initialize`.
  void onInitialize(
    FutureOr<InitializeResult> Function(
      InitializeParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.initialize, (j, c) async {
    final params = parseParams(j, InitializeParams.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });

  /// Registers handler for `shutdown`.
  void onShutdown(FutureOr<void> Function(LspRequest context) handler) =>
      _c.registerRequestHandler(.shutdown, (j, c) async {
        await handler(c);
        return null;
      });

  /// Registers handler for `initialized`.
  void Function() onInitialized(
    FutureOr<void> Function(InitializedParams params, LspRequest context)
    handler,
  ) => _c.registerNotificationHandler(.initialized, (j, c) async {
    final params = parseParams(j, InitializedParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `exit`.
  void Function() onExit(FutureOr<void> Function(LspRequest context) handler) =>
      _c.registerNotificationHandler(.exit, (j, c) async {
        await handler(c);
      });

  /// Registers handler for `$/setTrace`.
  void Function() onSetTrace(
    FutureOr<void> Function(SetTraceParams params, LspRequest context) handler,
  ) => _c.registerNotificationHandler(.setTrace, (j, c) async {
    final params = parseParams(j, SetTraceParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `$/cancelRequest`.
  void Function() onCancelRequest(
    FutureOr<void> Function(CancelParams params, LspRequest context) handler,
  ) => _c.registerNotificationHandler(.cancelRequest, (j, c) async {
    final params = parseParams(j, CancelParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `$/progress`.
  void Function() onProgress(
    FutureOr<void> Function(ProgressParams params, LspRequest context) handler,
  ) => _c.registerNotificationHandler(.progress, (j, c) async {
    final params = parseParams(j, ProgressParams.fromJson);
    await handler(params, c);
  });
}

/// Registers incoming LSP handlers for the `completionItem` namespace.
extension type ServerCompletionItemHandlers(LspConnection _c) {
  /// Registers handler for `completionItem/resolve`.
  void onResolve(
    FutureOr<CompletionItem> Function(CompletionItem params, LspRequest context)
    handler,
  ) => _c.registerRequestHandler(.completionItemResolve, (j, c) async {
    final params = parseParams(j, CompletionItem.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });
}

/// Registers incoming LSP handlers for the `codeAction` namespace.
extension type ServerCodeActionHandlers(LspConnection _c) {
  /// Registers handler for `codeAction/resolve`.
  void onResolve(
    FutureOr<CodeAction> Function(CodeAction params, LspRequest context)
    handler,
  ) => _c.registerRequestHandler(.codeActionResolve, (j, c) async {
    final params = parseParams(j, CodeAction.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });
}

/// Registers incoming LSP handlers for the `workspaceSymbol` namespace.
extension type ServerWorkspaceSymbolHandlers(LspConnection _c) {
  /// Registers handler for `workspaceSymbol/resolve`.
  void onResolve(
    FutureOr<WorkspaceSymbol> Function(
      WorkspaceSymbol params,
      LspRequest context,
    )
    handler,
  ) => _c.registerRequestHandler(.workspaceSymbolResolve, (j, c) async {
    final params = parseParams(j, WorkspaceSymbol.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });
}

/// Registers incoming LSP handlers for the `codeLens` namespace.
extension type ServerCodeLensHandlers(LspConnection _c) {
  /// Registers handler for `codeLens/resolve`.
  void onResolve(
    FutureOr<CodeLens> Function(CodeLens params, LspRequest context) handler,
  ) => _c.registerRequestHandler(.codeLensResolve, (j, c) async {
    final params = parseParams(j, CodeLens.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });
}

/// Registers incoming LSP handlers for the `documentLink` namespace.
extension type ServerDocumentLinkHandlers(LspConnection _c) {
  /// Registers handler for `documentLink/resolve`.
  void onResolve(
    FutureOr<DocumentLink> Function(DocumentLink params, LspRequest context)
    handler,
  ) => _c.registerRequestHandler(.documentLinkResolve, (j, c) async {
    final params = parseParams(j, DocumentLink.fromJson);
    final result = await handler(params, c);
    return result.toJson();
  });
}

/// Registers incoming LSP handlers for the `window` namespace.
extension type ServerWindowHandlers(LspConnection _c) {
  /// Registers handler for `window/workDoneProgress/cancel`.
  void Function() onWorkDoneProgressCancel(
    FutureOr<void> Function(
      WorkDoneProgressCancelParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.workDoneProgressCancel, (j, c) async {
    final params = parseParams(j, WorkDoneProgressCancelParams.fromJson);
    await handler(params, c);
  });
}

/// Registers incoming LSP handlers for the `notebookDocument` namespace.
extension type ServerNotebookDocumentHandlers(LspConnection _c) {
  /// Registers handler for `notebookDocument/didOpen`.
  void Function() onDidOpen(
    FutureOr<void> Function(
      DidOpenNotebookDocumentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.notebookDocumentDidOpen, (j, c) async {
    final params = parseParams(j, DidOpenNotebookDocumentParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `notebookDocument/didChange`.
  void Function() onDidChange(
    FutureOr<void> Function(
      DidChangeNotebookDocumentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.notebookDocumentDidChange, (j, c) async {
    final params = parseParams(j, DidChangeNotebookDocumentParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `notebookDocument/didSave`.
  void Function() onDidSave(
    FutureOr<void> Function(
      DidSaveNotebookDocumentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.notebookDocumentDidSave, (j, c) async {
    final params = parseParams(j, DidSaveNotebookDocumentParams.fromJson);
    await handler(params, c);
  });

  /// Registers handler for `notebookDocument/didClose`.
  void Function() onDidClose(
    FutureOr<void> Function(
      DidCloseNotebookDocumentParams params,
      LspRequest context,
    )
    handler,
  ) => _c.registerNotificationHandler(.notebookDocumentDidClose, (j, c) async {
    final params = parseParams(j, DidCloseNotebookDocumentParams.fromJson);
    await handler(params, c);
  });
}

/// Sends LSP messages to the client for the `workspace` namespace.
extension type ServerWorkspaceSender(LspConnection _c) {
  /// Sends the `workspace/workspaceFolders` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<List<WorkspaceFolder>?> workspaceFolders({
    CancellationToken? token,
    Duration? timeout,
  }) async {
    final dynamic raw = await _c.sendRequest(
      .workspaceFolders,
      null,
      token: token,
      timeout: timeout,
    );
    return raw == null
        ? null
        : [
            for (final e in raw as List)
              WorkspaceFolder.fromJson(e as Map<String, dynamic>),
          ];
  }

  /// Sends the `workspace/configuration` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<List<LSPAny>> configuration(
    ConfigurationParams params, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    final dynamic raw = await _c.sendRequest(
      .configuration,
      params.toJson(),
      token: token,
      timeout: timeout,
    );
    return [for (final e in raw as List) LSPAny.fromJson(e as Object?)];
  }

  /// Sends the `workspace/foldingRange/refresh` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<void> foldingRangeRefresh({
    CancellationToken? token,
    Duration? timeout,
  }) async {
    await _c.sendRequest(
      .foldingRangeRefresh,
      null,
      token: token,
      timeout: timeout,
    );
  }

  /// Sends the `workspace/semanticTokens/refresh` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<void> semanticTokensRefresh({
    CancellationToken? token,
    Duration? timeout,
  }) async {
    await _c.sendRequest(
      .semanticTokensRefresh,
      null,
      token: token,
      timeout: timeout,
    );
  }

  /// Sends the `workspace/inlineValue/refresh` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<void> inlineValueRefresh({
    CancellationToken? token,
    Duration? timeout,
  }) async {
    await _c.sendRequest(
      .inlineValueRefresh,
      null,
      token: token,
      timeout: timeout,
    );
  }

  /// Sends the `workspace/inlayHint/refresh` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<void> inlayHintRefresh({
    CancellationToken? token,
    Duration? timeout,
  }) async {
    await _c.sendRequest(
      .inlayHintRefresh,
      null,
      token: token,
      timeout: timeout,
    );
  }

  /// Sends the `workspace/diagnostic/refresh` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<void> diagnosticRefresh({
    CancellationToken? token,
    Duration? timeout,
  }) async {
    await _c.sendRequest(
      .diagnosticRefresh,
      null,
      token: token,
      timeout: timeout,
    );
  }

  /// Sends the `workspace/textDocumentContent/refresh` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<void> textDocumentContentRefresh(
    TextDocumentContentRefreshParams params, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    await _c.sendRequest(
      .textDocumentContentRefresh,
      params.toJson(),
      token: token,
      timeout: timeout,
    );
  }

  /// Sends the `workspace/codeLens/refresh` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<void> codeLensRefresh({
    CancellationToken? token,
    Duration? timeout,
  }) async {
    await _c.sendRequest(
      .codeLensRefresh,
      null,
      token: token,
      timeout: timeout,
    );
  }

  /// Sends the `workspace/applyEdit` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<ApplyWorkspaceEditResult> applyEdit(
    ApplyWorkspaceEditParams params, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    final dynamic raw = await _c.sendRequest(
      .applyEdit,
      params.toJson(),
      token: token,
      timeout: timeout,
    );
    return ApplyWorkspaceEditResult.fromJson(raw as Map<String, dynamic>);
  }
}

/// Sends LSP messages to the client for the `window` namespace.
extension type ServerWindowSender(LspConnection _c) {
  /// Sends the `window/workDoneProgress/create` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<void> workDoneProgressCreate(
    WorkDoneProgressCreateParams params, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    await _c.sendRequest(
      .workDoneProgressCreate,
      params.toJson(),
      token: token,
      timeout: timeout,
    );
  }

  /// Sends the `window/showDocument` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<ShowDocumentResult> showDocument(
    ShowDocumentParams params, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    final dynamic raw = await _c.sendRequest(
      .showDocument,
      params.toJson(),
      token: token,
      timeout: timeout,
    );
    return ShowDocumentResult.fromJson(raw as Map<String, dynamic>);
  }

  /// Sends the `window/showMessageRequest` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<MessageActionItem?> showMessageRequest(
    ShowMessageRequestParams params, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    final dynamic raw = await _c.sendRequest(
      .showMessageRequest,
      params.toJson(),
      token: token,
      timeout: timeout,
    );
    return raw == null
        ? null
        : MessageActionItem.fromJson(raw as Map<String, dynamic>);
  }

  /// Sends the `window/showMessage` notification to the client.
  void showMessage(ShowMessageParams params) =>
      _c.sendNotification(.showMessage, params.toJson());

  /// Sends the `window/logMessage` notification to the client.
  void logMessage(LogMessageParams params) =>
      _c.sendNotification(.logMessage, params.toJson());
}

/// Sends LSP messages to the client for the `client` namespace.
extension type ServerClientSender(LspConnection _c) {
  /// Sends the `client/registerCapability` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<void> registerCapability(
    RegistrationParams params, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    await _c.sendRequest(
      .registerCapability,
      params.toJson(),
      token: token,
      timeout: timeout,
    );
  }

  /// Sends the `client/unregisterCapability` request to the client.
  ///
  /// Pass [token] to cancel the request (sends `$/cancelRequest`) or
  /// [timeout] to abort it automatically. Peer error responses are
  /// thrown as [LspException].
  Future<void> unregisterCapability(
    UnregistrationParams params, {
    CancellationToken? token,
    Duration? timeout,
  }) async {
    await _c.sendRequest(
      .unregisterCapability,
      params.toJson(),
      token: token,
      timeout: timeout,
    );
  }
}

/// Sends LSP messages to the client for the `telemetry` namespace.
extension type ServerTelemetrySender(LspConnection _c) {
  /// Sends the `telemetry/event` notification to the client.
  void event(LSPAny params) => _c.sendNotification(.event, params.toJson());
}

/// Sends LSP messages to the client for the `textDocument` namespace.
extension type ServerTextDocumentSender(LspConnection _c) {
  /// Sends the `textDocument/publishDiagnostics` notification to the client.
  void publishDiagnostics(PublishDiagnosticsParams params) =>
      _c.sendNotification(.publishDiagnostics, params.toJson());
}

/// Sends LSP messages to the client for the `general` namespace.
extension type ServerGeneralSender(LspConnection _c) {
  /// Sends the `$/logTrace` notification to the client.
  void logTrace(LogTraceParams params) =>
      _c.sendNotification(.logTrace, params.toJson());

  /// Sends the `$/cancelRequest` notification to the client.
  void cancelRequest(CancelParams params) =>
      _c.sendNotification(.cancelRequest, params.toJson());

  /// Sends the `$/progress` notification to the client.
  void progress(ProgressParams params) =>
      _c.sendNotification(.progress, params.toJson());
}
