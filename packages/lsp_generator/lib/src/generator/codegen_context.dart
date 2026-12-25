part of 'codegen_type.dart';

/// Context object holding resolved type information and O(1) lookup maps for
/// code generation, union classification, and structural discrimination.
final class CodegenContext {
  CodegenContext(this.state)
    : classNames = state.classes.map((c) => c.name).toSet(),
      classMap = {for (final c in state.classes) c.name: c},
      enumMap = {for (final e in state.enumerations) e.name: e},
      aliasMap = {for (final a in state.aliases) a.name: a},
      sealedUnionNames = <String>{},
      scalarUnionNames = <String>{} {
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
            when classifyUnion(ut) == .scalar) {
          scalarUnionNames.add(name);
        }
      }
    }
  }

  final ResolveResult state;
  final Set<String> classNames;
  final Set<String> sealedUnionNames;
  final Set<String> scalarUnionNames;
  final Map<String, List<ResolvedProperty>> _allPropertiesCache = {};
  final Map<String, ResolvedClass> classMap;
  final Map<String, ResolvedEnum> enumMap;
  final Map<String, ResolvedAlias> aliasMap;

  /// Returns true if [union] contains the `Null` core type.
  static bool unionHasNull(UnionType union) => union.items.any(
    (item) => item is DartCoreType && item.dartName == 'Null',
  );

  /// Returns true if alias [name] refers to a union whose representation
  /// includes `null`.
  bool aliasUnionHasNull(String name) {
    final alias = aliasMap[name];
    if (alias != null && alias.type is UnionType) {
      return unionHasNull(alias.type as UnionType);
    }
    return false;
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

  /// Returns all properties of [cls] including inherited properties from
  /// superclasses and mixins, with duplicates removed and properties from
  /// the class itself taking precedence. Results are cached.
  List<ResolvedProperty> allProperties(ResolvedClass cls) {
    final cached = _allPropertiesCache[cls.name];
    if (cached != null) {
      return cached;
    }

    final visited = <String>{};
    List<ResolvedProperty> helper(ResolvedClass c) {
      if (!visited.add(c.name)) {
        return [];
      }

      final inherited = <ResolvedProperty>[];
      for (final ext in c.extends$) {
        inherited.addAll(helper(ext.ref));
      }

      for (final mix in c.mixins$) {
        inherited.addAll(helper(mix.ref));
      }

      final ownNames = c.properties.map((p) => p.name).toSet();

      return [
        ...inherited.where((p) => !ownNames.contains(p.name)),
        ...c.properties,
      ];
    }

    return _allPropertiesCache[cls.name] = helper(cls);
  }

  /// Classifies a [UnionType] into one of the [CodegenUnionKind] categories.
  CodegenUnionKind classifyUnion(UnionType u) {
    final scalars = u.items.where((t) => t is DartCoreType || t is TupleType);
    final structs = u.items.where((t) => t is ClassType || t is InlineRecord);
    final lists = u.items.whereType<ListType>();
    final others = u.items.whereNot(
      (t) =>
          t is DartCoreType ||
          t is TupleType ||
          t is ClassType ||
          t is InlineRecord ||
          t is ListType,
    );

    if (others.isNotEmpty) {
      return .mixed;
    }

    final structList = structs.toList(growable: false);
    final listList = lists.toList(growable: false);

    if (structList.isEmpty && listList.isEmpty) {
      return .scalar;
    }

    if (listList.isEmpty && scalars.isNotEmpty && structList.isNotEmpty) {
      return _classifyScalarStruct(structList);
    }

    if (scalars.isEmpty && listList.isNotEmpty && structList.isNotEmpty) {
      return .structList;
    }

    if (scalars.isEmpty && listList.isEmpty && structList.length >= 2) {
      return _classifyStructStruct(structList);
    }

    return .mixed;
  }

  CodegenUnionKind _classifyScalarStruct(List<ResolvedType> structs) {
    final uniqueStructs = structs.map(singleStructKey).toSet();
    return uniqueStructs.length == 1 ? .scalarStruct : .mixed;
  }

  CodegenUnionKind _classifyStructStruct(List<ResolvedType> structs) {
    final uniqueStructs = structs.map(singleStructKey).toSet();
    return uniqueStructs.length >= 2 ? .structStruct : .mixed;
  }

  String singleStructKey(ResolvedType t) => switch (t) {
    ClassType(:final ref) => ref.name,
    InlineRecord(:final fields) =>
      'Record(${fields.map(
        (f) => "${f.name}${f.optional ? '?' : ''}",
      ).join(',')})',
    _ => t.toString(),
  };

  /// Finds structural discriminators for a list of struct [variants].
  ///
  /// Strategy:
  /// 1. If a variant has a non-optional [StringLiteralType] property whose
  ///    `(fieldName, literalValue)` cannot match any other variant in the union
  ///    (even when other variants omit that field — e.g. `CreateFile` /
  ///    `RenameFile` / `DeleteFile` alongside `TextDocumentEdit`), use that
  ///    exact literal check.
  /// 2. Otherwise, pick a required property unique to the variant.
  /// 3. At most one variant may fall through as the `elseVariant` (which is
  ///    only appended when actually present).
  List<CodegenUnionCheck>? findStructDiscriminator(
    List<ResolvedType> variants,
  ) {
    final seen = <String>{};
    final unique = variants
        .where((t) => seen.add(singleStructKey(t)))
        .toList(growable: false);

    if (unique.length < 2) {
      return null;
    }

    final propMaps = unique.map(_variantPropertiesMap).toList(growable: false);
    final requiredSets = [
      for (final m in propMaps)
        {
          for (final e in m.entries)
            if (!e.value.optional) e.key,
        },
    ];

    // Pass 1: unique non-optional StringLiteralType discriminators (handles
    // both common-field tagged unions and partially tagged unions like
    // WorkspaceEditDocumentChangesItem).
    final checks = <CodegenUnionCheck>[];
    final unmatchedIndices = <int>[];

    for (var i = 0; i < unique.length; i++) {
      CodegenUnionCheck? literalCheck;
      for (final propName in requiredSets[i]) {
        final type = propMaps[i][propName]?.type.nonNull;
        if (type case StringLiteralType(:final value)) {
          final isUniqueLiteral = _isLiteralUniqueToVariant(
            i,
            propName,
            value,
            propMaps,
          );
          if (isUniqueLiteral) {
            literalCheck = (
              variant: unique[i],
              fieldName: propName,
              literalValue: value,
            );
            break;
          }
        }
      }

      if (literalCheck != null) {
        checks.add(literalCheck);
      } else {
        unmatchedIndices.add(i);
      }
    }

    // Pass 2: for variants without a unique literal tag, look for a required
    // property absent from all other variants' required sets.
    ResolvedType? elseVariant;
    for (final i in unmatchedIndices) {
      final otherRequired = <String>{};
      for (var j = 0; j < unique.length; j++) {
        if (j != i) {
          otherRequired.addAll(requiredSets[j]);
        }
      }

      final uniqueProps = requiredSets[i].difference(otherRequired);
      if (uniqueProps.isEmpty) {
        if (elseVariant != null) {
          return null;
        }
        elseVariant = unique[i];
      } else {
        checks.add((
          variant: unique[i],
          fieldName: uniqueProps.first,
          literalValue: null,
        ));
      }
    }

    if (elseVariant != null) {
      checks.add((
        variant: elseVariant,
        fieldName: '',
        literalValue: null,
      ));
    }

    return checks;
  }

  bool _isLiteralUniqueToVariant(
    int variantIdx,
    String propName,
    String literalValue,
    List<Map<String, ResolvedProperty>> propMaps,
  ) {
    for (var j = 0; j < propMaps.length; j++) {
      if (j == variantIdx) {
        continue;
      }
      final otherProp = propMaps[j][propName];
      if (otherProp == null) {
        continue; // Other variant does not have this property at all.
      }
      final otherType = otherProp.type.nonNull;
      if (otherType case StringLiteralType(
        :final value,
      ) when value != literalValue) {
        continue; // Disjoint literal value.
      }
      return false; // Same literal or non-literal type could collide.
    }
    return true;
  }

  Map<String, ResolvedProperty> _variantPropertiesMap(ResolvedType variant) =>
      switch (variant) {
        ClassType(:final ref) => {
          for (final p in allProperties(ref)) p.name: p,
        },
        InlineRecord(:final fields) => {for (final f in fields) f.name: f},
        _ => {},
      };
}

/// Categories for classifying union types based on their member types.
enum CodegenUnionKind {
  scalar,
  scalarStruct,
  structList,
  structStruct,
  mixed,
}

/// A check for distinguishing between union variants.
typedef CodegenUnionCheck = ({
  ResolvedType variant,
  String fieldName,
  String? literalValue,
});
