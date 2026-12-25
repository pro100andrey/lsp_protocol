import '../generated/models/scalar_unions.dart';
import '../generated/models/structures.dart';
import '../generated/models/unions.dart';
import '../generated/server/server_api.dart';

/// Comparison utilities for LSP [Position].
extension PositionExtensions on Position {
  /// Compares this position against [other] by line, then character.
  int compareTo(Position other) {
    final lineDiff = line.compareTo(other.line);
    return lineDiff != 0 ? lineDiff : character.compareTo(other.character);
  }

  /// Whether this position precedes [other].
  bool operator <(Position other) => compareTo(other) < 0;

  /// Whether this position precedes or equals [other].
  bool operator <=(Position other) => compareTo(other) <= 0;

  /// Whether this position follows [other].
  bool operator >(Position other) => compareTo(other) > 0;

  /// Whether this position follows or equals [other].
  bool operator >=(Position other) => compareTo(other) >= 0;
}

/// Geometry utilities for LSP [Range].
extension RangeExtensions on Range {
  /// Whether [start] and [end] are equal (empty range).
  bool get isCollapsed => start == end;

  /// Whether [position] falls within `[start, end]` inclusive.
  bool contains(Position position) => position >= start && position <= end;

  /// Whether [other] lies completely within this range.
  bool containsRange(Range other) => other.start >= start && other.end <= end;

  /// Whether this range overlaps or touches [other].
  bool overlaps(Range other) => start <= other.end && other.start <= end;
}

/// Convenience constructors turning strings into [MarkupContent] and [Hover].
extension MarkupStringExtensions on String {
  /// Wraps this string as Markdown [MarkupContent].
  MarkupContent toMarkdown() => MarkupContent(kind: .markdown, value: this);

  /// Wraps this string as plain-text [MarkupContent].
  MarkupContent toPlainText() => MarkupContent(kind: .plainText, value: this);

  /// Wraps this string as a Markdown [Hover] response.
  Hover toMarkdownHover({Range? range}) =>
      Hover(contents: .markupContent(toMarkdown()), range: range);

  /// Wraps this string as a plain-text [Hover] response.
  Hover toPlainTextHover({Range? range}) =>
      Hover(contents: .markupContent(toPlainText()), range: range);
}

/// Typed `WorkDoneProgress` decoders for [ProgressParams].
extension ProgressParamsWorkDoneExtensions on ProgressParams {
  /// Decodes [value] as [WorkDoneProgressBegin] if its `kind` is `'begin'`.
  WorkDoneProgressBegin? get asWorkDoneBegin => switch (value.toJson()) {
    final Map<String, dynamic> map when map['kind'] == 'begin' =>
      WorkDoneProgressBegin.fromJson(map),
    _ => null,
  };

  /// Decodes [value] as [WorkDoneProgressReport] if its `kind` is `'report'`.
  WorkDoneProgressReport? get asWorkDoneReport => switch (value.toJson()) {
    final Map<String, dynamic> map when map['kind'] == 'report' =>
      WorkDoneProgressReport.fromJson(map),
    _ => null,
  };

  /// Decodes [value] as [WorkDoneProgressEnd] if its `kind` is `'end'`.
  WorkDoneProgressEnd? get asWorkDoneEnd => switch (value.toJson()) {
    final Map<String, dynamic> map when map['kind'] == 'end' =>
      WorkDoneProgressEnd.fromJson(map),
    _ => null,
  };
}

/// Typed `$/progress` helpers on [ServerToClientProxy].
extension ServerWorkDoneProgressExtensions on ServerToClientProxy {
  /// Sends a `WorkDoneProgressBegin` notification for [token].
  void beginProgress(
    ProgressToken token, {
    required String title,
    bool? cancellable,
    String? message,
    int? percentage,
  }) {
    final payload = WorkDoneProgressBegin(
      title: title,
      cancellable: cancellable,
      message: message,
      percentage: percentage,
    );
    general.progress(
      ProgressParams(
        token: token,
        value: LSPAny.fromJson(payload.toJson()),
      ),
    );
  }

  /// Sends a `WorkDoneProgressReport` notification for [token].
  void reportProgress(
    ProgressToken token, {
    bool? cancellable,
    String? message,
    int? percentage,
  }) {
    final payload = WorkDoneProgressReport(
      cancellable: cancellable,
      message: message,
      percentage: percentage,
    );
    general.progress(
      ProgressParams(
        token: token,
        value: LSPAny.fromJson(payload.toJson()),
      ),
    );
  }

  /// Sends a `WorkDoneProgressEnd` notification for [token].
  void endProgress(ProgressToken token, {String? message}) {
    final payload = WorkDoneProgressEnd(message: message);
    general.progress(
      ProgressParams(
        token: token,
        value: LSPAny.fromJson(payload.toJson()),
      ),
    );
  }
}
