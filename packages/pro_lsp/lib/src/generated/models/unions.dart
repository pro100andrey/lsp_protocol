// GENERATED — do not edit.
// ignore_for_file: lines_longer_than_80_chars
// ignore_for_file: deprecated_consistency
// ignore_for_file: deprecated_member_use_from_same_package
// ignore_for_file: prefer_if_elements_to_conditional_expressions

import 'enumerations.dart';
import 'structures.dart';
import 'type_aliases.dart';

/// The definition of a symbol represented as one or many `locations`. For most
/// programming languages there is only one location at which a symbol is
/// defined.
///
/// Servers should prefer returning `DefinitionLink` over `Definition` if
/// supported by the client.
extension type const Definition._(Object value) {
  const factory Definition.fromJson(Object json) = Definition._;

  factory Definition.location(Location value) => Definition._(value.toJson());

  factory Definition.locationList(List<Location> value) =>
      Definition._([for (final e in value) e.toJson()]);

  Object toJson() => value;

  bool get isLocation =>
      value is Location ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('uri') &&
          (value as Map<String, dynamic>).containsKey('range');

  Location? get asLocation => value is Location
      ? value as Location
      : isLocation
      ? Location.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isLocationList => value is List;

  List<Location>? get asLocationList => value is List<Location>
      ? value as List<Location>
      : isLocationList
      ? [
          for (final e in value as List)
            e is Location ? e : Location.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  /// Exhaustively matches this `Definition` union against all variants.
  R when<R>({
    required R Function(Location value) location,
    required R Function(List<Location> value) locationList,
  }) {
    if (asLocation case final v?) {
      return location(v);
    }
    if (asLocationList case final v?) {
      return locationList(v);
    }
    throw FormatException('Invalid Definition union value: $value');
  }

  /// Matches this `Definition` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Location value)? location,
    R Function(List<Location> value)? locationList,
  }) {
    if (asLocation case final v?) {
      return location != null ? location(v) : orElse();
    }
    if (asLocationList case final v?) {
      return locationList != null ? locationList(v) : orElse();
    }
    return orElse();
  }
}

/// The LSP any type. Please note that strictly speaking a property with the
/// value `undefined` can't be converted into JSON preserving the property name.
/// However for convenience it is allowed and assumed that all these properties
/// are optional as well.
///
/// @since 3.17.0
extension type const LSPAny._(Object? value) {
  const factory LSPAny.fromJson(Object? json) = LSPAny._;

  const factory LSPAny.lspObject(LSPObject value) = LSPAny._;

  const factory LSPAny.lspArray(LSPArray value) = LSPAny._;

  const factory LSPAny.string(String value) = LSPAny._;

  const factory LSPAny.int(int value) = LSPAny._;

  const factory LSPAny.double(double value) = LSPAny._;

  const factory LSPAny.bool(bool value) = LSPAny._;

  factory LSPAny.nullValue() => const LSPAny._(null);

  Object? toJson() => value;

  bool get isLSPObject => value is Map<String, dynamic>;

  LSPObject? get asLSPObject => isLSPObject ? value! as LSPObject : null;

  bool get isLSPArray => value is List;

  LSPArray? get asLSPArray => isLSPArray ? value! as LSPArray : null;

  bool get isString => value is String;

  String? get asString => isString ? value! as String : null;

  bool get isInt => value is int;

  int? get asInt => isInt ? value! as int : null;

  bool get isDouble => value is double;

  double? get asDouble => isDouble ? value! as double : null;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value! as bool : null;

  bool get isNull => value == null;

  Object? get asNull => null;

  /// Exhaustively matches this `LSPAny` union against all variants.
  R when<R>({
    required R Function(LSPObject value) lspObject,
    required R Function(LSPArray value) lspArray,
    required R Function(String value) string,
    required R Function(int value) int,
    required R Function(double value) double,
    required R Function(bool value) bool,
    required R Function() nullValue,
  }) {
    if (isNull) {
      return nullValue();
    }
    if (asString case final v?) {
      return string(v);
    }
    if (asInt case final v?) {
      return int(v);
    }
    if (asDouble case final v?) {
      return double(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    if (asLSPObject case final v?) {
      return lspObject(v);
    }
    if (asLSPArray case final v?) {
      return lspArray(v);
    }
    throw FormatException('Invalid LSPAny union value: $value');
  }

  /// Matches this `LSPAny` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(LSPObject value)? lspObject,
    R Function(LSPArray value)? lspArray,
    R Function(String value)? string,
    R Function(int value)? int,
    R Function(double value)? double,
    R Function(bool value)? bool,
    R Function()? nullValue,
  }) {
    if (isNull) {
      return nullValue != null ? nullValue() : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    if (asInt case final v?) {
      return int != null ? int(v) : orElse();
    }
    if (asDouble case final v?) {
      return double != null ? double(v) : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    if (asLSPObject case final v?) {
      return lspObject != null ? lspObject(v) : orElse();
    }
    if (asLSPArray case final v?) {
      return lspArray != null ? lspArray(v) : orElse();
    }
    return orElse();
  }
}

/// The declaration of a symbol representation as one or many `locations`.
extension type const Declaration._(Object value) {
  const factory Declaration.fromJson(Object json) = Declaration._;

  factory Declaration.location(Location value) => Declaration._(value.toJson());

  factory Declaration.locationList(List<Location> value) =>
      Declaration._([for (final e in value) e.toJson()]);

  Object toJson() => value;

  bool get isLocation =>
      value is Location ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('uri') &&
          (value as Map<String, dynamic>).containsKey('range');

  Location? get asLocation => value is Location
      ? value as Location
      : isLocation
      ? Location.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isLocationList => value is List;

  List<Location>? get asLocationList => value is List<Location>
      ? value as List<Location>
      : isLocationList
      ? [
          for (final e in value as List)
            e is Location ? e : Location.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  /// Exhaustively matches this `Declaration` union against all variants.
  R when<R>({
    required R Function(Location value) location,
    required R Function(List<Location> value) locationList,
  }) {
    if (asLocation case final v?) {
      return location(v);
    }
    if (asLocationList case final v?) {
      return locationList(v);
    }
    throw FormatException('Invalid Declaration union value: $value');
  }

  /// Matches this `Declaration` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Location value)? location,
    R Function(List<Location> value)? locationList,
  }) {
    if (asLocation case final v?) {
      return location != null ? location(v) : orElse();
    }
    if (asLocationList case final v?) {
      return locationList != null ? locationList(v) : orElse();
    }
    return orElse();
  }
}

/// Inline value information can be provided by different means: - directly as a
/// text value (class InlineValueText). - as a name to use for a variable lookup
/// (class InlineValueVariableLookup) - as an evaluatable expression (class
/// InlineValueEvaluatableExpression) The InlineValue types combines all inline
/// value types into one type.
///
/// @since 3.17.0
extension type const InlineValue._(Object value) {
  const factory InlineValue.fromJson(Object json) = InlineValue._;

  factory InlineValue.text(InlineValueText value) =>
      InlineValue._(value.toJson());

  factory InlineValue.variableLookup(InlineValueVariableLookup value) =>
      InlineValue._(value.toJson());

  factory InlineValue.evaluatableExpression(
    InlineValueEvaluatableExpression value,
  ) => InlineValue._(value.toJson());

  Object toJson() => value;

  bool get isText =>
      value is InlineValueText ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('text');

  InlineValueText? get asText => value is InlineValueText
      ? value as InlineValueText
      : isText
      ? InlineValueText.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isVariableLookup =>
      value is InlineValueVariableLookup ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('caseSensitiveLookup');

  InlineValueVariableLookup? get asVariableLookup =>
      value is InlineValueVariableLookup
      ? value as InlineValueVariableLookup
      : isVariableLookup
      ? InlineValueVariableLookup.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isEvaluatableExpression =>
      value is InlineValueEvaluatableExpression ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('range') &&
          !(value as Map<String, dynamic>).containsKey('text') &&
          !(value as Map<String, dynamic>).containsKey('caseSensitiveLookup');

  InlineValueEvaluatableExpression? get asEvaluatableExpression =>
      value is InlineValueEvaluatableExpression
      ? value as InlineValueEvaluatableExpression
      : isEvaluatableExpression
      ? InlineValueEvaluatableExpression.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `InlineValue` union against all variants.
  R when<R>({
    required R Function(InlineValueText value) text,
    required R Function(InlineValueVariableLookup value) variableLookup,
    required R Function(InlineValueEvaluatableExpression value)
    evaluatableExpression,
  }) {
    if (asText case final v?) {
      return text(v);
    }
    if (asVariableLookup case final v?) {
      return variableLookup(v);
    }
    if (asEvaluatableExpression case final v?) {
      return evaluatableExpression(v);
    }
    throw FormatException('Invalid InlineValue union value: $value');
  }

  /// Matches this `InlineValue` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(InlineValueText value)? text,
    R Function(InlineValueVariableLookup value)? variableLookup,
    R Function(InlineValueEvaluatableExpression value)? evaluatableExpression,
  }) {
    if (asText case final v?) {
      return text != null ? text(v) : orElse();
    }
    if (asVariableLookup case final v?) {
      return variableLookup != null ? variableLookup(v) : orElse();
    }
    if (asEvaluatableExpression case final v?) {
      return evaluatableExpression != null
          ? evaluatableExpression(v)
          : orElse();
    }
    return orElse();
  }
}

/// The result of a document diagnostic pull request. A report can either be a
/// full report containing all diagnostics for the requested document or an
/// unchanged report indicating that nothing has changed in terms of diagnostics
/// in comparison to the last pull request.
///
/// @since 3.17.0
extension type const DocumentDiagnosticReport._(Object value) {
  const factory DocumentDiagnosticReport.fromJson(Object json) =
      DocumentDiagnosticReport._;

  factory DocumentDiagnosticReport.relatedFullDocumentDiagnosticReport(
    RelatedFullDocumentDiagnosticReport value,
  ) => DocumentDiagnosticReport._(value.toJson());

  factory DocumentDiagnosticReport.relatedUnchangedDocumentDiagnosticReport(
    RelatedUnchangedDocumentDiagnosticReport value,
  ) => DocumentDiagnosticReport._(value.toJson());

  Object toJson() => value;

  bool get isRelatedFullDocumentDiagnosticReport =>
      value is RelatedFullDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'full';

  RelatedFullDocumentDiagnosticReport?
  get asRelatedFullDocumentDiagnosticReport =>
      value is RelatedFullDocumentDiagnosticReport
      ? value as RelatedFullDocumentDiagnosticReport
      : isRelatedFullDocumentDiagnosticReport
      ? RelatedFullDocumentDiagnosticReport.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  bool get isRelatedUnchangedDocumentDiagnosticReport =>
      value is RelatedUnchangedDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'unchanged';

  RelatedUnchangedDocumentDiagnosticReport?
  get asRelatedUnchangedDocumentDiagnosticReport =>
      value is RelatedUnchangedDocumentDiagnosticReport
      ? value as RelatedUnchangedDocumentDiagnosticReport
      : isRelatedUnchangedDocumentDiagnosticReport
      ? RelatedUnchangedDocumentDiagnosticReport.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `DocumentDiagnosticReport` union against all variants.
  R when<R>({
    required R Function(RelatedFullDocumentDiagnosticReport value)
    relatedFullDocumentDiagnosticReport,
    required R Function(RelatedUnchangedDocumentDiagnosticReport value)
    relatedUnchangedDocumentDiagnosticReport,
  }) {
    if (asRelatedFullDocumentDiagnosticReport case final v?) {
      return relatedFullDocumentDiagnosticReport(v);
    }
    if (asRelatedUnchangedDocumentDiagnosticReport case final v?) {
      return relatedUnchangedDocumentDiagnosticReport(v);
    }
    throw FormatException(
      'Invalid DocumentDiagnosticReport union value: $value',
    );
  }

  /// Matches this `DocumentDiagnosticReport` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(RelatedFullDocumentDiagnosticReport value)?
    relatedFullDocumentDiagnosticReport,
    R Function(RelatedUnchangedDocumentDiagnosticReport value)?
    relatedUnchangedDocumentDiagnosticReport,
  }) {
    if (asRelatedFullDocumentDiagnosticReport case final v?) {
      return relatedFullDocumentDiagnosticReport != null
          ? relatedFullDocumentDiagnosticReport(v)
          : orElse();
    }
    if (asRelatedUnchangedDocumentDiagnosticReport case final v?) {
      return relatedUnchangedDocumentDiagnosticReport != null
          ? relatedUnchangedDocumentDiagnosticReport(v)
          : orElse();
    }
    return orElse();
  }
}

/// The document diagnostic report used when reporting partial result.
///
/// When using partial results, the first literal sent needs to be a
/// DocumentDiagnosticReport providing the diagnostics on the document followed
/// by n DocumentDiagnosticReportPartialResult literals providing the
/// diagnostics for related documents.
///
/// ``` DocumentDiagnosticReport DocumentDiagnosticReportPartialResult
/// DocumentDiagnosticReportPartialResult ... ```
///
/// @since 3.18.1
extension type const DocumentDiagnosticReportProgress._(Object value) {
  const factory DocumentDiagnosticReportProgress.fromJson(Object json) =
      DocumentDiagnosticReportProgress._;

  factory DocumentDiagnosticReportProgress.documentDiagnosticReport(
    DocumentDiagnosticReport value,
  ) => DocumentDiagnosticReportProgress._(value.toJson());

  factory DocumentDiagnosticReportProgress.documentDiagnosticReportPartialResult(
    DocumentDiagnosticReportPartialResult value,
  ) => DocumentDiagnosticReportProgress._(value.toJson());

  Object toJson() => value;

  bool get isDocumentDiagnosticReport =>
      value is RelatedFullDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'full' &&
          (value as Map<String, dynamic>).containsKey('items') ||
      value is RelatedUnchangedDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'unchanged' &&
          (value as Map<String, dynamic>).containsKey('resultId');

  DocumentDiagnosticReport? get asDocumentDiagnosticReport =>
      isDocumentDiagnosticReport
      ? DocumentDiagnosticReport.fromJson(value)
      : null;

  bool get isDocumentDiagnosticReportPartialResult =>
      value is DocumentDiagnosticReportPartialResult ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('relatedDocuments');

  DocumentDiagnosticReportPartialResult?
  get asDocumentDiagnosticReportPartialResult =>
      value is DocumentDiagnosticReportPartialResult
      ? value as DocumentDiagnosticReportPartialResult
      : isDocumentDiagnosticReportPartialResult
      ? DocumentDiagnosticReportPartialResult.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `DocumentDiagnosticReportProgress` union against all variants.
  R when<R>({
    required R Function(DocumentDiagnosticReport value)
    documentDiagnosticReport,
    required R Function(DocumentDiagnosticReportPartialResult value)
    documentDiagnosticReportPartialResult,
  }) {
    if (asDocumentDiagnosticReportPartialResult case final v?) {
      return documentDiagnosticReportPartialResult(v);
    }
    if (asDocumentDiagnosticReport case final v?) {
      return documentDiagnosticReport(v);
    }
    throw FormatException(
      'Invalid DocumentDiagnosticReportProgress union value: $value',
    );
  }

  /// Matches this `DocumentDiagnosticReportProgress` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(DocumentDiagnosticReport value)? documentDiagnosticReport,
    R Function(DocumentDiagnosticReportPartialResult value)?
    documentDiagnosticReportPartialResult,
  }) {
    if (asDocumentDiagnosticReportPartialResult case final v?) {
      return documentDiagnosticReportPartialResult != null
          ? documentDiagnosticReportPartialResult(v)
          : orElse();
    }
    if (asDocumentDiagnosticReport case final v?) {
      return documentDiagnosticReport != null
          ? documentDiagnosticReport(v)
          : orElse();
    }
    return orElse();
  }
}
extension type const PrepareRenameResult._(Object value) {
  const factory PrepareRenameResult.fromJson(Object json) =
      PrepareRenameResult._;

  factory PrepareRenameResult.range(Range value) =>
      PrepareRenameResult._(value.toJson());

  factory PrepareRenameResult.prepareRenamePlaceholder(
    PrepareRenamePlaceholder value,
  ) => PrepareRenameResult._(value.toJson());

  factory PrepareRenameResult.prepareRenameDefaultBehavior(
    PrepareRenameDefaultBehavior value,
  ) => PrepareRenameResult._(value.toJson());

  Object toJson() => value;

  bool get isRange =>
      value is Range ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('start');

  Range? get asRange => value is Range
      ? value as Range
      : isRange
      ? Range.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isPrepareRenamePlaceholder =>
      value is PrepareRenamePlaceholder ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('range');

  PrepareRenamePlaceholder? get asPrepareRenamePlaceholder =>
      value is PrepareRenamePlaceholder
      ? value as PrepareRenamePlaceholder
      : isPrepareRenamePlaceholder
      ? PrepareRenamePlaceholder.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isPrepareRenameDefaultBehavior =>
      value is PrepareRenameDefaultBehavior ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('defaultBehavior');

  PrepareRenameDefaultBehavior? get asPrepareRenameDefaultBehavior =>
      value is PrepareRenameDefaultBehavior
      ? value as PrepareRenameDefaultBehavior
      : isPrepareRenameDefaultBehavior
      ? PrepareRenameDefaultBehavior.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `PrepareRenameResult` union against all variants.
  R when<R>({
    required R Function(Range value) range,
    required R Function(PrepareRenamePlaceholder value)
    prepareRenamePlaceholder,
    required R Function(PrepareRenameDefaultBehavior value)
    prepareRenameDefaultBehavior,
  }) {
    if (asRange case final v?) {
      return range(v);
    }
    if (asPrepareRenamePlaceholder case final v?) {
      return prepareRenamePlaceholder(v);
    }
    if (asPrepareRenameDefaultBehavior case final v?) {
      return prepareRenameDefaultBehavior(v);
    }
    throw FormatException('Invalid PrepareRenameResult union value: $value');
  }

  /// Matches this `PrepareRenameResult` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Range value)? range,
    R Function(PrepareRenamePlaceholder value)? prepareRenamePlaceholder,
    R Function(PrepareRenameDefaultBehavior value)?
    prepareRenameDefaultBehavior,
  }) {
    if (asRange case final v?) {
      return range != null ? range(v) : orElse();
    }
    if (asPrepareRenamePlaceholder case final v?) {
      return prepareRenamePlaceholder != null
          ? prepareRenamePlaceholder(v)
          : orElse();
    }
    if (asPrepareRenameDefaultBehavior case final v?) {
      return prepareRenameDefaultBehavior != null
          ? prepareRenameDefaultBehavior(v)
          : orElse();
    }
    return orElse();
  }
}

/// A workspace diagnostic document report.
///
/// @since 3.17.0
extension type const WorkspaceDocumentDiagnosticReport._(Object value) {
  const factory WorkspaceDocumentDiagnosticReport.fromJson(Object json) =
      WorkspaceDocumentDiagnosticReport._;

  factory WorkspaceDocumentDiagnosticReport.workspaceFullDocumentDiagnosticReport(
    WorkspaceFullDocumentDiagnosticReport value,
  ) => WorkspaceDocumentDiagnosticReport._(value.toJson());

  factory WorkspaceDocumentDiagnosticReport.workspaceUnchangedDocumentDiagnosticReport(
    WorkspaceUnchangedDocumentDiagnosticReport value,
  ) => WorkspaceDocumentDiagnosticReport._(value.toJson());

  Object toJson() => value;

  bool get isWorkspaceFullDocumentDiagnosticReport =>
      value is WorkspaceFullDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'full';

  WorkspaceFullDocumentDiagnosticReport?
  get asWorkspaceFullDocumentDiagnosticReport =>
      value is WorkspaceFullDocumentDiagnosticReport
      ? value as WorkspaceFullDocumentDiagnosticReport
      : isWorkspaceFullDocumentDiagnosticReport
      ? WorkspaceFullDocumentDiagnosticReport.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  bool get isWorkspaceUnchangedDocumentDiagnosticReport =>
      value is WorkspaceUnchangedDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'unchanged';

  WorkspaceUnchangedDocumentDiagnosticReport?
  get asWorkspaceUnchangedDocumentDiagnosticReport =>
      value is WorkspaceUnchangedDocumentDiagnosticReport
      ? value as WorkspaceUnchangedDocumentDiagnosticReport
      : isWorkspaceUnchangedDocumentDiagnosticReport
      ? WorkspaceUnchangedDocumentDiagnosticReport.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `WorkspaceDocumentDiagnosticReport` union against all variants.
  R when<R>({
    required R Function(WorkspaceFullDocumentDiagnosticReport value)
    workspaceFullDocumentDiagnosticReport,
    required R Function(WorkspaceUnchangedDocumentDiagnosticReport value)
    workspaceUnchangedDocumentDiagnosticReport,
  }) {
    if (asWorkspaceFullDocumentDiagnosticReport case final v?) {
      return workspaceFullDocumentDiagnosticReport(v);
    }
    if (asWorkspaceUnchangedDocumentDiagnosticReport case final v?) {
      return workspaceUnchangedDocumentDiagnosticReport(v);
    }
    throw FormatException(
      'Invalid WorkspaceDocumentDiagnosticReport union value: $value',
    );
  }

  /// Matches this `WorkspaceDocumentDiagnosticReport` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(WorkspaceFullDocumentDiagnosticReport value)?
    workspaceFullDocumentDiagnosticReport,
    R Function(WorkspaceUnchangedDocumentDiagnosticReport value)?
    workspaceUnchangedDocumentDiagnosticReport,
  }) {
    if (asWorkspaceFullDocumentDiagnosticReport case final v?) {
      return workspaceFullDocumentDiagnosticReport != null
          ? workspaceFullDocumentDiagnosticReport(v)
          : orElse();
    }
    if (asWorkspaceUnchangedDocumentDiagnosticReport case final v?) {
      return workspaceUnchangedDocumentDiagnosticReport != null
          ? workspaceUnchangedDocumentDiagnosticReport(v)
          : orElse();
    }
    return orElse();
  }
}

/// An event describing a change to a text document. If only a text is provided
/// it is considered to be the full content of the document.
extension type const TextDocumentContentChangeEvent._(Object value) {
  const factory TextDocumentContentChangeEvent.fromJson(Object json) =
      TextDocumentContentChangeEvent._;

  factory TextDocumentContentChangeEvent.textDocumentContentChangePartial(
    TextDocumentContentChangePartial value,
  ) => TextDocumentContentChangeEvent._(value.toJson());

  factory TextDocumentContentChangeEvent.textDocumentContentChangeWholeDocument(
    TextDocumentContentChangeWholeDocument value,
  ) => TextDocumentContentChangeEvent._(value.toJson());

  Object toJson() => value;

  bool get isTextDocumentContentChangePartial =>
      value is TextDocumentContentChangePartial ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('range');

  TextDocumentContentChangePartial? get asTextDocumentContentChangePartial =>
      value is TextDocumentContentChangePartial
      ? value as TextDocumentContentChangePartial
      : isTextDocumentContentChangePartial
      ? TextDocumentContentChangePartial.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isTextDocumentContentChangeWholeDocument =>
      value is TextDocumentContentChangeWholeDocument ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('text') &&
          !(value as Map<String, dynamic>).containsKey('range');

  TextDocumentContentChangeWholeDocument?
  get asTextDocumentContentChangeWholeDocument =>
      value is TextDocumentContentChangeWholeDocument
      ? value as TextDocumentContentChangeWholeDocument
      : isTextDocumentContentChangeWholeDocument
      ? TextDocumentContentChangeWholeDocument.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `TextDocumentContentChangeEvent` union against all variants.
  R when<R>({
    required R Function(TextDocumentContentChangePartial value)
    textDocumentContentChangePartial,
    required R Function(TextDocumentContentChangeWholeDocument value)
    textDocumentContentChangeWholeDocument,
  }) {
    if (asTextDocumentContentChangePartial case final v?) {
      return textDocumentContentChangePartial(v);
    }
    if (asTextDocumentContentChangeWholeDocument case final v?) {
      return textDocumentContentChangeWholeDocument(v);
    }
    throw FormatException(
      'Invalid TextDocumentContentChangeEvent union value: $value',
    );
  }

  /// Matches this `TextDocumentContentChangeEvent` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(TextDocumentContentChangePartial value)?
    textDocumentContentChangePartial,
    R Function(TextDocumentContentChangeWholeDocument value)?
    textDocumentContentChangeWholeDocument,
  }) {
    if (asTextDocumentContentChangePartial case final v?) {
      return textDocumentContentChangePartial != null
          ? textDocumentContentChangePartial(v)
          : orElse();
    }
    if (asTextDocumentContentChangeWholeDocument case final v?) {
      return textDocumentContentChangeWholeDocument != null
          ? textDocumentContentChangeWholeDocument(v)
          : orElse();
    }
    return orElse();
  }
}

/// MarkedString can be used to render human readable text. It is either a
/// markdown string or a code-block that provides a language and a code snippet.
/// The language identifier is semantically equal to the optional language
/// identifier in fenced code blocks in GitHub issues. See
/// https://help.github.com/articles/creating-and-highlighting-code-blocks/#syntax-highlighting
///
/// The pair of a language and a value is an equivalent to markdown:
/// ```${language} ${value} ```
///
/// Note that markdown strings will be sanitized - that means html will be
/// escaped. @deprecated use MarkupContent instead.
@Deprecated('use MarkupContent instead.')
extension type const MarkedString._(
  @Deprecated('use MarkupContent instead.') Object value
) {
  @Deprecated('use MarkupContent instead.')
  const factory MarkedString.fromJson(Object json) = MarkedString._;

  @Deprecated('use MarkupContent instead.')
  const factory MarkedString.string(String value) = MarkedString._;

  @Deprecated('use MarkupContent instead.')
  factory MarkedString.withLanguage(MarkedStringWithLanguage value) =>
      MarkedString._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isWithLanguage =>
      value is MarkedStringWithLanguage ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('language') &&
          (value as Map<String, dynamic>).containsKey('value');

  MarkedStringWithLanguage? get asWithLanguage =>
      value is MarkedStringWithLanguage
      ? value as MarkedStringWithLanguage
      : isWithLanguage
      ? MarkedStringWithLanguage.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `MarkedString` union against all variants.
  @Deprecated('use MarkupContent instead.')
  R when<R>({
    required R Function(String value) string,
    required R Function(MarkedStringWithLanguage value) withLanguage,
  }) {
    if (asWithLanguage case final v?) {
      return withLanguage(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException('Invalid MarkedString union value: $value');
  }

  /// Matches this `MarkedString` union against the provided callbacks,
  /// falling back to [orElse].
  @Deprecated('use MarkupContent instead.')
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(MarkedStringWithLanguage value)? withLanguage,
  }) {
    if (asWithLanguage case final v?) {
      return withLanguage != null ? withLanguage(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// A document filter describes a top level text document or a notebook cell
/// document.
///
/// @since 3.17.0 - support for NotebookCellTextDocumentFilter.
extension type const DocumentFilter._(Object value) {
  const factory DocumentFilter.fromJson(Object json) = DocumentFilter._;

  factory DocumentFilter.textDocumentFilter(TextDocumentFilter value) =>
      DocumentFilter._(value.toJson());

  factory DocumentFilter.notebookCellTextDocumentFilter(
    NotebookCellTextDocumentFilter value,
  ) => DocumentFilter._(value.toJson());

  Object toJson() => value;

  bool get isTextDocumentFilter =>
      value is TextDocumentFilterLanguage ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('language') ||
      value is TextDocumentFilterScheme ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('scheme') ||
      value is TextDocumentFilterPattern ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('pattern');

  TextDocumentFilter? get asTextDocumentFilter =>
      isTextDocumentFilter ? TextDocumentFilter.fromJson(value) : null;

  bool get isNotebookCellTextDocumentFilter =>
      value is NotebookCellTextDocumentFilter ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('notebook');

  NotebookCellTextDocumentFilter? get asNotebookCellTextDocumentFilter =>
      value is NotebookCellTextDocumentFilter
      ? value as NotebookCellTextDocumentFilter
      : isNotebookCellTextDocumentFilter
      ? NotebookCellTextDocumentFilter.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `DocumentFilter` union against all variants.
  R when<R>({
    required R Function(TextDocumentFilter value) textDocumentFilter,
    required R Function(NotebookCellTextDocumentFilter value)
    notebookCellTextDocumentFilter,
  }) {
    if (asNotebookCellTextDocumentFilter case final v?) {
      return notebookCellTextDocumentFilter(v);
    }
    if (asTextDocumentFilter case final v?) {
      return textDocumentFilter(v);
    }
    throw FormatException('Invalid DocumentFilter union value: $value');
  }

  /// Matches this `DocumentFilter` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(TextDocumentFilter value)? textDocumentFilter,
    R Function(NotebookCellTextDocumentFilter value)?
    notebookCellTextDocumentFilter,
  }) {
    if (asNotebookCellTextDocumentFilter case final v?) {
      return notebookCellTextDocumentFilter != null
          ? notebookCellTextDocumentFilter(v)
          : orElse();
    }
    if (asTextDocumentFilter case final v?) {
      return textDocumentFilter != null ? textDocumentFilter(v) : orElse();
    }
    return orElse();
  }
}

/// The glob pattern. Either a string pattern or a relative pattern.
///
/// @since 3.17.0
extension type const GlobPattern._(Object value) {
  const factory GlobPattern.fromJson(Object json) = GlobPattern._;

  const factory GlobPattern.pattern(Pattern value) = GlobPattern._;

  factory GlobPattern.relativePattern(RelativePattern value) =>
      GlobPattern._(value.toJson());

  Object toJson() => value;

  bool get isPattern => value is String;

  Pattern? get asPattern => isPattern ? value as Pattern : null;

  bool get isRelativePattern =>
      value is RelativePattern ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('baseUri') &&
          (value as Map<String, dynamic>).containsKey('pattern');

  RelativePattern? get asRelativePattern => value is RelativePattern
      ? value as RelativePattern
      : isRelativePattern
      ? RelativePattern.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `GlobPattern` union against all variants.
  R when<R>({
    required R Function(Pattern value) pattern,
    required R Function(RelativePattern value) relativePattern,
  }) {
    if (asRelativePattern case final v?) {
      return relativePattern(v);
    }
    if (asPattern case final v?) {
      return pattern(v);
    }
    throw FormatException('Invalid GlobPattern union value: $value');
  }

  /// Matches this `GlobPattern` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Pattern value)? pattern,
    R Function(RelativePattern value)? relativePattern,
  }) {
    if (asRelativePattern case final v?) {
      return relativePattern != null ? relativePattern(v) : orElse();
    }
    if (asPattern case final v?) {
      return pattern != null ? pattern(v) : orElse();
    }
    return orElse();
  }
}

/// A document filter denotes a document by different properties like the
/// `language`, the `scheme` of its resource, or a glob-pattern that is applied
/// to the `path`.
///
/// Glob patterns can have the following syntax: - `*` to match zero or more
/// characters in a path segment - `?` to match on one character in a path
/// segment - `**` to match any number of path segments, including none - `{}`
/// to group sub patterns into an OR expression. (e.g. `**​/*.{ts,js}` matches
/// all TypeScript and JavaScript files) - `[]` to declare a range of characters
/// to match in a path segment (e.g., `example.[0-9]` to match on `example.0`,
/// `example.1`, …) - `[!...]` to negate a range of characters to match in a
/// path segment (e.g., `example.[!0-9]` to match on `example.a`, `example.b`,
/// but not `example.0`)
///
/// @sample A language filter that applies to typescript files on disk: `{
/// language: 'typescript', scheme: 'file' }` @sample A language filter that
/// applies to all package.json paths: `{ language: 'json', pattern:
/// '**package.json' }`
///
/// @since 3.17.0
extension type const TextDocumentFilter._(Object value) {
  const factory TextDocumentFilter.fromJson(Object json) = TextDocumentFilter._;

  factory TextDocumentFilter.language(TextDocumentFilterLanguage value) =>
      TextDocumentFilter._(value.toJson());

  factory TextDocumentFilter.scheme(TextDocumentFilterScheme value) =>
      TextDocumentFilter._(value.toJson());

  factory TextDocumentFilter.pattern(TextDocumentFilterPattern value) =>
      TextDocumentFilter._(value.toJson());

  Object toJson() => value;

  bool get isLanguage =>
      value is TextDocumentFilterLanguage ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('language');

  TextDocumentFilterLanguage? get asLanguage =>
      value is TextDocumentFilterLanguage
      ? value as TextDocumentFilterLanguage
      : isLanguage
      ? TextDocumentFilterLanguage.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isScheme =>
      value is TextDocumentFilterScheme ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('scheme');

  TextDocumentFilterScheme? get asScheme => value is TextDocumentFilterScheme
      ? value as TextDocumentFilterScheme
      : isScheme
      ? TextDocumentFilterScheme.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isPattern =>
      value is TextDocumentFilterPattern ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('pattern');

  TextDocumentFilterPattern? get asPattern => value is TextDocumentFilterPattern
      ? value as TextDocumentFilterPattern
      : isPattern
      ? TextDocumentFilterPattern.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `TextDocumentFilter` union against all variants.
  R when<R>({
    required R Function(TextDocumentFilterLanguage value) language,
    required R Function(TextDocumentFilterScheme value) scheme,
    required R Function(TextDocumentFilterPattern value) pattern,
  }) {
    if (asLanguage case final v?) {
      return language(v);
    }
    if (asScheme case final v?) {
      return scheme(v);
    }
    if (asPattern case final v?) {
      return pattern(v);
    }
    throw FormatException('Invalid TextDocumentFilter union value: $value');
  }

  /// Matches this `TextDocumentFilter` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(TextDocumentFilterLanguage value)? language,
    R Function(TextDocumentFilterScheme value)? scheme,
    R Function(TextDocumentFilterPattern value)? pattern,
  }) {
    if (asLanguage case final v?) {
      return language != null ? language(v) : orElse();
    }
    if (asScheme case final v?) {
      return scheme != null ? scheme(v) : orElse();
    }
    if (asPattern case final v?) {
      return pattern != null ? pattern(v) : orElse();
    }
    return orElse();
  }
}

/// A notebook document filter denotes a notebook document by different
/// properties. The properties will be match against the notebook's URI (same as
/// with documents)
///
/// @since 3.17.0
extension type const NotebookDocumentFilter._(Object value) {
  const factory NotebookDocumentFilter.fromJson(Object json) =
      NotebookDocumentFilter._;

  factory NotebookDocumentFilter.notebookType(
    NotebookDocumentFilterNotebookType value,
  ) => NotebookDocumentFilter._(value.toJson());

  factory NotebookDocumentFilter.scheme(NotebookDocumentFilterScheme value) =>
      NotebookDocumentFilter._(value.toJson());

  factory NotebookDocumentFilter.pattern(NotebookDocumentFilterPattern value) =>
      NotebookDocumentFilter._(value.toJson());

  Object toJson() => value;

  bool get isNotebookType =>
      value is NotebookDocumentFilterNotebookType ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('notebookType');

  NotebookDocumentFilterNotebookType? get asNotebookType =>
      value is NotebookDocumentFilterNotebookType
      ? value as NotebookDocumentFilterNotebookType
      : isNotebookType
      ? NotebookDocumentFilterNotebookType.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  bool get isScheme =>
      value is NotebookDocumentFilterScheme ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('scheme');

  NotebookDocumentFilterScheme? get asScheme =>
      value is NotebookDocumentFilterScheme
      ? value as NotebookDocumentFilterScheme
      : isScheme
      ? NotebookDocumentFilterScheme.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isPattern =>
      value is NotebookDocumentFilterPattern ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('pattern');

  NotebookDocumentFilterPattern? get asPattern =>
      value is NotebookDocumentFilterPattern
      ? value as NotebookDocumentFilterPattern
      : isPattern
      ? NotebookDocumentFilterPattern.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `NotebookDocumentFilter` union against all variants.
  R when<R>({
    required R Function(NotebookDocumentFilterNotebookType value) notebookType,
    required R Function(NotebookDocumentFilterScheme value) scheme,
    required R Function(NotebookDocumentFilterPattern value) pattern,
  }) {
    if (asNotebookType case final v?) {
      return notebookType(v);
    }
    if (asScheme case final v?) {
      return scheme(v);
    }
    if (asPattern case final v?) {
      return pattern(v);
    }
    throw FormatException('Invalid NotebookDocumentFilter union value: $value');
  }

  /// Matches this `NotebookDocumentFilter` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(NotebookDocumentFilterNotebookType value)? notebookType,
    R Function(NotebookDocumentFilterScheme value)? scheme,
    R Function(NotebookDocumentFilterPattern value)? pattern,
  }) {
    if (asNotebookType case final v?) {
      return notebookType != null ? notebookType(v) : orElse();
    }
    if (asScheme case final v?) {
      return scheme != null ? scheme(v) : orElse();
    }
    if (asPattern case final v?) {
      return pattern != null ? pattern(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: DiagnosticMessage.
extension type const DiagnosticMessage._(Object value) {
  const factory DiagnosticMessage.fromJson(Object json) = DiagnosticMessage._;

  const factory DiagnosticMessage.string(String value) = DiagnosticMessage._;

  factory DiagnosticMessage.markupContent(MarkupContent value) =>
      DiagnosticMessage._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isMarkupContent =>
      value is MarkupContent ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('kind') &&
          (value as Map<String, dynamic>).containsKey('value');

  MarkupContent? get asMarkupContent => value is MarkupContent
      ? value as MarkupContent
      : isMarkupContent
      ? MarkupContent.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `DiagnosticMessage` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(MarkupContent value) markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException('Invalid DiagnosticMessage union value: $value');
  }

  /// Matches this `DiagnosticMessage` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(MarkupContent value)? markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent != null ? markupContent(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: RelatedFullDocumentDiagnosticReportRelatedDocumentsValue.
extension type const RelatedFullDocumentDiagnosticReportRelatedDocumentsValue._(
  Object value
) {
  const factory RelatedFullDocumentDiagnosticReportRelatedDocumentsValue.fromJson(
    Object json,
  ) = RelatedFullDocumentDiagnosticReportRelatedDocumentsValue._;

  factory RelatedFullDocumentDiagnosticReportRelatedDocumentsValue.fullDocumentDiagnosticReport(
    FullDocumentDiagnosticReport value,
  ) => RelatedFullDocumentDiagnosticReportRelatedDocumentsValue._(
    value.toJson(),
  );

  factory RelatedFullDocumentDiagnosticReportRelatedDocumentsValue.unchangedDocumentDiagnosticReport(
    UnchangedDocumentDiagnosticReport value,
  ) => RelatedFullDocumentDiagnosticReportRelatedDocumentsValue._(
    value.toJson(),
  );

  Object toJson() => value;

  bool get isFullDocumentDiagnosticReport =>
      value is FullDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'full';

  FullDocumentDiagnosticReport? get asFullDocumentDiagnosticReport =>
      value is FullDocumentDiagnosticReport
      ? value as FullDocumentDiagnosticReport
      : isFullDocumentDiagnosticReport
      ? FullDocumentDiagnosticReport.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isUnchangedDocumentDiagnosticReport =>
      value is UnchangedDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'unchanged';

  UnchangedDocumentDiagnosticReport? get asUnchangedDocumentDiagnosticReport =>
      value is UnchangedDocumentDiagnosticReport
      ? value as UnchangedDocumentDiagnosticReport
      : isUnchangedDocumentDiagnosticReport
      ? UnchangedDocumentDiagnosticReport.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `RelatedFullDocumentDiagnosticReportRelatedDocumentsValue` union against all variants.
  R when<R>({
    required R Function(FullDocumentDiagnosticReport value)
    fullDocumentDiagnosticReport,
    required R Function(UnchangedDocumentDiagnosticReport value)
    unchangedDocumentDiagnosticReport,
  }) {
    if (asFullDocumentDiagnosticReport case final v?) {
      return fullDocumentDiagnosticReport(v);
    }
    if (asUnchangedDocumentDiagnosticReport case final v?) {
      return unchangedDocumentDiagnosticReport(v);
    }
    throw FormatException(
      'Invalid RelatedFullDocumentDiagnosticReportRelatedDocumentsValue union value: $value',
    );
  }

  /// Matches this `RelatedFullDocumentDiagnosticReportRelatedDocumentsValue` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(FullDocumentDiagnosticReport value)?
    fullDocumentDiagnosticReport,
    R Function(UnchangedDocumentDiagnosticReport value)?
    unchangedDocumentDiagnosticReport,
  }) {
    if (asFullDocumentDiagnosticReport case final v?) {
      return fullDocumentDiagnosticReport != null
          ? fullDocumentDiagnosticReport(v)
          : orElse();
    }
    if (asUnchangedDocumentDiagnosticReport case final v?) {
      return unchangedDocumentDiagnosticReport != null
          ? unchangedDocumentDiagnosticReport(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue.
extension type const RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue._(
  Object value
) {
  const factory RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue.fromJson(
    Object json,
  ) = RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue._;

  factory RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue.fullDocumentDiagnosticReport(
    FullDocumentDiagnosticReport value,
  ) => RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue._(
    value.toJson(),
  );

  factory RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue.unchangedDocumentDiagnosticReport(
    UnchangedDocumentDiagnosticReport value,
  ) => RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue._(
    value.toJson(),
  );

  Object toJson() => value;

  bool get isFullDocumentDiagnosticReport =>
      value is FullDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'full';

  FullDocumentDiagnosticReport? get asFullDocumentDiagnosticReport =>
      value is FullDocumentDiagnosticReport
      ? value as FullDocumentDiagnosticReport
      : isFullDocumentDiagnosticReport
      ? FullDocumentDiagnosticReport.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isUnchangedDocumentDiagnosticReport =>
      value is UnchangedDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'unchanged';

  UnchangedDocumentDiagnosticReport? get asUnchangedDocumentDiagnosticReport =>
      value is UnchangedDocumentDiagnosticReport
      ? value as UnchangedDocumentDiagnosticReport
      : isUnchangedDocumentDiagnosticReport
      ? UnchangedDocumentDiagnosticReport.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue` union against all variants.
  R when<R>({
    required R Function(FullDocumentDiagnosticReport value)
    fullDocumentDiagnosticReport,
    required R Function(UnchangedDocumentDiagnosticReport value)
    unchangedDocumentDiagnosticReport,
  }) {
    if (asFullDocumentDiagnosticReport case final v?) {
      return fullDocumentDiagnosticReport(v);
    }
    if (asUnchangedDocumentDiagnosticReport case final v?) {
      return unchangedDocumentDiagnosticReport(v);
    }
    throw FormatException(
      'Invalid RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue union value: $value',
    );
  }

  /// Matches this `RelatedUnchangedDocumentDiagnosticReportRelatedDocumentsValue` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(FullDocumentDiagnosticReport value)?
    fullDocumentDiagnosticReport,
    R Function(UnchangedDocumentDiagnosticReport value)?
    unchangedDocumentDiagnosticReport,
  }) {
    if (asFullDocumentDiagnosticReport case final v?) {
      return fullDocumentDiagnosticReport != null
          ? fullDocumentDiagnosticReport(v)
          : orElse();
    }
    if (asUnchangedDocumentDiagnosticReport case final v?) {
      return unchangedDocumentDiagnosticReport != null
          ? unchangedDocumentDiagnosticReport(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: DocumentDiagnosticReportPartialResultRelatedDocumentsValue.
extension type const DocumentDiagnosticReportPartialResultRelatedDocumentsValue._(
  Object value
) {
  const factory DocumentDiagnosticReportPartialResultRelatedDocumentsValue.fromJson(
    Object json,
  ) = DocumentDiagnosticReportPartialResultRelatedDocumentsValue._;

  factory DocumentDiagnosticReportPartialResultRelatedDocumentsValue.fullDocumentDiagnosticReport(
    FullDocumentDiagnosticReport value,
  ) => DocumentDiagnosticReportPartialResultRelatedDocumentsValue._(
    value.toJson(),
  );

  factory DocumentDiagnosticReportPartialResultRelatedDocumentsValue.unchangedDocumentDiagnosticReport(
    UnchangedDocumentDiagnosticReport value,
  ) => DocumentDiagnosticReportPartialResultRelatedDocumentsValue._(
    value.toJson(),
  );

  Object toJson() => value;

  bool get isFullDocumentDiagnosticReport =>
      value is FullDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'full';

  FullDocumentDiagnosticReport? get asFullDocumentDiagnosticReport =>
      value is FullDocumentDiagnosticReport
      ? value as FullDocumentDiagnosticReport
      : isFullDocumentDiagnosticReport
      ? FullDocumentDiagnosticReport.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isUnchangedDocumentDiagnosticReport =>
      value is UnchangedDocumentDiagnosticReport ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'unchanged';

  UnchangedDocumentDiagnosticReport? get asUnchangedDocumentDiagnosticReport =>
      value is UnchangedDocumentDiagnosticReport
      ? value as UnchangedDocumentDiagnosticReport
      : isUnchangedDocumentDiagnosticReport
      ? UnchangedDocumentDiagnosticReport.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `DocumentDiagnosticReportPartialResultRelatedDocumentsValue` union against all variants.
  R when<R>({
    required R Function(FullDocumentDiagnosticReport value)
    fullDocumentDiagnosticReport,
    required R Function(UnchangedDocumentDiagnosticReport value)
    unchangedDocumentDiagnosticReport,
  }) {
    if (asFullDocumentDiagnosticReport case final v?) {
      return fullDocumentDiagnosticReport(v);
    }
    if (asUnchangedDocumentDiagnosticReport case final v?) {
      return unchangedDocumentDiagnosticReport(v);
    }
    throw FormatException(
      'Invalid DocumentDiagnosticReportPartialResultRelatedDocumentsValue union value: $value',
    );
  }

  /// Matches this `DocumentDiagnosticReportPartialResultRelatedDocumentsValue` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(FullDocumentDiagnosticReport value)?
    fullDocumentDiagnosticReport,
    R Function(UnchangedDocumentDiagnosticReport value)?
    unchangedDocumentDiagnosticReport,
  }) {
    if (asFullDocumentDiagnosticReport case final v?) {
      return fullDocumentDiagnosticReport != null
          ? fullDocumentDiagnosticReport(v)
          : orElse();
    }
    if (asUnchangedDocumentDiagnosticReport case final v?) {
      return unchangedDocumentDiagnosticReport != null
          ? unchangedDocumentDiagnosticReport(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: RelativePatternBaseUri.
extension type const RelativePatternBaseUri._(Object value) {
  const factory RelativePatternBaseUri.fromJson(Object json) =
      RelativePatternBaseUri._;

  factory RelativePatternBaseUri.workspaceFolder(WorkspaceFolder value) =>
      RelativePatternBaseUri._(value.toJson());

  const factory RelativePatternBaseUri.string(String value) =
      RelativePatternBaseUri._;

  Object toJson() => value;

  bool get isWorkspaceFolder =>
      value is WorkspaceFolder ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('uri') &&
          (value as Map<String, dynamic>).containsKey('name');

  WorkspaceFolder? get asWorkspaceFolder => value is WorkspaceFolder
      ? value as WorkspaceFolder
      : isWorkspaceFolder
      ? WorkspaceFolder.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  /// Exhaustively matches this `RelativePatternBaseUri` union against all variants.
  R when<R>({
    required R Function(WorkspaceFolder value) workspaceFolder,
    required R Function(String value) string,
  }) {
    if (asWorkspaceFolder case final v?) {
      return workspaceFolder(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException('Invalid RelativePatternBaseUri union value: $value');
  }

  /// Matches this `RelativePatternBaseUri` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(WorkspaceFolder value)? workspaceFolder,
    R Function(String value)? string,
  }) {
    if (asWorkspaceFolder case final v?) {
      return workspaceFolder != null ? workspaceFolder(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: NotebookCellTextDocumentFilterNotebook.
extension type const NotebookCellTextDocumentFilterNotebook._(Object value) {
  const factory NotebookCellTextDocumentFilterNotebook.fromJson(Object json) =
      NotebookCellTextDocumentFilterNotebook._;

  const factory NotebookCellTextDocumentFilterNotebook.string(String value) =
      NotebookCellTextDocumentFilterNotebook._;

  factory NotebookCellTextDocumentFilterNotebook.notebookDocumentFilter(
    NotebookDocumentFilter value,
  ) => NotebookCellTextDocumentFilterNotebook._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isNotebookDocumentFilter =>
      value is NotebookDocumentFilterNotebookType ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('notebookType') ||
      value is NotebookDocumentFilterScheme ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('scheme') ||
      value is NotebookDocumentFilterPattern ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('pattern');

  NotebookDocumentFilter? get asNotebookDocumentFilter =>
      isNotebookDocumentFilter ? NotebookDocumentFilter.fromJson(value) : null;

  /// Exhaustively matches this `NotebookCellTextDocumentFilterNotebook` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(NotebookDocumentFilter value) notebookDocumentFilter,
  }) {
    if (asString case final v?) {
      return string(v);
    }
    if (asNotebookDocumentFilter case final v?) {
      return notebookDocumentFilter(v);
    }
    throw FormatException(
      'Invalid NotebookCellTextDocumentFilterNotebook union value: $value',
    );
  }

  /// Matches this `NotebookCellTextDocumentFilterNotebook` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(NotebookDocumentFilter value)? notebookDocumentFilter,
  }) {
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    if (asNotebookDocumentFilter case final v?) {
      return notebookDocumentFilter != null
          ? notebookDocumentFilter(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: SemanticTokensOptionsRange.
extension type const SemanticTokensOptionsRange._(Object value) {
  const factory SemanticTokensOptionsRange.fromJson(Object json) =
      SemanticTokensOptionsRange._;

  const factory SemanticTokensOptionsRange.bool(bool value) =
      SemanticTokensOptionsRange._;

  factory SemanticTokensOptionsRange.empty() =>
      const SemanticTokensOptionsRange._({});

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isEmpty => value is Map<String, dynamic>;

  Object? get asEmpty {
    if (isEmpty) {
      return ();
    }
    return null;
  }

  /// Exhaustively matches this `SemanticTokensOptionsRange` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function() empty,
  }) {
    if (asBool case final v?) {
      return bool(v);
    }
    if (isEmpty) {
      return empty();
    }
    throw FormatException(
      'Invalid SemanticTokensOptionsRange union value: $value',
    );
  }

  /// Matches this `SemanticTokensOptionsRange` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function()? empty,
  }) {
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    if (isEmpty) {
      return empty != null ? empty() : orElse();
    }
    return orElse();
  }
}

/// Inline union: SemanticTokensOptionsFull.
extension type const SemanticTokensOptionsFull._(Object value) {
  const factory SemanticTokensOptionsFull.fromJson(Object json) =
      SemanticTokensOptionsFull._;

  const factory SemanticTokensOptionsFull.bool(bool value) =
      SemanticTokensOptionsFull._;

  factory SemanticTokensOptionsFull.semanticTokensFullDelta(
    SemanticTokensFullDelta value,
  ) => SemanticTokensOptionsFull._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isSemanticTokensFullDelta =>
      value is SemanticTokensFullDelta || value is Map<String, dynamic>;

  SemanticTokensFullDelta? get asSemanticTokensFullDelta =>
      value is SemanticTokensFullDelta
      ? value as SemanticTokensFullDelta
      : isSemanticTokensFullDelta
      ? SemanticTokensFullDelta.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `SemanticTokensOptionsFull` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(SemanticTokensFullDelta value) semanticTokensFullDelta,
  }) {
    if (asSemanticTokensFullDelta case final v?) {
      return semanticTokensFullDelta(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid SemanticTokensOptionsFull union value: $value',
    );
  }

  /// Matches this `SemanticTokensOptionsFull` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(SemanticTokensFullDelta value)? semanticTokensFullDelta,
  }) {
    if (asSemanticTokensFullDelta case final v?) {
      return semanticTokensFullDelta != null
          ? semanticTokensFullDelta(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: TextDocumentEditEditsItem.
extension type const TextDocumentEditEditsItem._(Object value) {
  const factory TextDocumentEditEditsItem.fromJson(Object json) =
      TextDocumentEditEditsItem._;

  factory TextDocumentEditEditsItem.textEdit(TextEdit value) =>
      TextDocumentEditEditsItem._(value.toJson());

  factory TextDocumentEditEditsItem.annotatedTextEdit(
    AnnotatedTextEdit value,
  ) => TextDocumentEditEditsItem._(value.toJson());

  factory TextDocumentEditEditsItem.snippetTextEdit(SnippetTextEdit value) =>
      TextDocumentEditEditsItem._(value.toJson());

  Object toJson() => value;

  bool get isTextEdit =>
      value is TextEdit ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('range') &&
          (value as Map<String, dynamic>).containsKey('newText') &&
          !(value as Map<String, dynamic>).containsKey('annotationId') &&
          !(value as Map<String, dynamic>).containsKey('snippet');

  TextEdit? get asTextEdit => value is TextEdit
      ? value as TextEdit
      : isTextEdit
      ? TextEdit.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isAnnotatedTextEdit =>
      value is AnnotatedTextEdit ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('annotationId');

  AnnotatedTextEdit? get asAnnotatedTextEdit => value is AnnotatedTextEdit
      ? value as AnnotatedTextEdit
      : isAnnotatedTextEdit
      ? AnnotatedTextEdit.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isSnippetTextEdit =>
      value is SnippetTextEdit ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('snippet');

  SnippetTextEdit? get asSnippetTextEdit => value is SnippetTextEdit
      ? value as SnippetTextEdit
      : isSnippetTextEdit
      ? SnippetTextEdit.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `TextDocumentEditEditsItem` union against all variants.
  R when<R>({
    required R Function(TextEdit value) textEdit,
    required R Function(AnnotatedTextEdit value) annotatedTextEdit,
    required R Function(SnippetTextEdit value) snippetTextEdit,
  }) {
    if (asTextEdit case final v?) {
      return textEdit(v);
    }
    if (asAnnotatedTextEdit case final v?) {
      return annotatedTextEdit(v);
    }
    if (asSnippetTextEdit case final v?) {
      return snippetTextEdit(v);
    }
    throw FormatException(
      'Invalid TextDocumentEditEditsItem union value: $value',
    );
  }

  /// Matches this `TextDocumentEditEditsItem` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(TextEdit value)? textEdit,
    R Function(AnnotatedTextEdit value)? annotatedTextEdit,
    R Function(SnippetTextEdit value)? snippetTextEdit,
  }) {
    if (asTextEdit case final v?) {
      return textEdit != null ? textEdit(v) : orElse();
    }
    if (asAnnotatedTextEdit case final v?) {
      return annotatedTextEdit != null ? annotatedTextEdit(v) : orElse();
    }
    if (asSnippetTextEdit case final v?) {
      return snippetTextEdit != null ? snippetTextEdit(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: WorkspaceEditDocumentChangesItem.
extension type const WorkspaceEditDocumentChangesItem._(Object value) {
  const factory WorkspaceEditDocumentChangesItem.fromJson(Object json) =
      WorkspaceEditDocumentChangesItem._;

  factory WorkspaceEditDocumentChangesItem.textDocumentEdit(
    TextDocumentEdit value,
  ) => WorkspaceEditDocumentChangesItem._(value.toJson());

  factory WorkspaceEditDocumentChangesItem.createFile(CreateFile value) =>
      WorkspaceEditDocumentChangesItem._(value.toJson());

  factory WorkspaceEditDocumentChangesItem.renameFile(RenameFile value) =>
      WorkspaceEditDocumentChangesItem._(value.toJson());

  factory WorkspaceEditDocumentChangesItem.deleteFile(DeleteFile value) =>
      WorkspaceEditDocumentChangesItem._(value.toJson());

  Object toJson() => value;

  bool get isTextDocumentEdit =>
      value is TextDocumentEdit ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('textDocument');

  TextDocumentEdit? get asTextDocumentEdit => value is TextDocumentEdit
      ? value as TextDocumentEdit
      : isTextDocumentEdit
      ? TextDocumentEdit.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isCreateFile =>
      value is CreateFile ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'create';

  CreateFile? get asCreateFile => value is CreateFile
      ? value as CreateFile
      : isCreateFile
      ? CreateFile.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isRenameFile =>
      value is RenameFile ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'rename';

  RenameFile? get asRenameFile => value is RenameFile
      ? value as RenameFile
      : isRenameFile
      ? RenameFile.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isDeleteFile =>
      value is DeleteFile ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'delete';

  DeleteFile? get asDeleteFile => value is DeleteFile
      ? value as DeleteFile
      : isDeleteFile
      ? DeleteFile.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `WorkspaceEditDocumentChangesItem` union against all variants.
  R when<R>({
    required R Function(TextDocumentEdit value) textDocumentEdit,
    required R Function(CreateFile value) createFile,
    required R Function(RenameFile value) renameFile,
    required R Function(DeleteFile value) deleteFile,
  }) {
    if (asTextDocumentEdit case final v?) {
      return textDocumentEdit(v);
    }
    if (asCreateFile case final v?) {
      return createFile(v);
    }
    if (asRenameFile case final v?) {
      return renameFile(v);
    }
    if (asDeleteFile case final v?) {
      return deleteFile(v);
    }
    throw FormatException(
      'Invalid WorkspaceEditDocumentChangesItem union value: $value',
    );
  }

  /// Matches this `WorkspaceEditDocumentChangesItem` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(TextDocumentEdit value)? textDocumentEdit,
    R Function(CreateFile value)? createFile,
    R Function(RenameFile value)? renameFile,
    R Function(DeleteFile value)? deleteFile,
  }) {
    if (asTextDocumentEdit case final v?) {
      return textDocumentEdit != null ? textDocumentEdit(v) : orElse();
    }
    if (asCreateFile case final v?) {
      return createFile != null ? createFile(v) : orElse();
    }
    if (asRenameFile case final v?) {
      return renameFile != null ? renameFile(v) : orElse();
    }
    if (asDeleteFile case final v?) {
      return deleteFile != null ? deleteFile(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: InlayHintLabelPartTooltip.
extension type const InlayHintLabelPartTooltip._(Object value) {
  const factory InlayHintLabelPartTooltip.fromJson(Object json) =
      InlayHintLabelPartTooltip._;

  const factory InlayHintLabelPartTooltip.string(String value) =
      InlayHintLabelPartTooltip._;

  factory InlayHintLabelPartTooltip.markupContent(MarkupContent value) =>
      InlayHintLabelPartTooltip._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isMarkupContent =>
      value is MarkupContent ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('kind') &&
          (value as Map<String, dynamic>).containsKey('value');

  MarkupContent? get asMarkupContent => value is MarkupContent
      ? value as MarkupContent
      : isMarkupContent
      ? MarkupContent.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `InlayHintLabelPartTooltip` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(MarkupContent value) markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException(
      'Invalid InlayHintLabelPartTooltip union value: $value',
    );
  }

  /// Matches this `InlayHintLabelPartTooltip` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(MarkupContent value)? markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent != null ? markupContent(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: InlayHintLabel.
extension type const InlayHintLabel._(Object value) {
  const factory InlayHintLabel.fromJson(Object json) = InlayHintLabel._;

  const factory InlayHintLabel.string(String value) = InlayHintLabel._;

  factory InlayHintLabel.partList(List<InlayHintLabelPart> value) =>
      InlayHintLabel._([for (final e in value) e.toJson()]);

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isPartList => value is List;

  List<InlayHintLabelPart>? get asPartList => value is List<InlayHintLabelPart>
      ? value as List<InlayHintLabelPart>
      : isPartList
      ? [
          for (final e in value as List)
            e is InlayHintLabelPart
                ? e
                : InlayHintLabelPart.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  /// Exhaustively matches this `InlayHintLabel` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(List<InlayHintLabelPart> value) partList,
  }) {
    if (asString case final v?) {
      return string(v);
    }
    if (asPartList case final v?) {
      return partList(v);
    }
    throw FormatException('Invalid InlayHintLabel union value: $value');
  }

  /// Matches this `InlayHintLabel` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(List<InlayHintLabelPart> value)? partList,
  }) {
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    if (asPartList case final v?) {
      return partList != null ? partList(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: InlayHintTooltip.
extension type const InlayHintTooltip._(Object value) {
  const factory InlayHintTooltip.fromJson(Object json) = InlayHintTooltip._;

  const factory InlayHintTooltip.string(String value) = InlayHintTooltip._;

  factory InlayHintTooltip.markupContent(MarkupContent value) =>
      InlayHintTooltip._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isMarkupContent =>
      value is MarkupContent ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('kind') &&
          (value as Map<String, dynamic>).containsKey('value');

  MarkupContent? get asMarkupContent => value is MarkupContent
      ? value as MarkupContent
      : isMarkupContent
      ? MarkupContent.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `InlayHintTooltip` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(MarkupContent value) markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException('Invalid InlayHintTooltip union value: $value');
  }

  /// Matches this `InlayHintTooltip` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(MarkupContent value)? markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent != null ? markupContent(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: NotebookDocumentFilterWithNotebookNotebook.
extension type const NotebookDocumentFilterWithNotebookNotebook._(
  Object value
) {
  const factory NotebookDocumentFilterWithNotebookNotebook.fromJson(
    Object json,
  ) = NotebookDocumentFilterWithNotebookNotebook._;

  const factory NotebookDocumentFilterWithNotebookNotebook.string(
    String value,
  ) = NotebookDocumentFilterWithNotebookNotebook._;

  factory NotebookDocumentFilterWithNotebookNotebook.notebookDocumentFilter(
    NotebookDocumentFilter value,
  ) => NotebookDocumentFilterWithNotebookNotebook._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isNotebookDocumentFilter =>
      value is NotebookDocumentFilterNotebookType ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('notebookType') ||
      value is NotebookDocumentFilterScheme ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('scheme') ||
      value is NotebookDocumentFilterPattern ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('pattern');

  NotebookDocumentFilter? get asNotebookDocumentFilter =>
      isNotebookDocumentFilter ? NotebookDocumentFilter.fromJson(value) : null;

  /// Exhaustively matches this `NotebookDocumentFilterWithNotebookNotebook` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(NotebookDocumentFilter value) notebookDocumentFilter,
  }) {
    if (asString case final v?) {
      return string(v);
    }
    if (asNotebookDocumentFilter case final v?) {
      return notebookDocumentFilter(v);
    }
    throw FormatException(
      'Invalid NotebookDocumentFilterWithNotebookNotebook union value: $value',
    );
  }

  /// Matches this `NotebookDocumentFilterWithNotebookNotebook` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(NotebookDocumentFilter value)? notebookDocumentFilter,
  }) {
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    if (asNotebookDocumentFilter case final v?) {
      return notebookDocumentFilter != null
          ? notebookDocumentFilter(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: NotebookDocumentFilterWithCellsNotebook.
extension type const NotebookDocumentFilterWithCellsNotebook._(Object value) {
  const factory NotebookDocumentFilterWithCellsNotebook.fromJson(Object json) =
      NotebookDocumentFilterWithCellsNotebook._;

  const factory NotebookDocumentFilterWithCellsNotebook.string(String value) =
      NotebookDocumentFilterWithCellsNotebook._;

  factory NotebookDocumentFilterWithCellsNotebook.notebookDocumentFilter(
    NotebookDocumentFilter value,
  ) => NotebookDocumentFilterWithCellsNotebook._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isNotebookDocumentFilter =>
      value is NotebookDocumentFilterNotebookType ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('notebookType') ||
      value is NotebookDocumentFilterScheme ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('scheme') ||
      value is NotebookDocumentFilterPattern ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('pattern');

  NotebookDocumentFilter? get asNotebookDocumentFilter =>
      isNotebookDocumentFilter ? NotebookDocumentFilter.fromJson(value) : null;

  /// Exhaustively matches this `NotebookDocumentFilterWithCellsNotebook` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(NotebookDocumentFilter value) notebookDocumentFilter,
  }) {
    if (asString case final v?) {
      return string(v);
    }
    if (asNotebookDocumentFilter case final v?) {
      return notebookDocumentFilter(v);
    }
    throw FormatException(
      'Invalid NotebookDocumentFilterWithCellsNotebook union value: $value',
    );
  }

  /// Matches this `NotebookDocumentFilterWithCellsNotebook` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(NotebookDocumentFilter value)? notebookDocumentFilter,
  }) {
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    if (asNotebookDocumentFilter case final v?) {
      return notebookDocumentFilter != null
          ? notebookDocumentFilter(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: NotebookDocumentSyncOptionsNotebookSelectorItem.
extension type const NotebookDocumentSyncOptionsNotebookSelectorItem._(
  Object value
) {
  const factory NotebookDocumentSyncOptionsNotebookSelectorItem.fromJson(
    Object json,
  ) = NotebookDocumentSyncOptionsNotebookSelectorItem._;

  factory NotebookDocumentSyncOptionsNotebookSelectorItem.notebookDocumentFilterWithNotebook(
    NotebookDocumentFilterWithNotebook value,
  ) => NotebookDocumentSyncOptionsNotebookSelectorItem._(value.toJson());

  factory NotebookDocumentSyncOptionsNotebookSelectorItem.notebookDocumentFilterWithCells(
    NotebookDocumentFilterWithCells value,
  ) => NotebookDocumentSyncOptionsNotebookSelectorItem._(value.toJson());

  Object toJson() => value;

  bool get isNotebookDocumentFilterWithNotebook =>
      value is NotebookDocumentFilterWithNotebook ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('notebook');

  NotebookDocumentFilterWithNotebook?
  get asNotebookDocumentFilterWithNotebook =>
      value is NotebookDocumentFilterWithNotebook
      ? value as NotebookDocumentFilterWithNotebook
      : isNotebookDocumentFilterWithNotebook
      ? NotebookDocumentFilterWithNotebook.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  bool get isNotebookDocumentFilterWithCells =>
      value is NotebookDocumentFilterWithCells ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('cells');

  NotebookDocumentFilterWithCells? get asNotebookDocumentFilterWithCells =>
      value is NotebookDocumentFilterWithCells
      ? value as NotebookDocumentFilterWithCells
      : isNotebookDocumentFilterWithCells
      ? NotebookDocumentFilterWithCells.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `NotebookDocumentSyncOptionsNotebookSelectorItem` union against all variants.
  R when<R>({
    required R Function(NotebookDocumentFilterWithNotebook value)
    notebookDocumentFilterWithNotebook,
    required R Function(NotebookDocumentFilterWithCells value)
    notebookDocumentFilterWithCells,
  }) {
    if (asNotebookDocumentFilterWithNotebook case final v?) {
      return notebookDocumentFilterWithNotebook(v);
    }
    if (asNotebookDocumentFilterWithCells case final v?) {
      return notebookDocumentFilterWithCells(v);
    }
    throw FormatException(
      'Invalid NotebookDocumentSyncOptionsNotebookSelectorItem union value: $value',
    );
  }

  /// Matches this `NotebookDocumentSyncOptionsNotebookSelectorItem` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(NotebookDocumentFilterWithNotebook value)?
    notebookDocumentFilterWithNotebook,
    R Function(NotebookDocumentFilterWithCells value)?
    notebookDocumentFilterWithCells,
  }) {
    if (asNotebookDocumentFilterWithNotebook case final v?) {
      return notebookDocumentFilterWithNotebook != null
          ? notebookDocumentFilterWithNotebook(v)
          : orElse();
    }
    if (asNotebookDocumentFilterWithCells case final v?) {
      return notebookDocumentFilterWithCells != null
          ? notebookDocumentFilterWithCells(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: InlineCompletionItemInsertText.
extension type const InlineCompletionItemInsertText._(Object value) {
  const factory InlineCompletionItemInsertText.fromJson(Object json) =
      InlineCompletionItemInsertText._;

  const factory InlineCompletionItemInsertText.string(String value) =
      InlineCompletionItemInsertText._;

  factory InlineCompletionItemInsertText.stringValue(StringValue value) =>
      InlineCompletionItemInsertText._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isStringValue =>
      value is StringValue ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['kind'] == 'snippet' &&
          (value as Map<String, dynamic>).containsKey('value');

  StringValue? get asStringValue => value is StringValue
      ? value as StringValue
      : isStringValue
      ? StringValue.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `InlineCompletionItemInsertText` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(StringValue value) stringValue,
  }) {
    if (asStringValue case final v?) {
      return stringValue(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException(
      'Invalid InlineCompletionItemInsertText union value: $value',
    );
  }

  /// Matches this `InlineCompletionItemInsertText` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(StringValue value)? stringValue,
  }) {
    if (asStringValue case final v?) {
      return stringValue != null ? stringValue(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ClientSemanticTokensRequestOptionsRange.
extension type const ClientSemanticTokensRequestOptionsRange._(Object value) {
  const factory ClientSemanticTokensRequestOptionsRange.fromJson(Object json) =
      ClientSemanticTokensRequestOptionsRange._;

  const factory ClientSemanticTokensRequestOptionsRange.bool(bool value) =
      ClientSemanticTokensRequestOptionsRange._;

  factory ClientSemanticTokensRequestOptionsRange.empty() =>
      const ClientSemanticTokensRequestOptionsRange._({});

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isEmpty => value is Map<String, dynamic>;

  Object? get asEmpty {
    if (isEmpty) {
      return ();
    }
    return null;
  }

  /// Exhaustively matches this `ClientSemanticTokensRequestOptionsRange` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function() empty,
  }) {
    if (asBool case final v?) {
      return bool(v);
    }
    if (isEmpty) {
      return empty();
    }
    throw FormatException(
      'Invalid ClientSemanticTokensRequestOptionsRange union value: $value',
    );
  }

  /// Matches this `ClientSemanticTokensRequestOptionsRange` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function()? empty,
  }) {
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    if (isEmpty) {
      return empty != null ? empty() : orElse();
    }
    return orElse();
  }
}

/// Inline union: ClientSemanticTokensRequestOptionsFull.
extension type const ClientSemanticTokensRequestOptionsFull._(Object value) {
  const factory ClientSemanticTokensRequestOptionsFull.fromJson(Object json) =
      ClientSemanticTokensRequestOptionsFull._;

  const factory ClientSemanticTokensRequestOptionsFull.bool(bool value) =
      ClientSemanticTokensRequestOptionsFull._;

  factory ClientSemanticTokensRequestOptionsFull.clientSemanticTokensRequestFullDelta(
    ClientSemanticTokensRequestFullDelta value,
  ) => ClientSemanticTokensRequestOptionsFull._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isClientSemanticTokensRequestFullDelta =>
      value is ClientSemanticTokensRequestFullDelta ||
      value is Map<String, dynamic>;

  ClientSemanticTokensRequestFullDelta?
  get asClientSemanticTokensRequestFullDelta =>
      value is ClientSemanticTokensRequestFullDelta
      ? value as ClientSemanticTokensRequestFullDelta
      : isClientSemanticTokensRequestFullDelta
      ? ClientSemanticTokensRequestFullDelta.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `ClientSemanticTokensRequestOptionsFull` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(ClientSemanticTokensRequestFullDelta value)
    clientSemanticTokensRequestFullDelta,
  }) {
    if (asClientSemanticTokensRequestFullDelta case final v?) {
      return clientSemanticTokensRequestFullDelta(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ClientSemanticTokensRequestOptionsFull union value: $value',
    );
  }

  /// Matches this `ClientSemanticTokensRequestOptionsFull` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(ClientSemanticTokensRequestFullDelta value)?
    clientSemanticTokensRequestFullDelta,
  }) {
    if (asClientSemanticTokensRequestFullDelta case final v?) {
      return clientSemanticTokensRequestFullDelta != null
          ? clientSemanticTokensRequestFullDelta(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: TextDocumentSyncOptionsSave.
extension type const TextDocumentSyncOptionsSave._(Object value) {
  const factory TextDocumentSyncOptionsSave.fromJson(Object json) =
      TextDocumentSyncOptionsSave._;

  const factory TextDocumentSyncOptionsSave.bool(bool value) =
      TextDocumentSyncOptionsSave._;

  factory TextDocumentSyncOptionsSave.saveOptions(SaveOptions value) =>
      TextDocumentSyncOptionsSave._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isSaveOptions =>
      value is SaveOptions || value is Map<String, dynamic>;

  SaveOptions? get asSaveOptions => value is SaveOptions
      ? value as SaveOptions
      : isSaveOptions
      ? SaveOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `TextDocumentSyncOptionsSave` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(SaveOptions value) saveOptions,
  }) {
    if (asSaveOptions case final v?) {
      return saveOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid TextDocumentSyncOptionsSave union value: $value',
    );
  }

  /// Matches this `TextDocumentSyncOptionsSave` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(SaveOptions value)? saveOptions,
  }) {
    if (asSaveOptions case final v?) {
      return saveOptions != null ? saveOptions(v) : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesTextDocumentSync.
extension type const ServerCapabilitiesTextDocumentSync._(Object value) {
  const factory ServerCapabilitiesTextDocumentSync.fromJson(Object json) =
      ServerCapabilitiesTextDocumentSync._;

  factory ServerCapabilitiesTextDocumentSync.textDocumentSyncOptions(
    TextDocumentSyncOptions value,
  ) => ServerCapabilitiesTextDocumentSync._(value.toJson());

  factory ServerCapabilitiesTextDocumentSync.textDocumentSyncKind(
    TextDocumentSyncKind value,
  ) => ServerCapabilitiesTextDocumentSync._(value.value);

  Object toJson() => value;

  bool get isTextDocumentSyncOptions =>
      value is TextDocumentSyncOptions || value is Map<String, dynamic>;

  TextDocumentSyncOptions? get asTextDocumentSyncOptions =>
      value is TextDocumentSyncOptions
      ? value as TextDocumentSyncOptions
      : isTextDocumentSyncOptions
      ? TextDocumentSyncOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isTextDocumentSyncKind =>
      value is TextDocumentSyncKind || value is int;

  TextDocumentSyncKind? get asTextDocumentSyncKind =>
      value is TextDocumentSyncKind
      ? value as TextDocumentSyncKind
      : isTextDocumentSyncKind
      ? TextDocumentSyncKind.decode(value as int)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesTextDocumentSync` union against all variants.
  R when<R>({
    required R Function(TextDocumentSyncOptions value) textDocumentSyncOptions,
    required R Function(TextDocumentSyncKind value) textDocumentSyncKind,
  }) {
    if (asTextDocumentSyncOptions case final v?) {
      return textDocumentSyncOptions(v);
    }
    if (asTextDocumentSyncKind case final v?) {
      return textDocumentSyncKind(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesTextDocumentSync union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesTextDocumentSync` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(TextDocumentSyncOptions value)? textDocumentSyncOptions,
    R Function(TextDocumentSyncKind value)? textDocumentSyncKind,
  }) {
    if (asTextDocumentSyncOptions case final v?) {
      return textDocumentSyncOptions != null
          ? textDocumentSyncOptions(v)
          : orElse();
    }
    if (asTextDocumentSyncKind case final v?) {
      return textDocumentSyncKind != null ? textDocumentSyncKind(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesNotebookDocumentSync.
extension type const ServerCapabilitiesNotebookDocumentSync._(Object value) {
  const factory ServerCapabilitiesNotebookDocumentSync.fromJson(Object json) =
      ServerCapabilitiesNotebookDocumentSync._;

  factory ServerCapabilitiesNotebookDocumentSync.notebookDocumentSyncOptions(
    NotebookDocumentSyncOptions value,
  ) => ServerCapabilitiesNotebookDocumentSync._(value.toJson());

  factory ServerCapabilitiesNotebookDocumentSync.notebookDocumentSyncRegistrationOptions(
    NotebookDocumentSyncRegistrationOptions value,
  ) => ServerCapabilitiesNotebookDocumentSync._(value.toJson());

  Object toJson() => value;

  bool get isNotebookDocumentSyncOptions =>
      value is NotebookDocumentSyncOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('notebookSelector') &&
          !(value as Map<String, dynamic>).containsKey('id');

  NotebookDocumentSyncOptions? get asNotebookDocumentSyncOptions =>
      value is NotebookDocumentSyncOptions
      ? value as NotebookDocumentSyncOptions
      : isNotebookDocumentSyncOptions
      ? NotebookDocumentSyncOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isNotebookDocumentSyncRegistrationOptions =>
      value is NotebookDocumentSyncRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('notebookSelector');

  NotebookDocumentSyncRegistrationOptions?
  get asNotebookDocumentSyncRegistrationOptions =>
      value is NotebookDocumentSyncRegistrationOptions
      ? value as NotebookDocumentSyncRegistrationOptions
      : isNotebookDocumentSyncRegistrationOptions
      ? NotebookDocumentSyncRegistrationOptions.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `ServerCapabilitiesNotebookDocumentSync` union against all variants.
  R when<R>({
    required R Function(NotebookDocumentSyncOptions value)
    notebookDocumentSyncOptions,
    required R Function(NotebookDocumentSyncRegistrationOptions value)
    notebookDocumentSyncRegistrationOptions,
  }) {
    if (asNotebookDocumentSyncOptions case final v?) {
      return notebookDocumentSyncOptions(v);
    }
    if (asNotebookDocumentSyncRegistrationOptions case final v?) {
      return notebookDocumentSyncRegistrationOptions(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesNotebookDocumentSync union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesNotebookDocumentSync` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(NotebookDocumentSyncOptions value)? notebookDocumentSyncOptions,
    R Function(NotebookDocumentSyncRegistrationOptions value)?
    notebookDocumentSyncRegistrationOptions,
  }) {
    if (asNotebookDocumentSyncOptions case final v?) {
      return notebookDocumentSyncOptions != null
          ? notebookDocumentSyncOptions(v)
          : orElse();
    }
    if (asNotebookDocumentSyncRegistrationOptions case final v?) {
      return notebookDocumentSyncRegistrationOptions != null
          ? notebookDocumentSyncRegistrationOptions(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesHoverProvider.
extension type const ServerCapabilitiesHoverProvider._(Object value) {
  const factory ServerCapabilitiesHoverProvider.fromJson(Object json) =
      ServerCapabilitiesHoverProvider._;

  const factory ServerCapabilitiesHoverProvider.bool(bool value) =
      ServerCapabilitiesHoverProvider._;

  factory ServerCapabilitiesHoverProvider.hoverOptions(HoverOptions value) =>
      ServerCapabilitiesHoverProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isHoverOptions =>
      value is HoverOptions || value is Map<String, dynamic>;

  HoverOptions? get asHoverOptions => value is HoverOptions
      ? value as HoverOptions
      : isHoverOptions
      ? HoverOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesHoverProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(HoverOptions value) hoverOptions,
  }) {
    if (asHoverOptions case final v?) {
      return hoverOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesHoverProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesHoverProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(HoverOptions value)? hoverOptions,
  }) {
    if (asHoverOptions case final v?) {
      return hoverOptions != null ? hoverOptions(v) : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesDeclarationProvider.
extension type const ServerCapabilitiesDeclarationProvider._(Object value) {
  const factory ServerCapabilitiesDeclarationProvider.fromJson(Object json) =
      ServerCapabilitiesDeclarationProvider._;

  const factory ServerCapabilitiesDeclarationProvider.bool(bool value) =
      ServerCapabilitiesDeclarationProvider._;

  factory ServerCapabilitiesDeclarationProvider.declarationOptions(
    DeclarationOptions value,
  ) => ServerCapabilitiesDeclarationProvider._(value.toJson());

  factory ServerCapabilitiesDeclarationProvider.declarationRegistrationOptions(
    DeclarationRegistrationOptions value,
  ) => ServerCapabilitiesDeclarationProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isDeclarationOptions =>
      value is DeclarationOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  DeclarationOptions? get asDeclarationOptions => value is DeclarationOptions
      ? value as DeclarationOptions
      : isDeclarationOptions
      ? DeclarationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isDeclarationRegistrationOptions =>
      value is DeclarationRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  DeclarationRegistrationOptions? get asDeclarationRegistrationOptions =>
      value is DeclarationRegistrationOptions
      ? value as DeclarationRegistrationOptions
      : isDeclarationRegistrationOptions
      ? DeclarationRegistrationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesDeclarationProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(DeclarationOptions value) declarationOptions,
    required R Function(DeclarationRegistrationOptions value)
    declarationRegistrationOptions,
  }) {
    if (asDeclarationOptions case final v?) {
      return declarationOptions(v);
    }
    if (asDeclarationRegistrationOptions case final v?) {
      return declarationRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesDeclarationProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesDeclarationProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(DeclarationOptions value)? declarationOptions,
    R Function(DeclarationRegistrationOptions value)?
    declarationRegistrationOptions,
  }) {
    if (asDeclarationOptions case final v?) {
      return declarationOptions != null ? declarationOptions(v) : orElse();
    }
    if (asDeclarationRegistrationOptions case final v?) {
      return declarationRegistrationOptions != null
          ? declarationRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesDefinitionProvider.
extension type const ServerCapabilitiesDefinitionProvider._(Object value) {
  const factory ServerCapabilitiesDefinitionProvider.fromJson(Object json) =
      ServerCapabilitiesDefinitionProvider._;

  const factory ServerCapabilitiesDefinitionProvider.bool(bool value) =
      ServerCapabilitiesDefinitionProvider._;

  factory ServerCapabilitiesDefinitionProvider.definitionOptions(
    DefinitionOptions value,
  ) => ServerCapabilitiesDefinitionProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isDefinitionOptions =>
      value is DefinitionOptions || value is Map<String, dynamic>;

  DefinitionOptions? get asDefinitionOptions => value is DefinitionOptions
      ? value as DefinitionOptions
      : isDefinitionOptions
      ? DefinitionOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesDefinitionProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(DefinitionOptions value) definitionOptions,
  }) {
    if (asDefinitionOptions case final v?) {
      return definitionOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesDefinitionProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesDefinitionProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(DefinitionOptions value)? definitionOptions,
  }) {
    if (asDefinitionOptions case final v?) {
      return definitionOptions != null ? definitionOptions(v) : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesTypeDefinitionProvider.
extension type const ServerCapabilitiesTypeDefinitionProvider._(Object value) {
  const factory ServerCapabilitiesTypeDefinitionProvider.fromJson(Object json) =
      ServerCapabilitiesTypeDefinitionProvider._;

  const factory ServerCapabilitiesTypeDefinitionProvider.bool(bool value) =
      ServerCapabilitiesTypeDefinitionProvider._;

  factory ServerCapabilitiesTypeDefinitionProvider.typeDefinitionOptions(
    TypeDefinitionOptions value,
  ) => ServerCapabilitiesTypeDefinitionProvider._(value.toJson());

  factory ServerCapabilitiesTypeDefinitionProvider.typeDefinitionRegistrationOptions(
    TypeDefinitionRegistrationOptions value,
  ) => ServerCapabilitiesTypeDefinitionProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isTypeDefinitionOptions =>
      value is TypeDefinitionOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  TypeDefinitionOptions? get asTypeDefinitionOptions =>
      value is TypeDefinitionOptions
      ? value as TypeDefinitionOptions
      : isTypeDefinitionOptions
      ? TypeDefinitionOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isTypeDefinitionRegistrationOptions =>
      value is TypeDefinitionRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  TypeDefinitionRegistrationOptions? get asTypeDefinitionRegistrationOptions =>
      value is TypeDefinitionRegistrationOptions
      ? value as TypeDefinitionRegistrationOptions
      : isTypeDefinitionRegistrationOptions
      ? TypeDefinitionRegistrationOptions.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `ServerCapabilitiesTypeDefinitionProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(TypeDefinitionOptions value) typeDefinitionOptions,
    required R Function(TypeDefinitionRegistrationOptions value)
    typeDefinitionRegistrationOptions,
  }) {
    if (asTypeDefinitionOptions case final v?) {
      return typeDefinitionOptions(v);
    }
    if (asTypeDefinitionRegistrationOptions case final v?) {
      return typeDefinitionRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesTypeDefinitionProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesTypeDefinitionProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(TypeDefinitionOptions value)? typeDefinitionOptions,
    R Function(TypeDefinitionRegistrationOptions value)?
    typeDefinitionRegistrationOptions,
  }) {
    if (asTypeDefinitionOptions case final v?) {
      return typeDefinitionOptions != null
          ? typeDefinitionOptions(v)
          : orElse();
    }
    if (asTypeDefinitionRegistrationOptions case final v?) {
      return typeDefinitionRegistrationOptions != null
          ? typeDefinitionRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesImplementationProvider.
extension type const ServerCapabilitiesImplementationProvider._(Object value) {
  const factory ServerCapabilitiesImplementationProvider.fromJson(Object json) =
      ServerCapabilitiesImplementationProvider._;

  const factory ServerCapabilitiesImplementationProvider.bool(bool value) =
      ServerCapabilitiesImplementationProvider._;

  factory ServerCapabilitiesImplementationProvider.implementationOptions(
    ImplementationOptions value,
  ) => ServerCapabilitiesImplementationProvider._(value.toJson());

  factory ServerCapabilitiesImplementationProvider.implementationRegistrationOptions(
    ImplementationRegistrationOptions value,
  ) => ServerCapabilitiesImplementationProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isImplementationOptions =>
      value is ImplementationOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  ImplementationOptions? get asImplementationOptions =>
      value is ImplementationOptions
      ? value as ImplementationOptions
      : isImplementationOptions
      ? ImplementationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isImplementationRegistrationOptions =>
      value is ImplementationRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  ImplementationRegistrationOptions? get asImplementationRegistrationOptions =>
      value is ImplementationRegistrationOptions
      ? value as ImplementationRegistrationOptions
      : isImplementationRegistrationOptions
      ? ImplementationRegistrationOptions.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `ServerCapabilitiesImplementationProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(ImplementationOptions value) implementationOptions,
    required R Function(ImplementationRegistrationOptions value)
    implementationRegistrationOptions,
  }) {
    if (asImplementationOptions case final v?) {
      return implementationOptions(v);
    }
    if (asImplementationRegistrationOptions case final v?) {
      return implementationRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesImplementationProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesImplementationProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(ImplementationOptions value)? implementationOptions,
    R Function(ImplementationRegistrationOptions value)?
    implementationRegistrationOptions,
  }) {
    if (asImplementationOptions case final v?) {
      return implementationOptions != null
          ? implementationOptions(v)
          : orElse();
    }
    if (asImplementationRegistrationOptions case final v?) {
      return implementationRegistrationOptions != null
          ? implementationRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesReferencesProvider.
extension type const ServerCapabilitiesReferencesProvider._(Object value) {
  const factory ServerCapabilitiesReferencesProvider.fromJson(Object json) =
      ServerCapabilitiesReferencesProvider._;

  const factory ServerCapabilitiesReferencesProvider.bool(bool value) =
      ServerCapabilitiesReferencesProvider._;

  factory ServerCapabilitiesReferencesProvider.referenceOptions(
    ReferenceOptions value,
  ) => ServerCapabilitiesReferencesProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isReferenceOptions =>
      value is ReferenceOptions || value is Map<String, dynamic>;

  ReferenceOptions? get asReferenceOptions => value is ReferenceOptions
      ? value as ReferenceOptions
      : isReferenceOptions
      ? ReferenceOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesReferencesProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(ReferenceOptions value) referenceOptions,
  }) {
    if (asReferenceOptions case final v?) {
      return referenceOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesReferencesProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesReferencesProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(ReferenceOptions value)? referenceOptions,
  }) {
    if (asReferenceOptions case final v?) {
      return referenceOptions != null ? referenceOptions(v) : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesDocumentHighlightProvider.
extension type const ServerCapabilitiesDocumentHighlightProvider._(
  Object value
) {
  const factory ServerCapabilitiesDocumentHighlightProvider.fromJson(
    Object json,
  ) = ServerCapabilitiesDocumentHighlightProvider._;

  const factory ServerCapabilitiesDocumentHighlightProvider.bool(bool value) =
      ServerCapabilitiesDocumentHighlightProvider._;

  factory ServerCapabilitiesDocumentHighlightProvider.documentHighlightOptions(
    DocumentHighlightOptions value,
  ) => ServerCapabilitiesDocumentHighlightProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isDocumentHighlightOptions =>
      value is DocumentHighlightOptions || value is Map<String, dynamic>;

  DocumentHighlightOptions? get asDocumentHighlightOptions =>
      value is DocumentHighlightOptions
      ? value as DocumentHighlightOptions
      : isDocumentHighlightOptions
      ? DocumentHighlightOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesDocumentHighlightProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(DocumentHighlightOptions value)
    documentHighlightOptions,
  }) {
    if (asDocumentHighlightOptions case final v?) {
      return documentHighlightOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesDocumentHighlightProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesDocumentHighlightProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(DocumentHighlightOptions value)? documentHighlightOptions,
  }) {
    if (asDocumentHighlightOptions case final v?) {
      return documentHighlightOptions != null
          ? documentHighlightOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesDocumentSymbolProvider.
extension type const ServerCapabilitiesDocumentSymbolProvider._(Object value) {
  const factory ServerCapabilitiesDocumentSymbolProvider.fromJson(Object json) =
      ServerCapabilitiesDocumentSymbolProvider._;

  const factory ServerCapabilitiesDocumentSymbolProvider.bool(bool value) =
      ServerCapabilitiesDocumentSymbolProvider._;

  factory ServerCapabilitiesDocumentSymbolProvider.documentSymbolOptions(
    DocumentSymbolOptions value,
  ) => ServerCapabilitiesDocumentSymbolProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isDocumentSymbolOptions =>
      value is DocumentSymbolOptions || value is Map<String, dynamic>;

  DocumentSymbolOptions? get asDocumentSymbolOptions =>
      value is DocumentSymbolOptions
      ? value as DocumentSymbolOptions
      : isDocumentSymbolOptions
      ? DocumentSymbolOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesDocumentSymbolProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(DocumentSymbolOptions value) documentSymbolOptions,
  }) {
    if (asDocumentSymbolOptions case final v?) {
      return documentSymbolOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesDocumentSymbolProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesDocumentSymbolProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(DocumentSymbolOptions value)? documentSymbolOptions,
  }) {
    if (asDocumentSymbolOptions case final v?) {
      return documentSymbolOptions != null
          ? documentSymbolOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesCodeActionProvider.
extension type const ServerCapabilitiesCodeActionProvider._(Object value) {
  const factory ServerCapabilitiesCodeActionProvider.fromJson(Object json) =
      ServerCapabilitiesCodeActionProvider._;

  const factory ServerCapabilitiesCodeActionProvider.bool(bool value) =
      ServerCapabilitiesCodeActionProvider._;

  factory ServerCapabilitiesCodeActionProvider.codeActionOptions(
    CodeActionOptions value,
  ) => ServerCapabilitiesCodeActionProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isCodeActionOptions =>
      value is CodeActionOptions || value is Map<String, dynamic>;

  CodeActionOptions? get asCodeActionOptions => value is CodeActionOptions
      ? value as CodeActionOptions
      : isCodeActionOptions
      ? CodeActionOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesCodeActionProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(CodeActionOptions value) codeActionOptions,
  }) {
    if (asCodeActionOptions case final v?) {
      return codeActionOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesCodeActionProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesCodeActionProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(CodeActionOptions value)? codeActionOptions,
  }) {
    if (asCodeActionOptions case final v?) {
      return codeActionOptions != null ? codeActionOptions(v) : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesColorProvider.
extension type const ServerCapabilitiesColorProvider._(Object value) {
  const factory ServerCapabilitiesColorProvider.fromJson(Object json) =
      ServerCapabilitiesColorProvider._;

  const factory ServerCapabilitiesColorProvider.bool(bool value) =
      ServerCapabilitiesColorProvider._;

  factory ServerCapabilitiesColorProvider.documentColorOptions(
    DocumentColorOptions value,
  ) => ServerCapabilitiesColorProvider._(value.toJson());

  factory ServerCapabilitiesColorProvider.documentColorRegistrationOptions(
    DocumentColorRegistrationOptions value,
  ) => ServerCapabilitiesColorProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isDocumentColorOptions =>
      value is DocumentColorOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  DocumentColorOptions? get asDocumentColorOptions =>
      value is DocumentColorOptions
      ? value as DocumentColorOptions
      : isDocumentColorOptions
      ? DocumentColorOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isDocumentColorRegistrationOptions =>
      value is DocumentColorRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  DocumentColorRegistrationOptions? get asDocumentColorRegistrationOptions =>
      value is DocumentColorRegistrationOptions
      ? value as DocumentColorRegistrationOptions
      : isDocumentColorRegistrationOptions
      ? DocumentColorRegistrationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesColorProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(DocumentColorOptions value) documentColorOptions,
    required R Function(DocumentColorRegistrationOptions value)
    documentColorRegistrationOptions,
  }) {
    if (asDocumentColorOptions case final v?) {
      return documentColorOptions(v);
    }
    if (asDocumentColorRegistrationOptions case final v?) {
      return documentColorRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesColorProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesColorProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(DocumentColorOptions value)? documentColorOptions,
    R Function(DocumentColorRegistrationOptions value)?
    documentColorRegistrationOptions,
  }) {
    if (asDocumentColorOptions case final v?) {
      return documentColorOptions != null ? documentColorOptions(v) : orElse();
    }
    if (asDocumentColorRegistrationOptions case final v?) {
      return documentColorRegistrationOptions != null
          ? documentColorRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesWorkspaceSymbolProvider.
extension type const ServerCapabilitiesWorkspaceSymbolProvider._(Object value) {
  const factory ServerCapabilitiesWorkspaceSymbolProvider.fromJson(
    Object json,
  ) = ServerCapabilitiesWorkspaceSymbolProvider._;

  const factory ServerCapabilitiesWorkspaceSymbolProvider.bool(bool value) =
      ServerCapabilitiesWorkspaceSymbolProvider._;

  factory ServerCapabilitiesWorkspaceSymbolProvider.workspaceSymbolOptions(
    WorkspaceSymbolOptions value,
  ) => ServerCapabilitiesWorkspaceSymbolProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isWorkspaceSymbolOptions =>
      value is WorkspaceSymbolOptions || value is Map<String, dynamic>;

  WorkspaceSymbolOptions? get asWorkspaceSymbolOptions =>
      value is WorkspaceSymbolOptions
      ? value as WorkspaceSymbolOptions
      : isWorkspaceSymbolOptions
      ? WorkspaceSymbolOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesWorkspaceSymbolProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(WorkspaceSymbolOptions value) workspaceSymbolOptions,
  }) {
    if (asWorkspaceSymbolOptions case final v?) {
      return workspaceSymbolOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesWorkspaceSymbolProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesWorkspaceSymbolProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(WorkspaceSymbolOptions value)? workspaceSymbolOptions,
  }) {
    if (asWorkspaceSymbolOptions case final v?) {
      return workspaceSymbolOptions != null
          ? workspaceSymbolOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesDocumentFormattingProvider.
extension type const ServerCapabilitiesDocumentFormattingProvider._(
  Object value
) {
  const factory ServerCapabilitiesDocumentFormattingProvider.fromJson(
    Object json,
  ) = ServerCapabilitiesDocumentFormattingProvider._;

  const factory ServerCapabilitiesDocumentFormattingProvider.bool(bool value) =
      ServerCapabilitiesDocumentFormattingProvider._;

  factory ServerCapabilitiesDocumentFormattingProvider.documentFormattingOptions(
    DocumentFormattingOptions value,
  ) => ServerCapabilitiesDocumentFormattingProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isDocumentFormattingOptions =>
      value is DocumentFormattingOptions || value is Map<String, dynamic>;

  DocumentFormattingOptions? get asDocumentFormattingOptions =>
      value is DocumentFormattingOptions
      ? value as DocumentFormattingOptions
      : isDocumentFormattingOptions
      ? DocumentFormattingOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesDocumentFormattingProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(DocumentFormattingOptions value)
    documentFormattingOptions,
  }) {
    if (asDocumentFormattingOptions case final v?) {
      return documentFormattingOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesDocumentFormattingProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesDocumentFormattingProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(DocumentFormattingOptions value)? documentFormattingOptions,
  }) {
    if (asDocumentFormattingOptions case final v?) {
      return documentFormattingOptions != null
          ? documentFormattingOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesDocumentRangeFormattingProvider.
extension type const ServerCapabilitiesDocumentRangeFormattingProvider._(
  Object value
) {
  const factory ServerCapabilitiesDocumentRangeFormattingProvider.fromJson(
    Object json,
  ) = ServerCapabilitiesDocumentRangeFormattingProvider._;

  const factory ServerCapabilitiesDocumentRangeFormattingProvider.bool(
    bool value,
  ) = ServerCapabilitiesDocumentRangeFormattingProvider._;

  factory ServerCapabilitiesDocumentRangeFormattingProvider.documentRangeFormattingOptions(
    DocumentRangeFormattingOptions value,
  ) => ServerCapabilitiesDocumentRangeFormattingProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isDocumentRangeFormattingOptions =>
      value is DocumentRangeFormattingOptions || value is Map<String, dynamic>;

  DocumentRangeFormattingOptions? get asDocumentRangeFormattingOptions =>
      value is DocumentRangeFormattingOptions
      ? value as DocumentRangeFormattingOptions
      : isDocumentRangeFormattingOptions
      ? DocumentRangeFormattingOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesDocumentRangeFormattingProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(DocumentRangeFormattingOptions value)
    documentRangeFormattingOptions,
  }) {
    if (asDocumentRangeFormattingOptions case final v?) {
      return documentRangeFormattingOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesDocumentRangeFormattingProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesDocumentRangeFormattingProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(DocumentRangeFormattingOptions value)?
    documentRangeFormattingOptions,
  }) {
    if (asDocumentRangeFormattingOptions case final v?) {
      return documentRangeFormattingOptions != null
          ? documentRangeFormattingOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesRenameProvider.
extension type const ServerCapabilitiesRenameProvider._(Object value) {
  const factory ServerCapabilitiesRenameProvider.fromJson(Object json) =
      ServerCapabilitiesRenameProvider._;

  const factory ServerCapabilitiesRenameProvider.bool(bool value) =
      ServerCapabilitiesRenameProvider._;

  factory ServerCapabilitiesRenameProvider.renameOptions(RenameOptions value) =>
      ServerCapabilitiesRenameProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isRenameOptions =>
      value is RenameOptions || value is Map<String, dynamic>;

  RenameOptions? get asRenameOptions => value is RenameOptions
      ? value as RenameOptions
      : isRenameOptions
      ? RenameOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesRenameProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(RenameOptions value) renameOptions,
  }) {
    if (asRenameOptions case final v?) {
      return renameOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesRenameProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesRenameProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(RenameOptions value)? renameOptions,
  }) {
    if (asRenameOptions case final v?) {
      return renameOptions != null ? renameOptions(v) : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesFoldingRangeProvider.
extension type const ServerCapabilitiesFoldingRangeProvider._(Object value) {
  const factory ServerCapabilitiesFoldingRangeProvider.fromJson(Object json) =
      ServerCapabilitiesFoldingRangeProvider._;

  const factory ServerCapabilitiesFoldingRangeProvider.bool(bool value) =
      ServerCapabilitiesFoldingRangeProvider._;

  factory ServerCapabilitiesFoldingRangeProvider.foldingRangeOptions(
    FoldingRangeOptions value,
  ) => ServerCapabilitiesFoldingRangeProvider._(value.toJson());

  factory ServerCapabilitiesFoldingRangeProvider.foldingRangeRegistrationOptions(
    FoldingRangeRegistrationOptions value,
  ) => ServerCapabilitiesFoldingRangeProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isFoldingRangeOptions =>
      value is FoldingRangeOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  FoldingRangeOptions? get asFoldingRangeOptions => value is FoldingRangeOptions
      ? value as FoldingRangeOptions
      : isFoldingRangeOptions
      ? FoldingRangeOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isFoldingRangeRegistrationOptions =>
      value is FoldingRangeRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  FoldingRangeRegistrationOptions? get asFoldingRangeRegistrationOptions =>
      value is FoldingRangeRegistrationOptions
      ? value as FoldingRangeRegistrationOptions
      : isFoldingRangeRegistrationOptions
      ? FoldingRangeRegistrationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesFoldingRangeProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(FoldingRangeOptions value) foldingRangeOptions,
    required R Function(FoldingRangeRegistrationOptions value)
    foldingRangeRegistrationOptions,
  }) {
    if (asFoldingRangeOptions case final v?) {
      return foldingRangeOptions(v);
    }
    if (asFoldingRangeRegistrationOptions case final v?) {
      return foldingRangeRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesFoldingRangeProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesFoldingRangeProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(FoldingRangeOptions value)? foldingRangeOptions,
    R Function(FoldingRangeRegistrationOptions value)?
    foldingRangeRegistrationOptions,
  }) {
    if (asFoldingRangeOptions case final v?) {
      return foldingRangeOptions != null ? foldingRangeOptions(v) : orElse();
    }
    if (asFoldingRangeRegistrationOptions case final v?) {
      return foldingRangeRegistrationOptions != null
          ? foldingRangeRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesSelectionRangeProvider.
extension type const ServerCapabilitiesSelectionRangeProvider._(Object value) {
  const factory ServerCapabilitiesSelectionRangeProvider.fromJson(Object json) =
      ServerCapabilitiesSelectionRangeProvider._;

  const factory ServerCapabilitiesSelectionRangeProvider.bool(bool value) =
      ServerCapabilitiesSelectionRangeProvider._;

  factory ServerCapabilitiesSelectionRangeProvider.selectionRangeOptions(
    SelectionRangeOptions value,
  ) => ServerCapabilitiesSelectionRangeProvider._(value.toJson());

  factory ServerCapabilitiesSelectionRangeProvider.selectionRangeRegistrationOptions(
    SelectionRangeRegistrationOptions value,
  ) => ServerCapabilitiesSelectionRangeProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isSelectionRangeOptions =>
      value is SelectionRangeOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  SelectionRangeOptions? get asSelectionRangeOptions =>
      value is SelectionRangeOptions
      ? value as SelectionRangeOptions
      : isSelectionRangeOptions
      ? SelectionRangeOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isSelectionRangeRegistrationOptions =>
      value is SelectionRangeRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  SelectionRangeRegistrationOptions? get asSelectionRangeRegistrationOptions =>
      value is SelectionRangeRegistrationOptions
      ? value as SelectionRangeRegistrationOptions
      : isSelectionRangeRegistrationOptions
      ? SelectionRangeRegistrationOptions.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `ServerCapabilitiesSelectionRangeProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(SelectionRangeOptions value) selectionRangeOptions,
    required R Function(SelectionRangeRegistrationOptions value)
    selectionRangeRegistrationOptions,
  }) {
    if (asSelectionRangeOptions case final v?) {
      return selectionRangeOptions(v);
    }
    if (asSelectionRangeRegistrationOptions case final v?) {
      return selectionRangeRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesSelectionRangeProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesSelectionRangeProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(SelectionRangeOptions value)? selectionRangeOptions,
    R Function(SelectionRangeRegistrationOptions value)?
    selectionRangeRegistrationOptions,
  }) {
    if (asSelectionRangeOptions case final v?) {
      return selectionRangeOptions != null
          ? selectionRangeOptions(v)
          : orElse();
    }
    if (asSelectionRangeRegistrationOptions case final v?) {
      return selectionRangeRegistrationOptions != null
          ? selectionRangeRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesCallHierarchyProvider.
extension type const ServerCapabilitiesCallHierarchyProvider._(Object value) {
  const factory ServerCapabilitiesCallHierarchyProvider.fromJson(Object json) =
      ServerCapabilitiesCallHierarchyProvider._;

  const factory ServerCapabilitiesCallHierarchyProvider.bool(bool value) =
      ServerCapabilitiesCallHierarchyProvider._;

  factory ServerCapabilitiesCallHierarchyProvider.callHierarchyOptions(
    CallHierarchyOptions value,
  ) => ServerCapabilitiesCallHierarchyProvider._(value.toJson());

  factory ServerCapabilitiesCallHierarchyProvider.callHierarchyRegistrationOptions(
    CallHierarchyRegistrationOptions value,
  ) => ServerCapabilitiesCallHierarchyProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isCallHierarchyOptions =>
      value is CallHierarchyOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  CallHierarchyOptions? get asCallHierarchyOptions =>
      value is CallHierarchyOptions
      ? value as CallHierarchyOptions
      : isCallHierarchyOptions
      ? CallHierarchyOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isCallHierarchyRegistrationOptions =>
      value is CallHierarchyRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  CallHierarchyRegistrationOptions? get asCallHierarchyRegistrationOptions =>
      value is CallHierarchyRegistrationOptions
      ? value as CallHierarchyRegistrationOptions
      : isCallHierarchyRegistrationOptions
      ? CallHierarchyRegistrationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesCallHierarchyProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(CallHierarchyOptions value) callHierarchyOptions,
    required R Function(CallHierarchyRegistrationOptions value)
    callHierarchyRegistrationOptions,
  }) {
    if (asCallHierarchyOptions case final v?) {
      return callHierarchyOptions(v);
    }
    if (asCallHierarchyRegistrationOptions case final v?) {
      return callHierarchyRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesCallHierarchyProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesCallHierarchyProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(CallHierarchyOptions value)? callHierarchyOptions,
    R Function(CallHierarchyRegistrationOptions value)?
    callHierarchyRegistrationOptions,
  }) {
    if (asCallHierarchyOptions case final v?) {
      return callHierarchyOptions != null ? callHierarchyOptions(v) : orElse();
    }
    if (asCallHierarchyRegistrationOptions case final v?) {
      return callHierarchyRegistrationOptions != null
          ? callHierarchyRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesLinkedEditingRangeProvider.
extension type const ServerCapabilitiesLinkedEditingRangeProvider._(
  Object value
) {
  const factory ServerCapabilitiesLinkedEditingRangeProvider.fromJson(
    Object json,
  ) = ServerCapabilitiesLinkedEditingRangeProvider._;

  const factory ServerCapabilitiesLinkedEditingRangeProvider.bool(bool value) =
      ServerCapabilitiesLinkedEditingRangeProvider._;

  factory ServerCapabilitiesLinkedEditingRangeProvider.linkedEditingRangeOptions(
    LinkedEditingRangeOptions value,
  ) => ServerCapabilitiesLinkedEditingRangeProvider._(value.toJson());

  factory ServerCapabilitiesLinkedEditingRangeProvider.linkedEditingRangeRegistrationOptions(
    LinkedEditingRangeRegistrationOptions value,
  ) => ServerCapabilitiesLinkedEditingRangeProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isLinkedEditingRangeOptions =>
      value is LinkedEditingRangeOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  LinkedEditingRangeOptions? get asLinkedEditingRangeOptions =>
      value is LinkedEditingRangeOptions
      ? value as LinkedEditingRangeOptions
      : isLinkedEditingRangeOptions
      ? LinkedEditingRangeOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isLinkedEditingRangeRegistrationOptions =>
      value is LinkedEditingRangeRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  LinkedEditingRangeRegistrationOptions?
  get asLinkedEditingRangeRegistrationOptions =>
      value is LinkedEditingRangeRegistrationOptions
      ? value as LinkedEditingRangeRegistrationOptions
      : isLinkedEditingRangeRegistrationOptions
      ? LinkedEditingRangeRegistrationOptions.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `ServerCapabilitiesLinkedEditingRangeProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(LinkedEditingRangeOptions value)
    linkedEditingRangeOptions,
    required R Function(LinkedEditingRangeRegistrationOptions value)
    linkedEditingRangeRegistrationOptions,
  }) {
    if (asLinkedEditingRangeOptions case final v?) {
      return linkedEditingRangeOptions(v);
    }
    if (asLinkedEditingRangeRegistrationOptions case final v?) {
      return linkedEditingRangeRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesLinkedEditingRangeProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesLinkedEditingRangeProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(LinkedEditingRangeOptions value)? linkedEditingRangeOptions,
    R Function(LinkedEditingRangeRegistrationOptions value)?
    linkedEditingRangeRegistrationOptions,
  }) {
    if (asLinkedEditingRangeOptions case final v?) {
      return linkedEditingRangeOptions != null
          ? linkedEditingRangeOptions(v)
          : orElse();
    }
    if (asLinkedEditingRangeRegistrationOptions case final v?) {
      return linkedEditingRangeRegistrationOptions != null
          ? linkedEditingRangeRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesSemanticTokensProvider.
extension type const ServerCapabilitiesSemanticTokensProvider._(Object value) {
  const factory ServerCapabilitiesSemanticTokensProvider.fromJson(Object json) =
      ServerCapabilitiesSemanticTokensProvider._;

  factory ServerCapabilitiesSemanticTokensProvider.semanticTokensOptions(
    SemanticTokensOptions value,
  ) => ServerCapabilitiesSemanticTokensProvider._(value.toJson());

  factory ServerCapabilitiesSemanticTokensProvider.semanticTokensRegistrationOptions(
    SemanticTokensRegistrationOptions value,
  ) => ServerCapabilitiesSemanticTokensProvider._(value.toJson());

  Object toJson() => value;

  bool get isSemanticTokensOptions =>
      value is SemanticTokensOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('legend') &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  SemanticTokensOptions? get asSemanticTokensOptions =>
      value is SemanticTokensOptions
      ? value as SemanticTokensOptions
      : isSemanticTokensOptions
      ? SemanticTokensOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isSemanticTokensRegistrationOptions =>
      value is SemanticTokensRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  SemanticTokensRegistrationOptions? get asSemanticTokensRegistrationOptions =>
      value is SemanticTokensRegistrationOptions
      ? value as SemanticTokensRegistrationOptions
      : isSemanticTokensRegistrationOptions
      ? SemanticTokensRegistrationOptions.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `ServerCapabilitiesSemanticTokensProvider` union against all variants.
  R when<R>({
    required R Function(SemanticTokensOptions value) semanticTokensOptions,
    required R Function(SemanticTokensRegistrationOptions value)
    semanticTokensRegistrationOptions,
  }) {
    if (asSemanticTokensOptions case final v?) {
      return semanticTokensOptions(v);
    }
    if (asSemanticTokensRegistrationOptions case final v?) {
      return semanticTokensRegistrationOptions(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesSemanticTokensProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesSemanticTokensProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(SemanticTokensOptions value)? semanticTokensOptions,
    R Function(SemanticTokensRegistrationOptions value)?
    semanticTokensRegistrationOptions,
  }) {
    if (asSemanticTokensOptions case final v?) {
      return semanticTokensOptions != null
          ? semanticTokensOptions(v)
          : orElse();
    }
    if (asSemanticTokensRegistrationOptions case final v?) {
      return semanticTokensRegistrationOptions != null
          ? semanticTokensRegistrationOptions(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesMonikerProvider.
extension type const ServerCapabilitiesMonikerProvider._(Object value) {
  const factory ServerCapabilitiesMonikerProvider.fromJson(Object json) =
      ServerCapabilitiesMonikerProvider._;

  const factory ServerCapabilitiesMonikerProvider.bool(bool value) =
      ServerCapabilitiesMonikerProvider._;

  factory ServerCapabilitiesMonikerProvider.monikerOptions(
    MonikerOptions value,
  ) => ServerCapabilitiesMonikerProvider._(value.toJson());

  factory ServerCapabilitiesMonikerProvider.monikerRegistrationOptions(
    MonikerRegistrationOptions value,
  ) => ServerCapabilitiesMonikerProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isMonikerOptions =>
      value is MonikerOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  MonikerOptions? get asMonikerOptions => value is MonikerOptions
      ? value as MonikerOptions
      : isMonikerOptions
      ? MonikerOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isMonikerRegistrationOptions =>
      value is MonikerRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  MonikerRegistrationOptions? get asMonikerRegistrationOptions =>
      value is MonikerRegistrationOptions
      ? value as MonikerRegistrationOptions
      : isMonikerRegistrationOptions
      ? MonikerRegistrationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesMonikerProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(MonikerOptions value) monikerOptions,
    required R Function(MonikerRegistrationOptions value)
    monikerRegistrationOptions,
  }) {
    if (asMonikerOptions case final v?) {
      return monikerOptions(v);
    }
    if (asMonikerRegistrationOptions case final v?) {
      return monikerRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesMonikerProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesMonikerProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(MonikerOptions value)? monikerOptions,
    R Function(MonikerRegistrationOptions value)? monikerRegistrationOptions,
  }) {
    if (asMonikerOptions case final v?) {
      return monikerOptions != null ? monikerOptions(v) : orElse();
    }
    if (asMonikerRegistrationOptions case final v?) {
      return monikerRegistrationOptions != null
          ? monikerRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesTypeHierarchyProvider.
extension type const ServerCapabilitiesTypeHierarchyProvider._(Object value) {
  const factory ServerCapabilitiesTypeHierarchyProvider.fromJson(Object json) =
      ServerCapabilitiesTypeHierarchyProvider._;

  const factory ServerCapabilitiesTypeHierarchyProvider.bool(bool value) =
      ServerCapabilitiesTypeHierarchyProvider._;

  factory ServerCapabilitiesTypeHierarchyProvider.typeHierarchyOptions(
    TypeHierarchyOptions value,
  ) => ServerCapabilitiesTypeHierarchyProvider._(value.toJson());

  factory ServerCapabilitiesTypeHierarchyProvider.typeHierarchyRegistrationOptions(
    TypeHierarchyRegistrationOptions value,
  ) => ServerCapabilitiesTypeHierarchyProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isTypeHierarchyOptions =>
      value is TypeHierarchyOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  TypeHierarchyOptions? get asTypeHierarchyOptions =>
      value is TypeHierarchyOptions
      ? value as TypeHierarchyOptions
      : isTypeHierarchyOptions
      ? TypeHierarchyOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isTypeHierarchyRegistrationOptions =>
      value is TypeHierarchyRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  TypeHierarchyRegistrationOptions? get asTypeHierarchyRegistrationOptions =>
      value is TypeHierarchyRegistrationOptions
      ? value as TypeHierarchyRegistrationOptions
      : isTypeHierarchyRegistrationOptions
      ? TypeHierarchyRegistrationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesTypeHierarchyProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(TypeHierarchyOptions value) typeHierarchyOptions,
    required R Function(TypeHierarchyRegistrationOptions value)
    typeHierarchyRegistrationOptions,
  }) {
    if (asTypeHierarchyOptions case final v?) {
      return typeHierarchyOptions(v);
    }
    if (asTypeHierarchyRegistrationOptions case final v?) {
      return typeHierarchyRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesTypeHierarchyProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesTypeHierarchyProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(TypeHierarchyOptions value)? typeHierarchyOptions,
    R Function(TypeHierarchyRegistrationOptions value)?
    typeHierarchyRegistrationOptions,
  }) {
    if (asTypeHierarchyOptions case final v?) {
      return typeHierarchyOptions != null ? typeHierarchyOptions(v) : orElse();
    }
    if (asTypeHierarchyRegistrationOptions case final v?) {
      return typeHierarchyRegistrationOptions != null
          ? typeHierarchyRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesInlineValueProvider.
extension type const ServerCapabilitiesInlineValueProvider._(Object value) {
  const factory ServerCapabilitiesInlineValueProvider.fromJson(Object json) =
      ServerCapabilitiesInlineValueProvider._;

  const factory ServerCapabilitiesInlineValueProvider.bool(bool value) =
      ServerCapabilitiesInlineValueProvider._;

  factory ServerCapabilitiesInlineValueProvider.inlineValueOptions(
    InlineValueOptions value,
  ) => ServerCapabilitiesInlineValueProvider._(value.toJson());

  factory ServerCapabilitiesInlineValueProvider.inlineValueRegistrationOptions(
    InlineValueRegistrationOptions value,
  ) => ServerCapabilitiesInlineValueProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isInlineValueOptions =>
      value is InlineValueOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  InlineValueOptions? get asInlineValueOptions => value is InlineValueOptions
      ? value as InlineValueOptions
      : isInlineValueOptions
      ? InlineValueOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isInlineValueRegistrationOptions =>
      value is InlineValueRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  InlineValueRegistrationOptions? get asInlineValueRegistrationOptions =>
      value is InlineValueRegistrationOptions
      ? value as InlineValueRegistrationOptions
      : isInlineValueRegistrationOptions
      ? InlineValueRegistrationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesInlineValueProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(InlineValueOptions value) inlineValueOptions,
    required R Function(InlineValueRegistrationOptions value)
    inlineValueRegistrationOptions,
  }) {
    if (asInlineValueOptions case final v?) {
      return inlineValueOptions(v);
    }
    if (asInlineValueRegistrationOptions case final v?) {
      return inlineValueRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesInlineValueProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesInlineValueProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(InlineValueOptions value)? inlineValueOptions,
    R Function(InlineValueRegistrationOptions value)?
    inlineValueRegistrationOptions,
  }) {
    if (asInlineValueOptions case final v?) {
      return inlineValueOptions != null ? inlineValueOptions(v) : orElse();
    }
    if (asInlineValueRegistrationOptions case final v?) {
      return inlineValueRegistrationOptions != null
          ? inlineValueRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesInlayHintProvider.
extension type const ServerCapabilitiesInlayHintProvider._(Object value) {
  const factory ServerCapabilitiesInlayHintProvider.fromJson(Object json) =
      ServerCapabilitiesInlayHintProvider._;

  const factory ServerCapabilitiesInlayHintProvider.bool(bool value) =
      ServerCapabilitiesInlayHintProvider._;

  factory ServerCapabilitiesInlayHintProvider.inlayHintOptions(
    InlayHintOptions value,
  ) => ServerCapabilitiesInlayHintProvider._(value.toJson());

  factory ServerCapabilitiesInlayHintProvider.inlayHintRegistrationOptions(
    InlayHintRegistrationOptions value,
  ) => ServerCapabilitiesInlayHintProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isInlayHintOptions =>
      value is InlayHintOptions ||
      value is Map<String, dynamic> &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  InlayHintOptions? get asInlayHintOptions => value is InlayHintOptions
      ? value as InlayHintOptions
      : isInlayHintOptions
      ? InlayHintOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isInlayHintRegistrationOptions =>
      value is InlayHintRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  InlayHintRegistrationOptions? get asInlayHintRegistrationOptions =>
      value is InlayHintRegistrationOptions
      ? value as InlayHintRegistrationOptions
      : isInlayHintRegistrationOptions
      ? InlayHintRegistrationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesInlayHintProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(InlayHintOptions value) inlayHintOptions,
    required R Function(InlayHintRegistrationOptions value)
    inlayHintRegistrationOptions,
  }) {
    if (asInlayHintOptions case final v?) {
      return inlayHintOptions(v);
    }
    if (asInlayHintRegistrationOptions case final v?) {
      return inlayHintRegistrationOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesInlayHintProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesInlayHintProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(InlayHintOptions value)? inlayHintOptions,
    R Function(InlayHintRegistrationOptions value)?
    inlayHintRegistrationOptions,
  }) {
    if (asInlayHintOptions case final v?) {
      return inlayHintOptions != null ? inlayHintOptions(v) : orElse();
    }
    if (asInlayHintRegistrationOptions case final v?) {
      return inlayHintRegistrationOptions != null
          ? inlayHintRegistrationOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesDiagnosticProvider.
extension type const ServerCapabilitiesDiagnosticProvider._(Object value) {
  const factory ServerCapabilitiesDiagnosticProvider.fromJson(Object json) =
      ServerCapabilitiesDiagnosticProvider._;

  factory ServerCapabilitiesDiagnosticProvider.diagnosticOptions(
    DiagnosticOptions value,
  ) => ServerCapabilitiesDiagnosticProvider._(value.toJson());

  factory ServerCapabilitiesDiagnosticProvider.diagnosticRegistrationOptions(
    DiagnosticRegistrationOptions value,
  ) => ServerCapabilitiesDiagnosticProvider._(value.toJson());

  Object toJson() => value;

  bool get isDiagnosticOptions =>
      value is DiagnosticOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey(
            'interFileDependencies',
          ) &&
          (value as Map<String, dynamic>).containsKey('workspaceDiagnostics') &&
          !(value as Map<String, dynamic>).containsKey('documentSelector');

  DiagnosticOptions? get asDiagnosticOptions => value is DiagnosticOptions
      ? value as DiagnosticOptions
      : isDiagnosticOptions
      ? DiagnosticOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isDiagnosticRegistrationOptions =>
      value is DiagnosticRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('documentSelector');

  DiagnosticRegistrationOptions? get asDiagnosticRegistrationOptions =>
      value is DiagnosticRegistrationOptions
      ? value as DiagnosticRegistrationOptions
      : isDiagnosticRegistrationOptions
      ? DiagnosticRegistrationOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesDiagnosticProvider` union against all variants.
  R when<R>({
    required R Function(DiagnosticOptions value) diagnosticOptions,
    required R Function(DiagnosticRegistrationOptions value)
    diagnosticRegistrationOptions,
  }) {
    if (asDiagnosticOptions case final v?) {
      return diagnosticOptions(v);
    }
    if (asDiagnosticRegistrationOptions case final v?) {
      return diagnosticRegistrationOptions(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesDiagnosticProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesDiagnosticProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(DiagnosticOptions value)? diagnosticOptions,
    R Function(DiagnosticRegistrationOptions value)?
    diagnosticRegistrationOptions,
  }) {
    if (asDiagnosticOptions case final v?) {
      return diagnosticOptions != null ? diagnosticOptions(v) : orElse();
    }
    if (asDiagnosticRegistrationOptions case final v?) {
      return diagnosticRegistrationOptions != null
          ? diagnosticRegistrationOptions(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: ServerCapabilitiesInlineCompletionProvider.
extension type const ServerCapabilitiesInlineCompletionProvider._(
  Object value
) {
  const factory ServerCapabilitiesInlineCompletionProvider.fromJson(
    Object json,
  ) = ServerCapabilitiesInlineCompletionProvider._;

  const factory ServerCapabilitiesInlineCompletionProvider.bool(bool value) =
      ServerCapabilitiesInlineCompletionProvider._;

  factory ServerCapabilitiesInlineCompletionProvider.inlineCompletionOptions(
    InlineCompletionOptions value,
  ) => ServerCapabilitiesInlineCompletionProvider._(value.toJson());

  Object toJson() => value;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  bool get isInlineCompletionOptions =>
      value is InlineCompletionOptions || value is Map<String, dynamic>;

  InlineCompletionOptions? get asInlineCompletionOptions =>
      value is InlineCompletionOptions
      ? value as InlineCompletionOptions
      : isInlineCompletionOptions
      ? InlineCompletionOptions.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ServerCapabilitiesInlineCompletionProvider` union against all variants.
  R when<R>({
    required R Function(bool value) bool,
    required R Function(InlineCompletionOptions value) inlineCompletionOptions,
  }) {
    if (asInlineCompletionOptions case final v?) {
      return inlineCompletionOptions(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid ServerCapabilitiesInlineCompletionProvider union value: $value',
    );
  }

  /// Matches this `ServerCapabilitiesInlineCompletionProvider` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(bool value)? bool,
    R Function(InlineCompletionOptions value)? inlineCompletionOptions,
  }) {
    if (asInlineCompletionOptions case final v?) {
      return inlineCompletionOptions != null
          ? inlineCompletionOptions(v)
          : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: WorkspaceOptionsTextDocumentContent.
extension type const WorkspaceOptionsTextDocumentContent._(Object value) {
  const factory WorkspaceOptionsTextDocumentContent.fromJson(Object json) =
      WorkspaceOptionsTextDocumentContent._;

  factory WorkspaceOptionsTextDocumentContent.textDocumentContentOptions(
    TextDocumentContentOptions value,
  ) => WorkspaceOptionsTextDocumentContent._(value.toJson());

  factory WorkspaceOptionsTextDocumentContent.textDocumentContentRegistrationOptions(
    TextDocumentContentRegistrationOptions value,
  ) => WorkspaceOptionsTextDocumentContent._(value.toJson());

  Object toJson() => value;

  bool get isTextDocumentContentOptions =>
      value is TextDocumentContentOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('schemes') &&
          !(value as Map<String, dynamic>).containsKey('id');

  TextDocumentContentOptions? get asTextDocumentContentOptions =>
      value is TextDocumentContentOptions
      ? value as TextDocumentContentOptions
      : isTextDocumentContentOptions
      ? TextDocumentContentOptions.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isTextDocumentContentRegistrationOptions =>
      value is TextDocumentContentRegistrationOptions ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('schemes');

  TextDocumentContentRegistrationOptions?
  get asTextDocumentContentRegistrationOptions =>
      value is TextDocumentContentRegistrationOptions
      ? value as TextDocumentContentRegistrationOptions
      : isTextDocumentContentRegistrationOptions
      ? TextDocumentContentRegistrationOptions.fromJson(
          value as Map<String, dynamic>,
        )
      : null;

  /// Exhaustively matches this `WorkspaceOptionsTextDocumentContent` union against all variants.
  R when<R>({
    required R Function(TextDocumentContentOptions value)
    textDocumentContentOptions,
    required R Function(TextDocumentContentRegistrationOptions value)
    textDocumentContentRegistrationOptions,
  }) {
    if (asTextDocumentContentOptions case final v?) {
      return textDocumentContentOptions(v);
    }
    if (asTextDocumentContentRegistrationOptions case final v?) {
      return textDocumentContentRegistrationOptions(v);
    }
    throw FormatException(
      'Invalid WorkspaceOptionsTextDocumentContent union value: $value',
    );
  }

  /// Matches this `WorkspaceOptionsTextDocumentContent` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(TextDocumentContentOptions value)? textDocumentContentOptions,
    R Function(TextDocumentContentRegistrationOptions value)?
    textDocumentContentRegistrationOptions,
  }) {
    if (asTextDocumentContentOptions case final v?) {
      return textDocumentContentOptions != null
          ? textDocumentContentOptions(v)
          : orElse();
    }
    if (asTextDocumentContentRegistrationOptions case final v?) {
      return textDocumentContentRegistrationOptions != null
          ? textDocumentContentRegistrationOptions(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: DidChangeConfigurationRegistrationOptionsSection.
extension type const DidChangeConfigurationRegistrationOptionsSection._(
  Object value
) {
  const factory DidChangeConfigurationRegistrationOptionsSection.fromJson(
    Object json,
  ) = DidChangeConfigurationRegistrationOptionsSection._;

  const factory DidChangeConfigurationRegistrationOptionsSection.string(
    String value,
  ) = DidChangeConfigurationRegistrationOptionsSection._;

  const factory DidChangeConfigurationRegistrationOptionsSection.stringList(
    List<String> value,
  ) = DidChangeConfigurationRegistrationOptionsSection._;

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isStringList => value is List;

  List<String>? get asStringList =>
      isStringList ? (value as List).cast<String>().toList() : null;

  /// Exhaustively matches this `DidChangeConfigurationRegistrationOptionsSection` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(List<String> value) stringList,
  }) {
    if (asString case final v?) {
      return string(v);
    }
    if (asStringList case final v?) {
      return stringList(v);
    }
    throw FormatException(
      'Invalid DidChangeConfigurationRegistrationOptionsSection union value: $value',
    );
  }

  /// Matches this `DidChangeConfigurationRegistrationOptionsSection` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(List<String> value)? stringList,
  }) {
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    if (asStringList case final v?) {
      return stringList != null ? stringList(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: CompletionItemDocumentation.
extension type const CompletionItemDocumentation._(Object value) {
  const factory CompletionItemDocumentation.fromJson(Object json) =
      CompletionItemDocumentation._;

  const factory CompletionItemDocumentation.string(String value) =
      CompletionItemDocumentation._;

  factory CompletionItemDocumentation.markupContent(MarkupContent value) =>
      CompletionItemDocumentation._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isMarkupContent =>
      value is MarkupContent ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('kind') &&
          (value as Map<String, dynamic>).containsKey('value');

  MarkupContent? get asMarkupContent => value is MarkupContent
      ? value as MarkupContent
      : isMarkupContent
      ? MarkupContent.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `CompletionItemDocumentation` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(MarkupContent value) markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException(
      'Invalid CompletionItemDocumentation union value: $value',
    );
  }

  /// Matches this `CompletionItemDocumentation` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(MarkupContent value)? markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent != null ? markupContent(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: CompletionItemTextEdit.
extension type const CompletionItemTextEdit._(Object value) {
  const factory CompletionItemTextEdit.fromJson(Object json) =
      CompletionItemTextEdit._;

  factory CompletionItemTextEdit.textEdit(TextEdit value) =>
      CompletionItemTextEdit._(value.toJson());

  factory CompletionItemTextEdit.insertReplaceEdit(InsertReplaceEdit value) =>
      CompletionItemTextEdit._(value.toJson());

  Object toJson() => value;

  bool get isTextEdit =>
      value is TextEdit ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('range');

  TextEdit? get asTextEdit => value is TextEdit
      ? value as TextEdit
      : isTextEdit
      ? TextEdit.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isInsertReplaceEdit =>
      value is InsertReplaceEdit ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('insert');

  InsertReplaceEdit? get asInsertReplaceEdit => value is InsertReplaceEdit
      ? value as InsertReplaceEdit
      : isInsertReplaceEdit
      ? InsertReplaceEdit.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `CompletionItemTextEdit` union against all variants.
  R when<R>({
    required R Function(TextEdit value) textEdit,
    required R Function(InsertReplaceEdit value) insertReplaceEdit,
  }) {
    if (asTextEdit case final v?) {
      return textEdit(v);
    }
    if (asInsertReplaceEdit case final v?) {
      return insertReplaceEdit(v);
    }
    throw FormatException('Invalid CompletionItemTextEdit union value: $value');
  }

  /// Matches this `CompletionItemTextEdit` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(TextEdit value)? textEdit,
    R Function(InsertReplaceEdit value)? insertReplaceEdit,
  }) {
    if (asTextEdit case final v?) {
      return textEdit != null ? textEdit(v) : orElse();
    }
    if (asInsertReplaceEdit case final v?) {
      return insertReplaceEdit != null ? insertReplaceEdit(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: CompletionItemDefaultsEditRange.
extension type const CompletionItemDefaultsEditRange._(Object value) {
  const factory CompletionItemDefaultsEditRange.fromJson(Object json) =
      CompletionItemDefaultsEditRange._;

  factory CompletionItemDefaultsEditRange.range(Range value) =>
      CompletionItemDefaultsEditRange._(value.toJson());

  factory CompletionItemDefaultsEditRange.editRangeWithInsertReplace(
    EditRangeWithInsertReplace value,
  ) => CompletionItemDefaultsEditRange._(value.toJson());

  Object toJson() => value;

  bool get isRange =>
      value is Range ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('start');

  Range? get asRange => value is Range
      ? value as Range
      : isRange
      ? Range.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isEditRangeWithInsertReplace =>
      value is EditRangeWithInsertReplace ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('insert');

  EditRangeWithInsertReplace? get asEditRangeWithInsertReplace =>
      value is EditRangeWithInsertReplace
      ? value as EditRangeWithInsertReplace
      : isEditRangeWithInsertReplace
      ? EditRangeWithInsertReplace.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `CompletionItemDefaultsEditRange` union against all variants.
  R when<R>({
    required R Function(Range value) range,
    required R Function(EditRangeWithInsertReplace value)
    editRangeWithInsertReplace,
  }) {
    if (asRange case final v?) {
      return range(v);
    }
    if (asEditRangeWithInsertReplace case final v?) {
      return editRangeWithInsertReplace(v);
    }
    throw FormatException(
      'Invalid CompletionItemDefaultsEditRange union value: $value',
    );
  }

  /// Matches this `CompletionItemDefaultsEditRange` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Range value)? range,
    R Function(EditRangeWithInsertReplace value)? editRangeWithInsertReplace,
  }) {
    if (asRange case final v?) {
      return range != null ? range(v) : orElse();
    }
    if (asEditRangeWithInsertReplace case final v?) {
      return editRangeWithInsertReplace != null
          ? editRangeWithInsertReplace(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: HoverContents.
extension type const HoverContents._(Object value) {
  const factory HoverContents.fromJson(Object json) = HoverContents._;

  factory HoverContents.markupContent(MarkupContent value) =>
      HoverContents._(value.toJson());

  factory HoverContents.markedString(MarkedString value) =>
      HoverContents._(value.toJson());

  factory HoverContents.markedStringList(List<MarkedString> value) =>
      HoverContents._([for (final e in value) e.toJson()]);

  Object toJson() => value;

  bool get isMarkupContent =>
      value is MarkupContent ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('kind') &&
          (value as Map<String, dynamic>).containsKey('value');

  MarkupContent? get asMarkupContent => value is MarkupContent
      ? value as MarkupContent
      : isMarkupContent
      ? MarkupContent.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isMarkedString =>
      value is String ||
      value is MarkedStringWithLanguage ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('language') &&
          (value as Map<String, dynamic>).containsKey('value');

  MarkedString? get asMarkedString =>
      isMarkedString ? MarkedString.fromJson(value) : null;

  bool get isMarkedStringList => value is List;

  List<MarkedString>? get asMarkedStringList => isMarkedStringList
      ? [for (final e in value as List) MarkedString.fromJson(e as Object)]
      : null;

  /// Exhaustively matches this `HoverContents` union against all variants.
  R when<R>({
    required R Function(MarkupContent value) markupContent,
    required R Function(MarkedString value) markedString,
    required R Function(List<MarkedString> value) markedStringList,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent(v);
    }
    if (asMarkedStringList case final v?) {
      return markedStringList(v);
    }
    if (asMarkedString case final v?) {
      return markedString(v);
    }
    throw FormatException('Invalid HoverContents union value: $value');
  }

  /// Matches this `HoverContents` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(MarkupContent value)? markupContent,
    R Function(MarkedString value)? markedString,
    R Function(List<MarkedString> value)? markedStringList,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent != null ? markupContent(v) : orElse();
    }
    if (asMarkedStringList case final v?) {
      return markedStringList != null ? markedStringList(v) : orElse();
    }
    if (asMarkedString case final v?) {
      return markedString != null ? markedString(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: SignatureInformationDocumentation.
extension type const SignatureInformationDocumentation._(Object value) {
  const factory SignatureInformationDocumentation.fromJson(Object json) =
      SignatureInformationDocumentation._;

  const factory SignatureInformationDocumentation.string(String value) =
      SignatureInformationDocumentation._;

  factory SignatureInformationDocumentation.markupContent(
    MarkupContent value,
  ) => SignatureInformationDocumentation._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isMarkupContent =>
      value is MarkupContent ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('kind') &&
          (value as Map<String, dynamic>).containsKey('value');

  MarkupContent? get asMarkupContent => value is MarkupContent
      ? value as MarkupContent
      : isMarkupContent
      ? MarkupContent.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `SignatureInformationDocumentation` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(MarkupContent value) markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException(
      'Invalid SignatureInformationDocumentation union value: $value',
    );
  }

  /// Matches this `SignatureInformationDocumentation` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(MarkupContent value)? markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent != null ? markupContent(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ParameterInformationDocumentation.
extension type const ParameterInformationDocumentation._(Object value) {
  const factory ParameterInformationDocumentation.fromJson(Object json) =
      ParameterInformationDocumentation._;

  const factory ParameterInformationDocumentation.string(String value) =
      ParameterInformationDocumentation._;

  factory ParameterInformationDocumentation.markupContent(
    MarkupContent value,
  ) => ParameterInformationDocumentation._(value.toJson());

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isMarkupContent =>
      value is MarkupContent ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('kind') &&
          (value as Map<String, dynamic>).containsKey('value');

  MarkupContent? get asMarkupContent => value is MarkupContent
      ? value as MarkupContent
      : isMarkupContent
      ? MarkupContent.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `ParameterInformationDocumentation` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(MarkupContent value) markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException(
      'Invalid ParameterInformationDocumentation union value: $value',
    );
  }

  /// Matches this `ParameterInformationDocumentation` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(MarkupContent value)? markupContent,
  }) {
    if (asMarkupContent case final v?) {
      return markupContent != null ? markupContent(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: WorkspaceSymbolLocation.
extension type const WorkspaceSymbolLocation._(Object value) {
  const factory WorkspaceSymbolLocation.fromJson(Object json) =
      WorkspaceSymbolLocation._;

  factory WorkspaceSymbolLocation.location(Location value) =>
      WorkspaceSymbolLocation._(value.toJson());

  factory WorkspaceSymbolLocation.locationUriOnly(LocationUriOnly value) =>
      WorkspaceSymbolLocation._(value.toJson());

  Object toJson() => value;

  bool get isLocation =>
      value is Location ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('range');

  Location? get asLocation => value is Location
      ? value as Location
      : isLocation
      ? Location.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isLocationUriOnly =>
      value is LocationUriOnly ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('uri') &&
          !(value as Map<String, dynamic>).containsKey('range');

  LocationUriOnly? get asLocationUriOnly => value is LocationUriOnly
      ? value as LocationUriOnly
      : isLocationUriOnly
      ? LocationUriOnly.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `WorkspaceSymbolLocation` union against all variants.
  R when<R>({
    required R Function(Location value) location,
    required R Function(LocationUriOnly value) locationUriOnly,
  }) {
    if (asLocation case final v?) {
      return location(v);
    }
    if (asLocationUriOnly case final v?) {
      return locationUriOnly(v);
    }
    throw FormatException(
      'Invalid WorkspaceSymbolLocation union value: $value',
    );
  }

  /// Matches this `WorkspaceSymbolLocation` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Location value)? location,
    R Function(LocationUriOnly value)? locationUriOnly,
  }) {
    if (asLocation case final v?) {
      return location != null ? location(v) : orElse();
    }
    if (asLocationUriOnly case final v?) {
      return locationUriOnly != null ? locationUriOnly(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ImplementationResult.
extension type const ImplementationResult._(Object? value) {
  const factory ImplementationResult.fromJson(Object? json) =
      ImplementationResult._;

  factory ImplementationResult.definition(Definition value) =>
      ImplementationResult._(value.toJson());

  factory ImplementationResult.definitionLinkList(List<DefinitionLink> value) =>
      ImplementationResult._([for (final e in value) e.toJson()]);

  factory ImplementationResult.nullValue() =>
      const ImplementationResult._(null);

  Object? toJson() => value;

  bool get isDefinition =>
      value is Location ||
      value is Map<String, dynamic> &&
          (value! as Map<String, dynamic>).containsKey('uri') &&
          (value! as Map<String, dynamic>).containsKey('range') ||
      value is List &&
          ((value! as List).isEmpty ||
              (value! as List).first is Location ||
              (value! as List).first is Map<String, dynamic> &&
                  ((value! as List).first! as Map<String, dynamic>).containsKey(
                    'uri',
                  ) &&
                  ((value! as List).first! as Map<String, dynamic>).containsKey(
                    'range',
                  ));

  Definition? get asDefinition =>
      isDefinition ? Definition.fromJson(value!) : null;

  bool get isDefinitionLinkList =>
      value is List &&
      ((value! as List).isEmpty ||
          (value! as List).first is LocationLink ||
          (value! as List).first is Map<String, dynamic> &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetUri',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetRange',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetSelectionRange',
              ));

  List<DefinitionLink>? get asDefinitionLinkList =>
      value! is List<DefinitionLink>
      ? value! as List<DefinitionLink>
      : isDefinitionLinkList
      ? [
          for (final e in (value!) as List)
            e is LocationLink
                ? e
                : LocationLink.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  bool get isNull => value == null;

  Object? get asNull => null;

  /// Exhaustively matches this `ImplementationResult` union against all variants.
  R when<R>({
    required R Function(Definition value) definition,
    required R Function(List<DefinitionLink> value) definitionLinkList,
    required R Function() nullValue,
  }) {
    if (isNull) {
      return nullValue();
    }
    if (asDefinitionLinkList case final v?) {
      return definitionLinkList(v);
    }
    if (asDefinition case final v?) {
      return definition(v);
    }
    throw FormatException('Invalid ImplementationResult union value: $value');
  }

  /// Matches this `ImplementationResult` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Definition value)? definition,
    R Function(List<DefinitionLink> value)? definitionLinkList,
    R Function()? nullValue,
  }) {
    if (isNull) {
      return nullValue != null ? nullValue() : orElse();
    }
    if (asDefinitionLinkList case final v?) {
      return definitionLinkList != null ? definitionLinkList(v) : orElse();
    }
    if (asDefinition case final v?) {
      return definition != null ? definition(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: TypeDefinitionResult.
extension type const TypeDefinitionResult._(Object? value) {
  const factory TypeDefinitionResult.fromJson(Object? json) =
      TypeDefinitionResult._;

  factory TypeDefinitionResult.definition(Definition value) =>
      TypeDefinitionResult._(value.toJson());

  factory TypeDefinitionResult.definitionLinkList(List<DefinitionLink> value) =>
      TypeDefinitionResult._([for (final e in value) e.toJson()]);

  factory TypeDefinitionResult.nullValue() =>
      const TypeDefinitionResult._(null);

  Object? toJson() => value;

  bool get isDefinition =>
      value is Location ||
      value is Map<String, dynamic> &&
          (value! as Map<String, dynamic>).containsKey('uri') &&
          (value! as Map<String, dynamic>).containsKey('range') ||
      value is List &&
          ((value! as List).isEmpty ||
              (value! as List).first is Location ||
              (value! as List).first is Map<String, dynamic> &&
                  ((value! as List).first! as Map<String, dynamic>).containsKey(
                    'uri',
                  ) &&
                  ((value! as List).first! as Map<String, dynamic>).containsKey(
                    'range',
                  ));

  Definition? get asDefinition =>
      isDefinition ? Definition.fromJson(value!) : null;

  bool get isDefinitionLinkList =>
      value is List &&
      ((value! as List).isEmpty ||
          (value! as List).first is LocationLink ||
          (value! as List).first is Map<String, dynamic> &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetUri',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetRange',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetSelectionRange',
              ));

  List<DefinitionLink>? get asDefinitionLinkList =>
      value! is List<DefinitionLink>
      ? value! as List<DefinitionLink>
      : isDefinitionLinkList
      ? [
          for (final e in (value!) as List)
            e is LocationLink
                ? e
                : LocationLink.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  bool get isNull => value == null;

  Object? get asNull => null;

  /// Exhaustively matches this `TypeDefinitionResult` union against all variants.
  R when<R>({
    required R Function(Definition value) definition,
    required R Function(List<DefinitionLink> value) definitionLinkList,
    required R Function() nullValue,
  }) {
    if (isNull) {
      return nullValue();
    }
    if (asDefinitionLinkList case final v?) {
      return definitionLinkList(v);
    }
    if (asDefinition case final v?) {
      return definition(v);
    }
    throw FormatException('Invalid TypeDefinitionResult union value: $value');
  }

  /// Matches this `TypeDefinitionResult` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Definition value)? definition,
    R Function(List<DefinitionLink> value)? definitionLinkList,
    R Function()? nullValue,
  }) {
    if (isNull) {
      return nullValue != null ? nullValue() : orElse();
    }
    if (asDefinitionLinkList case final v?) {
      return definitionLinkList != null ? definitionLinkList(v) : orElse();
    }
    if (asDefinition case final v?) {
      return definition != null ? definition(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: DeclarationResult.
extension type const DeclarationResult._(Object? value) {
  const factory DeclarationResult.fromJson(Object? json) = DeclarationResult._;

  factory DeclarationResult.declaration(Declaration value) =>
      DeclarationResult._(value.toJson());

  factory DeclarationResult.declarationLinkList(List<DeclarationLink> value) =>
      DeclarationResult._([for (final e in value) e.toJson()]);

  factory DeclarationResult.nullValue() => const DeclarationResult._(null);

  Object? toJson() => value;

  bool get isDeclaration =>
      value is Location ||
      value is Map<String, dynamic> &&
          (value! as Map<String, dynamic>).containsKey('uri') &&
          (value! as Map<String, dynamic>).containsKey('range') ||
      value is List &&
          ((value! as List).isEmpty ||
              (value! as List).first is Location ||
              (value! as List).first is Map<String, dynamic> &&
                  ((value! as List).first! as Map<String, dynamic>).containsKey(
                    'uri',
                  ) &&
                  ((value! as List).first! as Map<String, dynamic>).containsKey(
                    'range',
                  ));

  Declaration? get asDeclaration =>
      isDeclaration ? Declaration.fromJson(value!) : null;

  bool get isDeclarationLinkList =>
      value is List &&
      ((value! as List).isEmpty ||
          (value! as List).first is LocationLink ||
          (value! as List).first is Map<String, dynamic> &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetUri',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetRange',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetSelectionRange',
              ));

  List<DeclarationLink>? get asDeclarationLinkList =>
      value! is List<DeclarationLink>
      ? value! as List<DeclarationLink>
      : isDeclarationLinkList
      ? [
          for (final e in (value!) as List)
            e is LocationLink
                ? e
                : LocationLink.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  bool get isNull => value == null;

  Object? get asNull => null;

  /// Exhaustively matches this `DeclarationResult` union against all variants.
  R when<R>({
    required R Function(Declaration value) declaration,
    required R Function(List<DeclarationLink> value) declarationLinkList,
    required R Function() nullValue,
  }) {
    if (isNull) {
      return nullValue();
    }
    if (asDeclarationLinkList case final v?) {
      return declarationLinkList(v);
    }
    if (asDeclaration case final v?) {
      return declaration(v);
    }
    throw FormatException('Invalid DeclarationResult union value: $value');
  }

  /// Matches this `DeclarationResult` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Declaration value)? declaration,
    R Function(List<DeclarationLink> value)? declarationLinkList,
    R Function()? nullValue,
  }) {
    if (isNull) {
      return nullValue != null ? nullValue() : orElse();
    }
    if (asDeclarationLinkList case final v?) {
      return declarationLinkList != null ? declarationLinkList(v) : orElse();
    }
    if (asDeclaration case final v?) {
      return declaration != null ? declaration(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: SemanticTokensFullDeltaResult.
extension type const SemanticTokensFullDeltaResult._(Object? value) {
  const factory SemanticTokensFullDeltaResult.fromJson(Object? json) =
      SemanticTokensFullDeltaResult._;

  factory SemanticTokensFullDeltaResult.semanticTokens(SemanticTokens value) =>
      SemanticTokensFullDeltaResult._(value.toJson());

  factory SemanticTokensFullDeltaResult.semanticTokensDelta(
    SemanticTokensDelta value,
  ) => SemanticTokensFullDeltaResult._(value.toJson());

  factory SemanticTokensFullDeltaResult.nullValue() =>
      const SemanticTokensFullDeltaResult._(null);

  Object? toJson() => value;

  bool get isSemanticTokens =>
      value is SemanticTokens ||
      value is Map<String, dynamic> &&
          (value! as Map<String, dynamic>).containsKey('data');

  SemanticTokens? get asSemanticTokens => value! is SemanticTokens
      ? value! as SemanticTokens
      : isSemanticTokens
      ? SemanticTokens.fromJson(value! as Map<String, dynamic>)
      : null;

  bool get isSemanticTokensDelta =>
      value is SemanticTokensDelta ||
      value is Map<String, dynamic> &&
          (value! as Map<String, dynamic>).containsKey('edits');

  SemanticTokensDelta? get asSemanticTokensDelta =>
      value! is SemanticTokensDelta
      ? value! as SemanticTokensDelta
      : isSemanticTokensDelta
      ? SemanticTokensDelta.fromJson(value! as Map<String, dynamic>)
      : null;

  bool get isNull => value == null;

  Object? get asNull => null;

  /// Exhaustively matches this `SemanticTokensFullDeltaResult` union against all variants.
  R when<R>({
    required R Function(SemanticTokens value) semanticTokens,
    required R Function(SemanticTokensDelta value) semanticTokensDelta,
    required R Function() nullValue,
  }) {
    if (isNull) {
      return nullValue();
    }
    if (asSemanticTokens case final v?) {
      return semanticTokens(v);
    }
    if (asSemanticTokensDelta case final v?) {
      return semanticTokensDelta(v);
    }
    throw FormatException(
      'Invalid SemanticTokensFullDeltaResult union value: $value',
    );
  }

  /// Matches this `SemanticTokensFullDeltaResult` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(SemanticTokens value)? semanticTokens,
    R Function(SemanticTokensDelta value)? semanticTokensDelta,
    R Function()? nullValue,
  }) {
    if (isNull) {
      return nullValue != null ? nullValue() : orElse();
    }
    if (asSemanticTokens case final v?) {
      return semanticTokens != null ? semanticTokens(v) : orElse();
    }
    if (asSemanticTokensDelta case final v?) {
      return semanticTokensDelta != null ? semanticTokensDelta(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: InlineCompletionResult.
extension type const InlineCompletionResult._(Object? value) {
  const factory InlineCompletionResult.fromJson(Object? json) =
      InlineCompletionResult._;

  factory InlineCompletionResult.inlineCompletionList(
    InlineCompletionList value,
  ) => InlineCompletionResult._(value.toJson());

  factory InlineCompletionResult.inlineCompletionItemList(
    List<InlineCompletionItem> value,
  ) => InlineCompletionResult._([for (final e in value) e.toJson()]);

  factory InlineCompletionResult.nullValue() =>
      const InlineCompletionResult._(null);

  Object? toJson() => value;

  bool get isInlineCompletionList =>
      value is InlineCompletionList ||
      value is Map<String, dynamic> &&
          (value! as Map<String, dynamic>).containsKey('items');

  InlineCompletionList? get asInlineCompletionList =>
      value! is InlineCompletionList
      ? value! as InlineCompletionList
      : isInlineCompletionList
      ? InlineCompletionList.fromJson(value! as Map<String, dynamic>)
      : null;

  bool get isInlineCompletionItemList => value is List;

  List<InlineCompletionItem>? get asInlineCompletionItemList =>
      value! is List<InlineCompletionItem>
      ? value! as List<InlineCompletionItem>
      : isInlineCompletionItemList
      ? [
          for (final e in (value!) as List)
            e is InlineCompletionItem
                ? e
                : InlineCompletionItem.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  bool get isNull => value == null;

  Object? get asNull => null;

  /// Exhaustively matches this `InlineCompletionResult` union against all variants.
  R when<R>({
    required R Function(InlineCompletionList value) inlineCompletionList,
    required R Function(List<InlineCompletionItem> value)
    inlineCompletionItemList,
    required R Function() nullValue,
  }) {
    if (isNull) {
      return nullValue();
    }
    if (asInlineCompletionList case final v?) {
      return inlineCompletionList(v);
    }
    if (asInlineCompletionItemList case final v?) {
      return inlineCompletionItemList(v);
    }
    throw FormatException('Invalid InlineCompletionResult union value: $value');
  }

  /// Matches this `InlineCompletionResult` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(InlineCompletionList value)? inlineCompletionList,
    R Function(List<InlineCompletionItem> value)? inlineCompletionItemList,
    R Function()? nullValue,
  }) {
    if (isNull) {
      return nullValue != null ? nullValue() : orElse();
    }
    if (asInlineCompletionList case final v?) {
      return inlineCompletionList != null ? inlineCompletionList(v) : orElse();
    }
    if (asInlineCompletionItemList case final v?) {
      return inlineCompletionItemList != null
          ? inlineCompletionItemList(v)
          : orElse();
    }
    return orElse();
  }
}

/// Inline union: CompletionResult.
extension type const CompletionResult._(Object? value) {
  const factory CompletionResult.fromJson(Object? json) = CompletionResult._;

  factory CompletionResult.completionItemList(List<CompletionItem> value) =>
      CompletionResult._([for (final e in value) e.toJson()]);

  factory CompletionResult.completionList(CompletionList value) =>
      CompletionResult._(value.toJson());

  factory CompletionResult.nullValue() => const CompletionResult._(null);

  Object? toJson() => value;

  bool get isCompletionItemList => value is List;

  List<CompletionItem>? get asCompletionItemList =>
      value! is List<CompletionItem>
      ? value! as List<CompletionItem>
      : isCompletionItemList
      ? [
          for (final e in (value!) as List)
            e is CompletionItem
                ? e
                : CompletionItem.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  bool get isCompletionList =>
      value is CompletionList ||
      value is Map<String, dynamic> &&
          (value! as Map<String, dynamic>).containsKey('isIncomplete') &&
          (value! as Map<String, dynamic>).containsKey('items');

  CompletionList? get asCompletionList => value! is CompletionList
      ? value! as CompletionList
      : isCompletionList
      ? CompletionList.fromJson(value! as Map<String, dynamic>)
      : null;

  bool get isNull => value == null;

  Object? get asNull => null;

  /// Exhaustively matches this `CompletionResult` union against all variants.
  R when<R>({
    required R Function(List<CompletionItem> value) completionItemList,
    required R Function(CompletionList value) completionList,
    required R Function() nullValue,
  }) {
    if (isNull) {
      return nullValue();
    }
    if (asCompletionList case final v?) {
      return completionList(v);
    }
    if (asCompletionItemList case final v?) {
      return completionItemList(v);
    }
    throw FormatException('Invalid CompletionResult union value: $value');
  }

  /// Matches this `CompletionResult` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(List<CompletionItem> value)? completionItemList,
    R Function(CompletionList value)? completionList,
    R Function()? nullValue,
  }) {
    if (isNull) {
      return nullValue != null ? nullValue() : orElse();
    }
    if (asCompletionList case final v?) {
      return completionList != null ? completionList(v) : orElse();
    }
    if (asCompletionItemList case final v?) {
      return completionItemList != null ? completionItemList(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: DefinitionResult.
extension type const DefinitionResult._(Object? value) {
  const factory DefinitionResult.fromJson(Object? json) = DefinitionResult._;

  factory DefinitionResult.definition(Definition value) =>
      DefinitionResult._(value.toJson());

  factory DefinitionResult.definitionLinkList(List<DefinitionLink> value) =>
      DefinitionResult._([for (final e in value) e.toJson()]);

  factory DefinitionResult.nullValue() => const DefinitionResult._(null);

  Object? toJson() => value;

  bool get isDefinition =>
      value is Location ||
      value is Map<String, dynamic> &&
          (value! as Map<String, dynamic>).containsKey('uri') &&
          (value! as Map<String, dynamic>).containsKey('range') ||
      value is List &&
          ((value! as List).isEmpty ||
              (value! as List).first is Location ||
              (value! as List).first is Map<String, dynamic> &&
                  ((value! as List).first! as Map<String, dynamic>).containsKey(
                    'uri',
                  ) &&
                  ((value! as List).first! as Map<String, dynamic>).containsKey(
                    'range',
                  ));

  Definition? get asDefinition =>
      isDefinition ? Definition.fromJson(value!) : null;

  bool get isDefinitionLinkList =>
      value is List &&
      ((value! as List).isEmpty ||
          (value! as List).first is LocationLink ||
          (value! as List).first is Map<String, dynamic> &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetUri',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetRange',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'targetSelectionRange',
              ));

  List<DefinitionLink>? get asDefinitionLinkList =>
      value! is List<DefinitionLink>
      ? value! as List<DefinitionLink>
      : isDefinitionLinkList
      ? [
          for (final e in (value!) as List)
            e is LocationLink
                ? e
                : LocationLink.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  bool get isNull => value == null;

  Object? get asNull => null;

  /// Exhaustively matches this `DefinitionResult` union against all variants.
  R when<R>({
    required R Function(Definition value) definition,
    required R Function(List<DefinitionLink> value) definitionLinkList,
    required R Function() nullValue,
  }) {
    if (isNull) {
      return nullValue();
    }
    if (asDefinitionLinkList case final v?) {
      return definitionLinkList(v);
    }
    if (asDefinition case final v?) {
      return definition(v);
    }
    throw FormatException('Invalid DefinitionResult union value: $value');
  }

  /// Matches this `DefinitionResult` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Definition value)? definition,
    R Function(List<DefinitionLink> value)? definitionLinkList,
    R Function()? nullValue,
  }) {
    if (isNull) {
      return nullValue != null ? nullValue() : orElse();
    }
    if (asDefinitionLinkList case final v?) {
      return definitionLinkList != null ? definitionLinkList(v) : orElse();
    }
    if (asDefinition case final v?) {
      return definition != null ? definition(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: DocumentSymbolResult.
extension type const DocumentSymbolResult._(Object? value) {
  const factory DocumentSymbolResult.fromJson(Object? json) =
      DocumentSymbolResult._;

  factory DocumentSymbolResult.symbolInformationList(
    List<SymbolInformation> value,
  ) => DocumentSymbolResult._([for (final e in value) e.toJson()]);

  factory DocumentSymbolResult.documentSymbolList(List<DocumentSymbol> value) =>
      DocumentSymbolResult._([for (final e in value) e.toJson()]);

  factory DocumentSymbolResult.nullValue() =>
      const DocumentSymbolResult._(null);

  Object? toJson() => value;

  bool get isSymbolInformationList =>
      value is List &&
      ((value! as List).isEmpty ||
          (value! as List).first is SymbolInformation ||
          (value! as List).first is Map<String, dynamic> &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'name',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'kind',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'location',
              ));

  List<SymbolInformation>? get asSymbolInformationList =>
      value! is List<SymbolInformation>
      ? value! as List<SymbolInformation>
      : isSymbolInformationList
      ? [
          for (final e in (value!) as List)
            e is SymbolInformation
                ? e
                : SymbolInformation.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  bool get isDocumentSymbolList =>
      value is List &&
      ((value! as List).isEmpty ||
          (value! as List).first is DocumentSymbol ||
          (value! as List).first is Map<String, dynamic> &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'name',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'kind',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'range',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'selectionRange',
              ));

  List<DocumentSymbol>? get asDocumentSymbolList =>
      value! is List<DocumentSymbol>
      ? value! as List<DocumentSymbol>
      : isDocumentSymbolList
      ? [
          for (final e in (value!) as List)
            e is DocumentSymbol
                ? e
                : DocumentSymbol.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  bool get isNull => value == null;

  Object? get asNull => null;

  /// Exhaustively matches this `DocumentSymbolResult` union against all variants.
  R when<R>({
    required R Function(List<SymbolInformation> value) symbolInformationList,
    required R Function(List<DocumentSymbol> value) documentSymbolList,
    required R Function() nullValue,
  }) {
    if (isNull) {
      return nullValue();
    }
    if (asSymbolInformationList case final v?) {
      return symbolInformationList(v);
    }
    if (asDocumentSymbolList case final v?) {
      return documentSymbolList(v);
    }
    throw FormatException('Invalid DocumentSymbolResult union value: $value');
  }

  /// Matches this `DocumentSymbolResult` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(List<SymbolInformation> value)? symbolInformationList,
    R Function(List<DocumentSymbol> value)? documentSymbolList,
    R Function()? nullValue,
  }) {
    if (isNull) {
      return nullValue != null ? nullValue() : orElse();
    }
    if (asSymbolInformationList case final v?) {
      return symbolInformationList != null
          ? symbolInformationList(v)
          : orElse();
    }
    if (asDocumentSymbolList case final v?) {
      return documentSymbolList != null ? documentSymbolList(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: CodeActionResultItem.
extension type const CodeActionResultItem._(Object value) {
  const factory CodeActionResultItem.fromJson(Object json) =
      CodeActionResultItem._;

  factory CodeActionResultItem.command(Command value) =>
      CodeActionResultItem._(value.toJson());

  factory CodeActionResultItem.codeAction(CodeAction value) =>
      CodeActionResultItem._(value.toJson());

  Object toJson() => value;

  bool get isCommand =>
      value is Command ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>)['command'] is String;

  Command? get asCommand => value is Command
      ? value as Command
      : isCommand
      ? Command.fromJson(value as Map<String, dynamic>)
      : null;

  bool get isCodeAction =>
      value is CodeAction ||
      value is Map<String, dynamic> &&
          (value as Map<String, dynamic>).containsKey('title') &&
          (value as Map<String, dynamic>)['command'] is! String;

  CodeAction? get asCodeAction => value is CodeAction
      ? value as CodeAction
      : isCodeAction
      ? CodeAction.fromJson(value as Map<String, dynamic>)
      : null;

  /// Exhaustively matches this `CodeActionResultItem` union against all variants.
  R when<R>({
    required R Function(Command value) command,
    required R Function(CodeAction value) codeAction,
  }) {
    if (asCommand case final v?) {
      return command(v);
    }
    if (asCodeAction case final v?) {
      return codeAction(v);
    }
    throw FormatException('Invalid CodeActionResultItem union value: $value');
  }

  /// Matches this `CodeActionResultItem` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(Command value)? command,
    R Function(CodeAction value)? codeAction,
  }) {
    if (asCommand case final v?) {
      return command != null ? command(v) : orElse();
    }
    if (asCodeAction case final v?) {
      return codeAction != null ? codeAction(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: SymbolResult.
extension type const SymbolResult._(Object? value) {
  const factory SymbolResult.fromJson(Object? json) = SymbolResult._;

  factory SymbolResult.symbolInformationList(List<SymbolInformation> value) =>
      SymbolResult._([for (final e in value) e.toJson()]);

  factory SymbolResult.workspaceSymbolList(List<WorkspaceSymbol> value) =>
      SymbolResult._([for (final e in value) e.toJson()]);

  factory SymbolResult.nullValue() => const SymbolResult._(null);

  Object? toJson() => value;

  bool get isSymbolInformationList =>
      value is List &&
      ((value! as List).isEmpty ||
          (value! as List).first is SymbolInformation ||
          (value! as List).first is Map<String, dynamic> &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'name',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'kind',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'location',
              ) &&
              (((value! as List).first! as Map<String, dynamic>)['location']
                      is Location ||
                  (((value! as List).first! as Map<String, dynamic>)['location']
                          is Map<String, dynamic> &&
                      (((value! as List).first!
                                  as Map<String, dynamic>)['location']
                              as Map<String, dynamic>)
                          .containsKey('uri') &&
                      (((value! as List).first!
                                  as Map<String, dynamic>)['location']
                              as Map<String, dynamic>)
                          .containsKey('range'))) &&
              !((value! as List).first! as Map<String, dynamic>).containsKey(
                'data',
              ));

  List<SymbolInformation>? get asSymbolInformationList =>
      value! is List<SymbolInformation>
      ? value! as List<SymbolInformation>
      : isSymbolInformationList
      ? [
          for (final e in (value!) as List)
            e is SymbolInformation
                ? e
                : SymbolInformation.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  bool get isWorkspaceSymbolList =>
      value is List &&
      ((value! as List).isEmpty ||
          (value! as List).first is WorkspaceSymbol ||
          (value! as List).first is Map<String, dynamic> &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'name',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'kind',
              ) &&
              ((value! as List).first! as Map<String, dynamic>).containsKey(
                'location',
              ) &&
              !((value! as List).first! as Map<String, dynamic>).containsKey(
                'deprecated',
              ));

  List<WorkspaceSymbol>? get asWorkspaceSymbolList =>
      value! is List<WorkspaceSymbol>
      ? value! as List<WorkspaceSymbol>
      : isWorkspaceSymbolList
      ? [
          for (final e in (value!) as List)
            e is WorkspaceSymbol
                ? e
                : WorkspaceSymbol.fromJson(e as Map<String, dynamic>),
        ]
      : null;

  bool get isNull => value == null;

  Object? get asNull => null;

  /// Exhaustively matches this `SymbolResult` union against all variants.
  R when<R>({
    required R Function(List<SymbolInformation> value) symbolInformationList,
    required R Function(List<WorkspaceSymbol> value) workspaceSymbolList,
    required R Function() nullValue,
  }) {
    if (isNull) {
      return nullValue();
    }
    if (asSymbolInformationList case final v?) {
      return symbolInformationList(v);
    }
    if (asWorkspaceSymbolList case final v?) {
      return workspaceSymbolList(v);
    }
    throw FormatException('Invalid SymbolResult union value: $value');
  }

  /// Matches this `SymbolResult` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(List<SymbolInformation> value)? symbolInformationList,
    R Function(List<WorkspaceSymbol> value)? workspaceSymbolList,
    R Function()? nullValue,
  }) {
    if (isNull) {
      return nullValue != null ? nullValue() : orElse();
    }
    if (asSymbolInformationList case final v?) {
      return symbolInformationList != null
          ? symbolInformationList(v)
          : orElse();
    }
    if (asWorkspaceSymbolList case final v?) {
      return workspaceSymbolList != null ? workspaceSymbolList(v) : orElse();
    }
    return orElse();
  }
}
