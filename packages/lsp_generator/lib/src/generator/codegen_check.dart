part of 'codegen_type.dart';

/// Code generation utilities for checking JSON values against resolved Dart
/// types during deserialization and converting values to wire format.
extension ResolvedTypeCheckX on ResolvedType {
  /// Returns true if this type has a `toJson()` method for serialization.
  bool hasToJson(CodegenContext ctx) => switch (nonNull) {
    ClassType() => true,
    AliasType(:final ref) =>
      ref.name == 'LSPAny' ||
          ctx.classNames.contains(ref.name) ||
          ctx.sealedUnionNames.contains(ref.name) ||
          ctx.scalarUnionNames.contains(ref.name) ||
          (ctx.enumMap[ref.name]?.supportsCustomValues ?? false) ||
          ((ctx.aliasMap[ref.name]?.type ?? ref.type) is! UnionType &&
              (ctx.aliasMap[ref.name]?.type ?? ref.type).hasToJson(ctx)),
    EnumType(:final ref) => ref.supportsCustomValues,
    _ => false,
  };

  /// Returns true if this type is a closed enum (without custom values).
  bool isClosedEnum(CodegenContext ctx) => switch (nonNull) {
    EnumType(:final ref) => !ref.supportsCustomValues,
    AliasType(:final ref) => switch (ctx.enumMap[ref.name]) {
      final en? => !en.supportsCustomValues,
      null =>
        (ctx.aliasMap[ref.name]?.type ?? ref.type) is! UnionType &&
            (ctx.aliasMap[ref.name]?.type ?? ref.type).isClosedEnum(ctx),
    },
    _ => false,
  };

  /// Generates an expression to convert a value to its wire (JSON)
  /// representation.
  Expression toWireExpression(
    Expression expr,
    CodegenContext ctx, {
    bool nullable = false,
  }) {
    final isNullable = nullable || this is NullableType;
    final actual = nonNull;

    if (actual.hasToJson(ctx)) {
      return isNullable
          ? expr.nullSafeProperty('toJson').call([])
          : expr.property('toJson').call([]);
    }

    if (actual.isClosedEnum(ctx)) {
      return isNullable
          ? expr.nullSafeProperty('value')
          : expr.property('value');
    }

    return switch (actual) {
      ListType(:final element) => (() {
        final itemWire = element.toWireExpression(refer('e'), ctx);
        if (itemWire is Reference && itemWire.symbol == 'e') {
          return expr;
        }
        final emitter = DartEmitter.scoped(useNullSafetySyntax: true);
        final exprCode = expr.accept(emitter).toString();
        final itemCode = itemWire.accept(emitter).toString();
        if (isNullable) {
          return CodeExpression(
            Code('$exprCode?.map((e) => $itemCode).toList()'),
          );
        }
        return CodeExpression(Code('[for (final e in $exprCode) $itemCode]'));
      })(),
      InlineRecord(:final fields) => (() {
        final emitter = DartEmitter.scoped(useNullSafetySyntax: true);
        final exprCode = expr.accept(emitter).toString();
        if (fields.isEmpty) {
          if (isNullable) {
            return CodeExpression(
              Code(
                '(switch ($exprCode) '
                '{ _? => const <String, dynamic>{}, null => null })',
              ),
            );
          }
          return const CodeExpression(Code('const <String, dynamic>{}'));
        }
        final target = isNullable ? refer('v') : expr;
        final entries = <String>[
          for (final f in fields)
            [
              "'${f.name}': ",
              if (f.optional) '?',
              '${f.type.toWireExpression(
                target.property(f.name),
                ctx,
                nullable: f.optional,
              ).accept(emitter)}',
            ].join(),
        ];
        final mapCode = '{${entries.join(', ')}}';
        if (isNullable) {
          return CodeExpression(
            Code('(switch ($exprCode) { final v? => $mapCode, null => null })'),
          );
        }
        return CodeExpression(Code(mapCode));
      })(),
      TupleType(:final items) => (() {
        final listExprs = <Expression>[];
        for (var i = 0; i < items.length; i++) {
          final member = expr.property('\$${i + 1}');
          listExprs.add(items[i].toWireExpression(member, ctx));
        }
        return literalList(listExprs);
      })(),
      NullableType(:final inner) => inner.toWireExpression(
        expr,
        ctx,
        nullable: true,
      ),
      _ => expr,
    };
  }

  /// Generates a boolean expression checking whether [val] matches this type.
  Expression checkExpression(
    Expression val,
    CodegenContext ctx, [
    List<CodegenUnionCheck>? structChecks,
    UnionType? parentUnion,
  ]) => switch (nonNull) {
    DartCoreType(dartName: 'Object?') => literalTrue,
    DartCoreType(dartName: 'Null') => val.equalTo(literalNull),
    DartCoreType(:final dartName) => val.isA(refer(dartName)),
    ClassType(:final ref) =>
      val
          .isA(refer(ref.name))
          .or(
            _buildStructCheck(
              nonNull,
              structChecks,
              val,
              ctx,
              parentUnion,
            ),
          ),
    // Open enums are extension types erased to their representation primitive.
    EnumType(:final ref) when ref.supportsCustomValues => val.isA(
      refer(ref.valueType),
    ),
    EnumType(:final ref) =>
      val.isA(refer(ref.name)).or(val.isA(refer(ref.valueType))),
    AliasType(:final ref) =>
      (ctx.aliasMap[ref.name]?.type ?? const DartCoreType(dartName: 'Object'))
          .checkExpression(val, ctx, structChecks, parentUnion),
    UnionType(:final items) =>
      items
          .skip(1)
          .fold(
            items.first.checkExpression(val, ctx, structChecks, parentUnion),
            (cond, item) => cond.or(
              item.checkExpression(val, ctx, structChecks, parentUnion),
            ),
          ),
    ListType(:final element) => _checkListType(
      val,
      element,
      structChecks,
      parentUnion,
      ctx,
    ),
    MapType() => val.isA(refer('Map<String, dynamic>')),
    InlineRecord() => _buildStructCheck(
      nonNull,
      structChecks,
      val,
      ctx,
      parentUnion,
    ),
    TupleType(:final items) =>
      val
          .isA(refer('List'))
          .and(
            _nullSafeCast(
              val,
              refer('List'),
              parentUnion,
            ).property('length').equalTo(literalNum(items.length)),
          ),
    StringLiteralType(:final value) => val.equalTo(literalString(value)),
    _ => val.isA(refer('Object')),
  };

  Expression _checkListType(
    Expression val,
    ResolvedType element,
    List<CodegenUnionCheck>? structChecks,
    UnionType? parentUnion,
    CodegenContext ctx,
  ) {
    if (parentUnion != null) {
      int countListBranches(ResolvedType t, [Set<String>? seen]) {
        final visited = seen ?? <String>{};
        return switch (t.nonNull) {
          ListType() => 1,
          AliasType(:final ref) =>
            visited.add(ref.name)
                ? countListBranches(
                    ctx.aliasMap[ref.name]?.type ?? ref.type,
                    visited,
                  )
                : 0,
          UnionType(:final items) => items.fold(
            0,
            (sum, item) => sum + countListBranches(item, visited),
          ),
          _ => 0,
        };
      }

      final hasMultipleLists = countListBranches(parentUnion) > 1;

      if (hasMultipleLists) {
        final isList = val.isA(refer('List'));
        final listRef = _nullSafeCast(val, refer('List'), parentUnion);
        final isEmpty = listRef.property('isEmpty');
        final firstItem = listRef.property('first');
        final elementCheck = element.checkExpression(
          firstItem,
          ctx,
          structChecks,
          parentUnion,
        );

        final emitter = DartEmitter.scoped(useNullSafetySyntax: true);
        final rhs = isEmpty.or(elementCheck).accept(emitter).toString();
        return isList.and(CodeExpression(Code('($rhs)')));
      }
    }

    return val.isA(refer('List'));
  }

  Expression _buildStructCheck(
    ResolvedType actual,
    List<CodegenUnionCheck>? structChecks,
    Expression val,
    CodegenContext ctx,
    UnionType? parentUnion,
  ) {
    if (structChecks != null) {
      final key = ctx.singleStructKey(actual);
      final check = structChecks.firstWhereOrNull(
        (c) => ctx.singleStructKey(c.variant) == key,
      );
      if (check != null) {
        final mapRef = refer('Map<String, dynamic>');
        final isMap = val.isA(mapRef);
        final mapVal = _nullSafeCast(val, mapRef, parentUnion);

        if (check.fieldName.isNotEmpty) {
          if (check.literalValue != null) {
            final hasLiteral = mapVal
                .index(literalString(check.fieldName))
                .equalTo(literalString(check.literalValue!));
            return isMap.and(hasLiteral);
          }
          if (check.dartIsType != null) {
            return isMap.and(
              mapVal
                  .index(literalString(check.fieldName))
                  .isA(refer(check.dartIsType!)),
            );
          }
          final hasKey = mapVal.property('containsKey').call([
            literalString(check.fieldName),
          ]);
          return isMap.and(hasKey);
        }

        // Else-variant: require own required properties AND exclude all other
        // discriminated variants.
        var cond = _buildRequiredPropertiesCheck(actual, val, ctx, parentUnion);
        for (final other in structChecks) {
          if (other != check && other.fieldName.isNotEmpty) {
            if (other.literalValue != null) {
              final hasOtherLiteral = mapVal
                  .index(literalString(other.fieldName))
                  .equalTo(literalString(other.literalValue!));
              cond = cond.and(hasOtherLiteral.negate());
            } else if (other.dartIsType != null) {
              final emitter = DartEmitter.scoped(useNullSafetySyntax: true);
              final target = mapVal
                  .index(literalString(other.fieldName))
                  .accept(emitter);
              cond = cond.and(
                CodeExpression(Code('$target is! ${other.dartIsType!}')),
              );
            } else {
              final hasKey = mapVal.property('containsKey').call([
                literalString(other.fieldName),
              ]);
              cond = cond.and(hasKey.negate());
            }
          }
        }
        return cond;
      }
    }
    return _buildRequiredPropertiesCheck(actual, val, ctx, parentUnion);
  }

  /// Validates all required (non-optional) properties — including inherited
  /// properties from `extends$` and `mixins$` — checks exact values for
  /// required [StringLiteralType] fields, and disambiguates sibling structs
  /// in [parentUnion] that share the exact same required property names (e.g.
  /// `SymbolInformation` vs `WorkspaceSymbol` in `SymbolResult`).
  Expression _buildRequiredPropertiesCheck(
    ResolvedType type,
    Expression val,
    CodegenContext ctx,
    UnionType? parentUnion,
  ) {
    final actual = type.nonNull;

    final reqProps = switch (actual) {
      ClassType(:final ref) =>
        ctx
            .allProperties(ref)
            .where((p) => !p.optional)
            .toList(growable: false),
      InlineRecord(:final fields) =>
        fields.where((f) => !f.optional).toList(growable: false),
      _ => const <ResolvedProperty>[],
    };

    final mapRef = refer('Map<String, dynamic>');
    var cond = val.isA(mapRef);
    if (reqProps.isEmpty) {
      return cond;
    }

    final mapVal = _nullSafeCast(val, mapRef, parentUnion);
    for (final req in reqProps) {
      final propType = req.type.nonNull;
      if (propType case StringLiteralType(:final value)) {
        cond = cond.and(
          mapVal.index(literalString(req.name)).equalTo(literalString(value)),
        );
      } else {
        cond = cond.and(
          mapVal.property('containsKey').call([literalString(req.name)]),
        );
      }
    }

    if (parentUnion != null) {
      final siblings = <ResolvedType>[];
      final seenAliases = <String>{};
      final seenStructs = <String>{};
      void collectStructs(ResolvedType t) {
        final nt = t.nonNull;
        switch (nt) {
          case ClassType() || InlineRecord():
            if (seenStructs.add(ctx.singleStructKey(nt))) {
              siblings.add(nt);
            }
          case ListType(:final element):
            collectStructs(element);
          case UnionType(:final items):
            items.forEach(collectStructs);
          case AliasType(:final ref) when seenAliases.add(ref.name):
            collectStructs(ctx.aliasMap[ref.name]?.type ?? ref.type);
          default:
        }
      }

      collectStructs(parentUnion);

      final myKey = ctx.singleStructKey(actual);
      final myReqNames = {for (final p in reqProps) p.name};
      final myAllProps = ctx.variantPropertiesMap(actual);
      final checkedNested = <String>{};
      final excludedOpt = <String>{};
      final emitter = DartEmitter.scoped(useNullSafetySyntax: true);

      for (final other in siblings) {
        if (ctx.singleStructKey(other) == myKey) {
          continue;
        }
        final otherProps = ctx.variantPropertiesMap(other);
        final otherReqNames = {
          for (final e in otherProps.entries)
            if (!e.value.optional) e.key,
        };
        if (otherReqNames.length != myReqNames.length ||
            !otherReqNames.containsAll(myReqNames)) {
          continue;
        }

        // 1) Require nested ClassType structure when sibling's same-named
        //    property is wider (e.g. Location vs WorkspaceSymbolLocation).
        for (final req in reqProps) {
          final myPropType = ctx.unwrapNonUnionAlias(req.type.nonNull);
          final otherProp = otherProps[req.name];
          if (myPropType case ClassType(
            ref: final subCls,
          ) when otherProp != null && checkedNested.add(req.name)) {
            final otherPropType = ctx.unwrapNonUnionAlias(
              otherProp.type.nonNull,
            );
            final sameClass =
                otherPropType is ClassType &&
                otherPropType.ref.name == subCls.name;
            if (!sameClass) {
              final subReqProps = ctx
                  .allProperties(subCls)
                  .where((p) => !p.optional)
                  .toList(growable: false);
              if (subReqProps.isNotEmpty) {
                final fieldAccess = mapVal
                    .index(literalString(req.name))
                    .accept(emitter)
                    .toString();
                final castField = '($fieldAccess as Map<String, dynamic>)';
                final keyChecks = [
                  for (final sr in subReqProps)
                    "$castField.containsKey('${sr.name}')",
                ].join(' && ');
                cond = cond.and(
                  CodeExpression(
                    Code(
                      '($fieldAccess is ${subCls.name} || '
                      '($fieldAccess is Map<String, dynamic> && $keyChecks))',
                    ),
                  ),
                );
              }
            }
          }
        }

        // 2) Exclude optional keys that belong exclusively to the sibling
        //    (e.g. `data` on WorkspaceSymbol, `deprecated` on
        //    SymbolInformation).
        for (final e in otherProps.entries) {
          if (e.value.optional &&
              !myAllProps.containsKey(e.key) &&
              excludedOpt.add(e.key)) {
            cond = cond.and(
              mapVal.property('containsKey').call([
                literalString(e.key),
              ]).negate(),
            );
          }
        }
      }
    }

    return cond;
  }

  Expression _nullSafeCast(
    Expression val,
    Reference typeRef,
    UnionType? parentUnion,
  ) {
    final hasNull =
        parentUnion != null && CodegenContext.unionHasNull(parentUnion);
    final isValueRef = val is Reference && val.symbol == 'value';

    if (isValueRef && !hasNull) {
      return val.asA(typeRef);
    }

    return val.nullChecked.asA(typeRef);
  }
}
