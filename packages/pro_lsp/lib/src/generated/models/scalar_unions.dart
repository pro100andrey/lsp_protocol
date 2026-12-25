// GENERATED — do not edit.
// ignore_for_file: lines_longer_than_80_chars

extension type const ProgressToken._(Object value) {
  const factory ProgressToken.fromJson(Object json) = ProgressToken._;

  const factory ProgressToken.int(int value) = ProgressToken._;

  const factory ProgressToken.string(String value) = ProgressToken._;

  Object toJson() => value;

  bool get isInt => value is int;

  int? get asInt => isInt ? value as int : null;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  /// Exhaustively matches this `ProgressToken` union against all variants.
  R when<R>({
    required R Function(int value) int,
    required R Function(String value) string,
  }) {
    if (asInt case final v?) {
      return int(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException('Invalid ProgressToken union value: $value');
  }

  /// Matches this `ProgressToken` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(int value)? int,
    R Function(String value)? string,
  }) {
    if (asInt case final v?) {
      return int != null ? int(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: DiagnosticCode.
extension type const DiagnosticCode._(Object value) {
  const factory DiagnosticCode.fromJson(Object json) = DiagnosticCode._;

  const factory DiagnosticCode.int(int value) = DiagnosticCode._;

  const factory DiagnosticCode.string(String value) = DiagnosticCode._;

  Object toJson() => value;

  bool get isInt => value is int;

  int? get asInt => isInt ? value as int : null;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  /// Exhaustively matches this `DiagnosticCode` union against all variants.
  R when<R>({
    required R Function(int value) int,
    required R Function(String value) string,
  }) {
    if (asInt case final v?) {
      return int(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException('Invalid DiagnosticCode union value: $value');
  }

  /// Matches this `DiagnosticCode` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(int value)? int,
    R Function(String value)? string,
  }) {
    if (asInt case final v?) {
      return int != null ? int(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: WorkspaceFoldersServerCapabilitiesChangeNotifications.
extension type const WorkspaceFoldersServerCapabilitiesChangeNotifications._(
  Object value
) {
  const factory WorkspaceFoldersServerCapabilitiesChangeNotifications.fromJson(
    Object json,
  ) = WorkspaceFoldersServerCapabilitiesChangeNotifications._;

  const factory WorkspaceFoldersServerCapabilitiesChangeNotifications.string(
    String value,
  ) = WorkspaceFoldersServerCapabilitiesChangeNotifications._;

  const factory WorkspaceFoldersServerCapabilitiesChangeNotifications.bool(
    bool value,
  ) = WorkspaceFoldersServerCapabilitiesChangeNotifications._;

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isBool => value is bool;

  bool? get asBool => isBool ? value as bool : null;

  /// Exhaustively matches this `WorkspaceFoldersServerCapabilitiesChangeNotifications` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function(bool value) bool,
  }) {
    if (asString case final v?) {
      return string(v);
    }
    if (asBool case final v?) {
      return bool(v);
    }
    throw FormatException(
      'Invalid WorkspaceFoldersServerCapabilitiesChangeNotifications union value: $value',
    );
  }

  /// Matches this `WorkspaceFoldersServerCapabilitiesChangeNotifications` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function(bool value)? bool,
  }) {
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    if (asBool case final v?) {
      return bool != null ? bool(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: ParameterInformationLabel.
extension type const ParameterInformationLabel._(Object value) {
  const factory ParameterInformationLabel.fromJson(Object json) =
      ParameterInformationLabel._;

  const factory ParameterInformationLabel.string(String value) =
      ParameterInformationLabel._;

  factory ParameterInformationLabel.tuple((int, int) value) =>
      ParameterInformationLabel._([value.$1, value.$2]);

  Object toJson() => value;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  bool get isTuple => value is List && (value as List).length == 2;

  (int, int)? get asTuple {
    if (isTuple) {
      final list = value as List;
      return (list[0] as int, list[1] as int);
    }
    return null;
  }

  /// Exhaustively matches this `ParameterInformationLabel` union against all variants.
  R when<R>({
    required R Function(String value) string,
    required R Function((int, int) value) tuple,
  }) {
    if (asTuple case final v?) {
      return tuple(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException(
      'Invalid ParameterInformationLabel union value: $value',
    );
  }

  /// Matches this `ParameterInformationLabel` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(String value)? string,
    R Function((int, int) value)? tuple,
  }) {
    if (asTuple case final v?) {
      return tuple != null ? tuple(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}

/// Inline union: CancelParamsId.
extension type const CancelParamsId._(Object value) {
  const factory CancelParamsId.fromJson(Object json) = CancelParamsId._;

  const factory CancelParamsId.int(int value) = CancelParamsId._;

  const factory CancelParamsId.string(String value) = CancelParamsId._;

  Object toJson() => value;

  bool get isInt => value is int;

  int? get asInt => isInt ? value as int : null;

  bool get isString => value is String;

  String? get asString => isString ? value as String : null;

  /// Exhaustively matches this `CancelParamsId` union against all variants.
  R when<R>({
    required R Function(int value) int,
    required R Function(String value) string,
  }) {
    if (asInt case final v?) {
      return int(v);
    }
    if (asString case final v?) {
      return string(v);
    }
    throw FormatException('Invalid CancelParamsId union value: $value');
  }

  /// Matches this `CancelParamsId` union against the provided callbacks,
  /// falling back to [orElse].
  R maybeWhen<R>({
    required R Function() orElse,
    R Function(int value)? int,
    R Function(String value)? string,
  }) {
    if (asInt case final v?) {
      return int != null ? int(v) : orElse();
    }
    if (asString case final v?) {
      return string != null ? string(v) : orElse();
    }
    return orElse();
  }
}
