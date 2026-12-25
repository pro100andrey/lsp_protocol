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
          (ctx.enumMap[ref.name]?.supportsCustomValues ?? false),
    EnumType(:final ref) => ref.supportsCustomValues,
    _ => false,
  };

  /// Returns true if this type is a closed enum (without custom values).
  bool isClosedEnum(CodegenContext ctx) => switch (nonNull) {
    EnumType(:final ref) => !ref.supportsCustomValues,
    AliasType(:final ref) => switch (ctx.enumMap[ref.name]) {
      final en? => !en.supportsCustomValues,
      null => false,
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
      ResolvedType resolveAlias(ResolvedType t) => switch (t.nonNull) {
        AliasType(:final ref) => ctx.aliasMap[ref.name]?.type ?? t.nonNull,
        _ => t.nonNull,
      };

      final hasMultipleLists =
          parentUnion.items.where((t) => resolveAlias(t) is ListType).length >
          1;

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

        return isList.and(isEmpty.or(elementCheck));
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
  /// properties from `extends$` and `mixins$` — and checks exact values for
  /// required [StringLiteralType] fields.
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
