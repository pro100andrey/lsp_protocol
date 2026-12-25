import '../models/resolved_decl.dart';
import '../models/resolved_type.dart';
import 'property_resolver.dart';
import 'type_ref_helpers.dart';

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
  String? dartIsType,
});

ResolvedType _identity(ResolvedType type) => type;

/// Analyses the shape of resolved [UnionType]s and derives structural
/// discriminators for their struct-like variants.
final class UnionClassifier {
  UnionClassifier(
    this._props, {
    ResolvedType Function(ResolvedType)? unwrapAlias,
  }) : _unwrapAlias = unwrapAlias ?? _identity;

  final PropertyResolver _props;
  final ResolvedType Function(ResolvedType) _unwrapAlias;

  /// Classifies a [UnionType] into one of the [CodegenUnionKind] categories.
  CodegenUnionKind classifyUnion(UnionType u) {
    final scalars = u.items.where((t) => t is DartCoreType || t is TupleType);
    final structs = u.items.where((t) => t is ClassType || t is InlineRecord);
    final lists = u.items.whereType<ListType>();
    final others = u.items.where(
      (t) =>
          t is! DartCoreType &&
          t is! TupleType &&
          t is! ClassType &&
          t is! InlineRecord &&
          t is! ListType,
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

  /// A stable identity key for a struct-like union member, used to dedupe
  /// variants and detect shared/distinct discriminators.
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
  /// 2. Otherwise, pick a required property unique to the variant (and check
  ///    its wire runtime type when another variant has an optional property of
  ///    the same name with a disjoint JSON type, e.g. `Command.command` is
  ///    `String` vs `CodeAction.command` is a `Map`).
  /// 3. At most one variant may fall through as the `elseVariant`.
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

    final propMaps = unique.map(variantPropertiesMap).toList(growable: false);
    final requiredSets = [
      for (final m in propMaps)
        {
          for (final e in m.entries)
            if (!e.value.optional) e.key,
        },
    ];

    // Pass 1: unique non-optional StringLiteralType discriminators.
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
              dartIsType: null,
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

    // Pass 2: unique required properties absent from all other variants'
    // required sets.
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
        final fieldName = uniqueProps.first;
        final dartIsType = _disjointWireType(i, fieldName, propMaps);
        checks.add((
          variant: unique[i],
          fieldName: fieldName,
          literalValue: null,
          dartIsType: dartIsType,
        ));
      }
    }

    if (elseVariant != null) {
      checks.add((
        variant: elseVariant,
        fieldName: '',
        literalValue: null,
        dartIsType: null,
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
        continue;
      }
      final otherType = otherProp.type.nonNull;
      if (otherType case StringLiteralType(
        :final value,
      ) when value != literalValue) {
        continue;
      }
      return false;
    }
    return true;
  }

  String? _disjointWireType(
    int variantIdx,
    String propName,
    List<Map<String, ResolvedProperty>> propMaps,
  ) {
    final myProp = propMaps[variantIdx][propName];
    if (myProp == null) {
      return null;
    }
    final myWireType = _wireRuntimeType(myProp.type);
    if (myWireType == null) {
      return null;
    }

    var hasOverlap = false;
    for (var j = 0; j < propMaps.length; j++) {
      if (j == variantIdx) {
        continue;
      }
      final otherProp = propMaps[j][propName];
      if (otherProp == null) {
        continue;
      }
      hasOverlap = true;
      final otherWireType = _wireRuntimeType(otherProp.type);
      if (otherWireType == null || otherWireType == myWireType) {
        return null;
      }
    }
    return hasOverlap ? myWireType : null;
  }

  String? _wireRuntimeType(ResolvedType type) =>
      switch (_unwrapAlias(type.nonNull)) {
        DartCoreType(
          dartName: final d && ('String' || 'int' || 'bool' || 'double'),
        ) =>
          d,
        EnumType(:final ref) => ref.valueType,
        ClassType() || InlineRecord() || MapType() => 'Map<String, dynamic>',
        ListType() || TupleType() => 'List',
        _ => null,
      };

  /// Returns a map of property names to [ResolvedProperty] objects for a
  /// [variant], including inherited properties for classes.
  Map<String, ResolvedProperty> variantPropertiesMap(ResolvedType variant) =>
      switch (variant) {
        ClassType(:final ref) => {
          for (final p in _props.allProperties(ref)) p.name: p,
        },
        InlineRecord(:final fields) => {for (final f in fields) f.name: f},
        _ => {},
      };
}
