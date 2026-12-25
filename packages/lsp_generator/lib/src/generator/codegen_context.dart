part of 'codegen_type.dart';

/// Composition root for code generation: lifts anonymous inline unions into
/// named aliases, exposes O(1) lookup indices, and delegates property
/// flattening and union analysis to [PropertyResolver] and [UnionClassifier].
final class CodegenContext {
  factory CodegenContext(ResolveResult rawState) {
    final lifted = _liftInlineUnions(rawState);
    return CodegenContext._(lifted.state, lifted.inlineUnionNames);
  }

  CodegenContext._(this.state, this.inlineUnionNames)
    : classNames = state.classes.map((c) => c.name).toSet(),
      classMap = {for (final c in state.classes) c.name: c},
      enumMap = {for (final e in state.enumerations) e.name: e},
      aliasMap = {for (final a in state.aliases) a.name: a} {
    for (final alias in state.aliases) {
      if (classNames.contains(alias.name)) {
        continue;
      }
      if (alias.type case UnionType()) {
        sealedUnionNames.add(alias.name);
      }
    }
    for (final name in sealedUnionNames) {
      final alias = aliasMap[name];
      if (alias != null) {
        if (alias.type case final UnionType ut
            when _unions.classifyUnion(ut) == .scalar) {
          scalarUnionNames.add(name);
        }
      }
    }
  }

  final ResolveResult state;
  final Set<String> inlineUnionNames;
  final Set<String> classNames;
  final Map<String, ResolvedClass> classMap;
  final Map<String, ResolvedEnum> enumMap;
  final Map<String, ResolvedAlias> aliasMap;
  final Set<String> sealedUnionNames = {};
  final Set<String> scalarUnionNames = {};

  final _props = PropertyResolver();
  late final _unions = UnionClassifier(
    _props,
    unwrapAlias: unwrapNonUnionAlias,
  );

  /// Returns true if [union] contains the `Null` core type.
  static bool unionHasNull(UnionType union) => union.containsNull;

  /// Returns true if alias [name] refers to a union whose representation
  /// includes `null`.
  bool aliasUnionHasNull(String name) {
    final alias = aliasMap[name];
    return alias != null && alias.type is UnionType && alias.type.containsNull;
  }

  /// Returns true if [t] is erased at runtime to its representation type
  /// (i.e. a union `extension type` or an open enum `extension type`).
  bool isErasedExtensionType(ResolvedType t) => switch (t.nonNull) {
    AliasType(:final ref) =>
      sealedUnionNames.contains(ref.name) ||
          (enumMap[ref.name]?.supportsCustomValues ?? false),
    EnumType(:final ref) => ref.supportsCustomValues,
    _ => false,
  };

  /// All properties of [cls] including inherited ones — see
  /// [PropertyResolver.allProperties].
  List<ResolvedProperty> allProperties(ResolvedClass cls) =>
      _props.allProperties(cls);

  /// Classifies [u] — see [UnionClassifier.classifyUnion].
  CodegenUnionKind classifyUnion(UnionType u) => _unions.classifyUnion(u);

  /// A stable identity key for a struct-like union member — see
  /// [UnionClassifier.singleStructKey].
  String singleStructKey(ResolvedType t) => _unions.singleStructKey(t);

  /// Finds a structural discriminator for [variants] — see
  /// [UnionClassifier.findStructDiscriminator].
  List<CodegenUnionCheck>? findStructDiscriminator(
    List<ResolvedType> variants,
  ) => _unions.findStructDiscriminator(variants);

  /// Returns a map of property names to [ResolvedProperty] objects for a
  /// [variant], including inherited properties for classes.
  Map<String, ResolvedProperty> variantPropertiesMap(ResolvedType variant) =>
      _unions.variantPropertiesMap(variant);

  /// Unwraps non-union, non-enum [AliasType] chains (e.g. `DefinitionLink` →
  /// `LocationLink`, `DocumentUri` → `String`) with cycle protection.
  ResolvedType unwrapNonUnionAlias(ResolvedType type) {
    var cur = type;
    final seen = <String>{};
    while (cur is AliasType) {
      final name = cur.ref.name;
      if (sealedUnionNames.contains(name) ||
          enumMap.containsKey(name) ||
          !seen.add(name)) {
        break;
      }
      cur = aliasMap[name]?.type ?? cur.ref.type;
    }
    return cur;
  }
}

/// Recursively lifts every anonymous inline [UnionType] across aliases,
/// classes, requests, and notifications into a named [ResolvedAlias] appended
/// to `ResolveResult.aliases`.
({ResolveResult state, Set<String> inlineUnionNames}) _liftInlineUnions(
  ResolveResult raw,
) {
  final rawClassNames = {for (final c in raw.classes) c.name};
  final rawAliasNames = {for (final a in raw.aliases) a.name};
  final reservedNames = <String>{
    ...rawClassNames,
    for (final e in raw.enumerations) e.name,
    ...rawAliasNames,
  };
  final synthesized = <String, ResolvedAlias>{};
  final inlineUnionNames = <String>{};
  final rewrittenClasses = <String, ResolvedClass>{};
  final rewrittenAliases = <String, ResolvedAlias>{};

  ResolvedAlias registerInlineUnion(String baseName, UnionType ut) {
    final existing = synthesized[baseName];
    if (existing != null && existing.type == ut) {
      return existing;
    }

    var name = baseName;
    if (reservedNames.contains(name) || synthesized.containsKey(name)) {
      var suffix = 2;
      while (reservedNames.contains('$baseName$suffix') ||
          synthesized.containsKey('$baseName$suffix')) {
        suffix++;
      }
      name = '$baseName$suffix';
    }

    final alias = ResolvedAlias(
      name: name,
      type: ut,
      documentation: 'Inline union: $name.',
    );
    synthesized[name] = alias;
    inlineUnionNames.add(name);
    return alias;
  }

  late ResolvedClass Function(ResolvedClass) rewriteClass;
  late ResolvedAlias Function(ResolvedAlias) rewriteAlias;

  ResolvedType liftType(String prefix, ResolvedType type) => switch (type) {
    NullableType(:final inner) => NullableType(inner: liftType(prefix, inner)),
    ListType(:final element) => ListType(
      element: liftType('${prefix}Item', element),
    ),
    MapType(:final key, :final value) => MapType(
      key: liftType('${prefix}Key', key),
      value: liftType('${prefix}Value', value),
    ),
    TupleType(:final items) => TupleType(
      items: [
        for (var i = 0; i < items.length; i++)
          liftType('$prefix\$${i + 1}', items[i]),
      ],
    ),
    InlineRecord(:final fields) => InlineRecord(
      fields: [
        for (final f in fields)
          f.copyWith(type: liftType('$prefix${capitalize(f.name)}', f.type)),
      ],
    ),
    UnionType(:final items) => (() {
      final liftedUnion = UnionType(
        items: [for (final item in items) liftType(prefix, item)],
      );
      return AliasType(ref: registerInlineUnion(prefix, liftedUnion));
    })(),
    ClassType(:final ref) when rawClassNames.contains(ref.name) => ClassType(
      ref: rewriteClass(ref),
    ),
    AliasType(:final ref) when rawAliasNames.contains(ref.name) => AliasType(
      ref: rewriteAlias(ref),
    ),
    _ => type,
  };

  rewriteClass = (cls) {
    final existing = rewrittenClasses[cls.name];
    if (existing != null) {
      return existing;
    }
    final placeholder = ResolvedClass(
      name: cls.name,
      properties: const [],
      documentation: cls.documentation,
      since: cls.since,
      sinceTags: cls.sinceTags,
      proposed: cls.proposed,
    );
    rewrittenClasses[cls.name] = placeholder;
    final cleanName = cls.name.replaceFirst(RegExp('^_+'), '');
    placeholder
      ..extends$ = [
        for (final ext in cls.extends$) ClassType(ref: rewriteClass(ext.ref)),
      ]
      ..mixins$ = [
        for (final mix in cls.mixins$) ClassType(ref: rewriteClass(mix.ref)),
      ]
      ..properties = [
        for (final p in cls.properties)
          p.copyWith(type: liftType('$cleanName${capitalize(p.name)}', p.type)),
      ];
    return placeholder;
  };

  rewriteAlias = (alias) {
    final existing = rewrittenAliases[alias.name];
    if (existing != null) {
      return existing;
    }
    final placeholder = ResolvedAlias(
      name: alias.name,
      type: alias.type,
      documentation: alias.documentation,
      since: alias.since,
      deprecated: alias.deprecated,
      proposed: alias.proposed,
    );
    rewrittenAliases[alias.name] = placeholder;
    if (alias.type case UnionType(:final items)) {
      placeholder.type = UnionType(
        items: [for (final item in items) liftType(alias.name, item)],
      );
    } else {
      placeholder.type = liftType(alias.name, alias.type);
    }
    return placeholder;
  };

  final liftedAliases = [
    for (final a in raw.aliases) rewriteAlias(a),
  ];
  final liftedClasses = [
    for (final c in raw.classes) rewriteClass(c),
  ];
  final liftedRequests = [
    for (final req in raw.requests)
      req.copyWith(
        params: req.params == null
            ? null
            : liftType(
                '${capitalize(namespacedMethod(req.method).$2)}Params',
                req.params!,
              ),
        result: req.result == null
            ? null
            : liftType(requestResultUnionName(req.method), req.result!),
      ),
  ];
  final liftedNotifications = [
    for (final notif in raw.notifications)
      notif.copyWith(
        params: notif.params == null
            ? null
            : liftType(
                '${capitalize(namespacedMethod(notif.method).$2)}Params',
                notif.params!,
              ),
      ),
  ];

  final allAliases = List<ResolvedAlias>.unmodifiable([
    ...liftedAliases,
    ...synthesized.values,
  ]);
  final normalizedRegistry = Map<String, ResolvedDecl>.unmodifiable({
    ...raw.registry,
    for (final c in liftedClasses) c.name: c,
    for (final a in allAliases) a.name: a,
  });

  return (
    state: (
      registry: normalizedRegistry,
      classes: List<ResolvedClass>.unmodifiable(liftedClasses),
      enumerations: raw.enumerations,
      aliases: allAliases,
      notifications: List<ResolvedNotification>.unmodifiable(
        liftedNotifications,
      ),
      requests: List<ResolvedRequest>.unmodifiable(liftedRequests),
    ),
    inlineUnionNames: inlineUnionNames,
  );
}
