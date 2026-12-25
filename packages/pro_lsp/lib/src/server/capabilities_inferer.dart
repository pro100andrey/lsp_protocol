import '../generated/models/enumerations.dart';
import '../generated/models/methods.dart';
import '../generated/models/structures.dart';
import 'lsp_server.dart';

/// Pure utility class to infer [ServerCapabilities] from a set of registered
/// LSP methods.
final class CapabilitiesInferer {
  const CapabilitiesInferer();

  /// Infers [ServerCapabilities] based on [registeredMethods].
  ServerCapabilities infer(
    Iterable<LSPMethod> registeredMethods, {
    List<String> completionTriggerCharacters = const ['.', ':', ' '],
    bool interFileDependencies = true,
    bool workspaceDiagnostics = false,
    TextDocumentSyncKind syncKind = .full,
    bool completionResolveProvider = false,
    SemanticTokensLegend? semanticTokensLegend,
  }) {
    final methods = registeredMethods is Set<LSPMethod>
        ? registeredMethods
        : registeredMethods.toSet();

    bool allow(RequestMethod m) => methods.contains(m);
    bool allowNotif(NotificationMethod m) => methods.contains(m);

    final hasWorkspaceMethods = methods.any(
      (m) => m.value.startsWith('workspace/'),
    );

    final hasFileOps =
        allowNotif(.didCreateFiles) ||
        allowNotif(.didRenameFiles) ||
        allowNotif(.didDeleteFiles);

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

    return ServerCapabilities(
      positionEncoding: .utf16,
      textDocumentSync: .textDocumentSyncOptions(
        .new(openClose: true, change: syncKind),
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
              resolveProvider: completionResolveProvider,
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
          ? .codeActionOptions(const .new(codeActionKinds: []))
          : null,
      codeLensProvider: allow(.codeLens) ? const .new() : null,
      documentLinkProvider: allow(.documentLink) ? const .new() : null,
      colorProvider: allow(.documentColor) ? const .bool(true) : null,
      workspaceSymbolProvider: allow(.symbol) ? const .bool(true) : null,
      documentFormattingProvider: allow(.formatting) ? const .bool(true) : null,
      documentRangeFormattingProvider: allow(.rangeFormatting)
          ? const .bool(true)
          : null,
      renameProvider: allow(.rename) ? const .bool(true) : null,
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
      inlayHintProvider: allow(.inlayHint) ? const .bool(true) : null,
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
      diagnosticProvider: allow(.textDocumentDiagnostic)
          ? .diagnosticOptions(
              .new(
                interFileDependencies: interFileDependencies,
                workspaceDiagnostics: workspaceDiagnostics,
              ),
            )
          : null,
      workspace: hasWorkspaceMethods
          ? (
              workspaceFolders: const .new(supported: true),
              fileOperations: hasFileOps
                  ? .new(
                      didCreate: _fileOpRegistration('**/*'),
                      didRename: _fileOpRegistration('**/*'),
                      didDelete: _fileOpRegistration('**/*'),
                    )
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
    bool workspaceDiagnostics = false,
    TextDocumentSyncKind syncKind = .full,
    bool completionResolveProvider = false,
    SemanticTokensLegend? semanticTokensLegend,
  }) => const CapabilitiesInferer().infer(
    connection.registeredMethods,
    completionTriggerCharacters: completionTriggerCharacters,
    interFileDependencies: interFileDependencies,
    workspaceDiagnostics: workspaceDiagnostics,
    syncKind: syncKind,
    completionResolveProvider: completionResolveProvider,
    semanticTokensLegend: semanticTokensLegend,
  );
}
