import '../generated/models/enumerations.dart';
import '../generated/models/methods.dart';
import '../generated/models/structures.dart';
import '../generated/models/unions.dart';
import 'lsp_server.dart';

/// Pure utility class to infer [ServerCapabilities] from a set of registered
/// LSP methods.
final class CapabilitiesInferer {
  const CapabilitiesInferer();

  /// Infers [ServerCapabilities] based on [registeredMethods].
  ///
  /// When [workspaceDiagnostics] or [completionResolveProvider] are omitted
  /// (`null`), they are auto-detected from whether `workspace/diagnostic` or
  /// `completionItem/resolve` handlers are registered.
  ServerCapabilities infer(
    Iterable<LSPMethod> registeredMethods, {
    List<String> completionTriggerCharacters = const ['.', ':', ' '],
    bool interFileDependencies = true,
    bool? workspaceDiagnostics,
    TextDocumentSyncKind syncKind = .full,
    bool? completionResolveProvider,
    SemanticTokensLegend? semanticTokensLegend,
    List<CodeActionKind>? codeActionKinds = const [],
    List<String>? executeCommands,
    DocumentOnTypeFormattingOptions? onTypeFormattingOptions,
    WorkspaceOptionsTextDocumentContent? textDocumentContentOptions,
    String fileOperationGlob = '**/*',
  }) {
    final methods = registeredMethods is Set<LSPMethod>
        ? registeredMethods
        : registeredMethods.toSet();

    bool allow(RequestMethod m) => methods.contains(m);
    bool allowNotif(NotificationMethod m) => methods.contains(m);

    final hasWorkspaceMethods = methods.any(
      (m) => m.value.startsWith('workspace/'),
    );

    final didCreate = allowNotif(.didCreateFiles);
    final willCreate = allow(.willCreateFiles);
    final didRename = allowNotif(.didRenameFiles);
    final willRename = allow(.willRenameFiles);
    final didDelete = allowNotif(.didDeleteFiles);
    final willDelete = allow(.willDeleteFiles);
    final hasFileOps =
        didCreate ||
        willCreate ||
        didRename ||
        willRename ||
        didDelete ||
        willDelete;

    final hasSemanticTokens =
        semanticTokensLegend != null &&
        (allow(.semanticTokensFull) ||
            allow(.semanticTokensRange) ||
            allow(.semanticTokensFullDelta));

    final hasNotebookSync =
        allowNotif(.notebookDocumentDidOpen) ||
        allowNotif(.notebookDocumentDidChange) ||
        allowNotif(.notebookDocumentDidSave) ||
        allowNotif(.notebookDocumentDidClose);

    final hasDiagnostics =
        allow(.textDocumentDiagnostic) || allow(.workspaceDiagnostic);

    return ServerCapabilities(
      positionEncoding: .utf16,
      textDocumentSync: .textDocumentSyncOptions(
        .new(
          openClose: true,
          change: syncKind,
          willSave: allowNotif(.willSave) ? true : null,
          willSaveWaitUntil: allow(.willSaveWaitUntil) ? true : null,
          save: allowNotif(.textDocumentDidSave) ? const .bool(true) : null,
        ),
      ),
      notebookDocumentSync: hasNotebookSync
          ? .notebookDocumentSyncOptions(
              const .new(notebookSelector: []),
            )
          : null,
      hoverProvider: allow(.hover) ? const .bool(true) : null,
      completionProvider: allow(.completion)
          ? .new(
              triggerCharacters: completionTriggerCharacters,
              resolveProvider:
                  completionResolveProvider ?? allow(.completionItemResolve),
            )
          : null,
      signatureHelpProvider: allow(.signatureHelp) ? const .new() : null,
      declarationProvider: allow(.declaration) ? const .bool(true) : null,
      definitionProvider: allow(.definition) ? const .bool(true) : null,
      typeDefinitionProvider: allow(.typeDefinition) ? const .bool(true) : null,
      implementationProvider: allow(.implementation) ? const .bool(true) : null,
      referencesProvider: allow(.references) ? const .bool(true) : null,
      documentHighlightProvider: allow(.documentHighlight)
          ? const .bool(true)
          : null,
      documentSymbolProvider: allow(.documentSymbol) ? const .bool(true) : null,
      codeActionProvider: allow(.codeAction)
          ? .codeActionOptions(
              .new(
                codeActionKinds: codeActionKinds,
                resolveProvider: allow(.codeActionResolve) ? true : null,
              ),
            )
          : null,
      codeLensProvider: allow(.codeLens)
          ? .new(resolveProvider: allow(.codeLensResolve) ? true : null)
          : null,
      documentLinkProvider: allow(.documentLink)
          ? .new(resolveProvider: allow(.documentLinkResolve) ? true : null)
          : null,
      colorProvider: allow(.documentColor) ? const .bool(true) : null,
      workspaceSymbolProvider: allow(.symbol)
          ? (allow(.workspaceSymbolResolve)
                ? .workspaceSymbolOptions(const .new(resolveProvider: true))
                : const .bool(true))
          : null,
      documentFormattingProvider: allow(.formatting) ? const .bool(true) : null,
      documentRangeFormattingProvider: allow(.rangeFormatting)
          ? const .bool(true)
          : null,
      documentOnTypeFormattingProvider: allow(.onTypeFormatting)
          ? onTypeFormattingOptions
          : null,
      executeCommandProvider: allow(.executeCommand)
          ? .new(commands: executeCommands ?? const [])
          : null,
      renameProvider: allow(.rename)
          ? (allow(.prepareRename)
                ? .renameOptions(const .new(prepareProvider: true))
                : const .bool(true))
          : null,
      foldingRangeProvider: allow(.foldingRange) ? const .bool(true) : null,
      selectionRangeProvider: allow(.selectionRange) ? const .bool(true) : null,
      callHierarchyProvider: allow(.prepareCallHierarchy)
          ? const .bool(true)
          : null,
      linkedEditingRangeProvider: allow(.linkedEditingRange)
          ? const .bool(true)
          : null,
      monikerProvider: allow(.moniker) ? const .bool(true) : null,
      typeHierarchyProvider: allow(.prepareTypeHierarchy)
          ? const .bool(true)
          : null,
      inlineValueProvider: allow(.inlineValue) ? const .bool(true) : null,
      inlayHintProvider: allow(.inlayHint)
          ? (allow(.inlayHintResolve)
                ? .inlayHintOptions(const .new(resolveProvider: true))
                : const .bool(true))
          : null,
      inlineCompletionProvider: allow(.inlineCompletion)
          ? const .bool(true)
          : null,
      semanticTokensProvider: hasSemanticTokens
          ? .semanticTokensOptions(
              SemanticTokensOptions(
                legend: semanticTokensLegend,
                full:
                    (allow(.semanticTokensFull) ||
                        allow(.semanticTokensFullDelta))
                    ? const .bool(true)
                    : null,
                range: allow(.semanticTokensRange) ? const .bool(true) : null,
              ),
            )
          : null,
      diagnosticProvider: hasDiagnostics
          ? .diagnosticOptions(
              .new(
                interFileDependencies: interFileDependencies,
                workspaceDiagnostics:
                    workspaceDiagnostics ?? allow(.workspaceDiagnostic),
              ),
            )
          : null,
      workspace: hasWorkspaceMethods
          ? WorkspaceOptions(
              workspaceFolders: const .new(supported: true),
              fileOperations: hasFileOps
                  ? .new(
                      didCreate: didCreate
                          ? _fileOpRegistration(fileOperationGlob)
                          : null,
                      willCreate: willCreate
                          ? _fileOpRegistration(fileOperationGlob)
                          : null,
                      didRename: didRename
                          ? _fileOpRegistration(fileOperationGlob)
                          : null,
                      willRename: willRename
                          ? _fileOpRegistration(fileOperationGlob)
                          : null,
                      didDelete: didDelete
                          ? _fileOpRegistration(fileOperationGlob)
                          : null,
                      willDelete: willDelete
                          ? _fileOpRegistration(fileOperationGlob)
                          : null,
                    )
                  : null,
              textDocumentContent: allow(.textDocumentContent)
                  ? textDocumentContentOptions
                  : null,
            )
          : null,
    );
  }

  FileOperationRegistrationOptions _fileOpRegistration(String glob) => .new(
    filters: [
      .new(
        pattern: .new(glob: glob, matches: .file),
      ),
    ],
  );
}

/// Extension adding capability inference directly on [LspServer].
extension LspServerCapabilities on LspServer {
  /// Infers [ServerCapabilities] based on the handlers currently registered
  /// on this server.
  ServerCapabilities inferCapabilities({
    List<String> completionTriggerCharacters = const ['.', ':', ' '],
    bool interFileDependencies = true,
    bool? workspaceDiagnostics,
    TextDocumentSyncKind syncKind = .full,
    bool? completionResolveProvider,
    SemanticTokensLegend? semanticTokensLegend,
    List<CodeActionKind>? codeActionKinds = const [],
    List<String>? executeCommands,
    DocumentOnTypeFormattingOptions? onTypeFormattingOptions,
    WorkspaceOptionsTextDocumentContent? textDocumentContentOptions,
    String fileOperationGlob = '**/*',
  }) => const CapabilitiesInferer().infer(
    connection.registeredMethods,
    completionTriggerCharacters: completionTriggerCharacters,
    interFileDependencies: interFileDependencies,
    workspaceDiagnostics: workspaceDiagnostics,
    syncKind: syncKind,
    completionResolveProvider: completionResolveProvider,
    semanticTokensLegend: semanticTokensLegend,
    codeActionKinds: codeActionKinds,
    executeCommands: executeCommands,
    onTypeFormattingOptions: onTypeFormattingOptions,
    textDocumentContentOptions: textDocumentContentOptions,
    fileOperationGlob: fileOperationGlob,
  );
}
