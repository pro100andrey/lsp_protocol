part of 'codegen_type.dart';

/// Code generation utilities for casting/decoding JSON values to resolved Dart
/// types during deserialization.
extension ResolvedTypeCodegenX on ResolvedType {
  static TypeReference _listOf(Reference type) => TypeReference(
    (b) => b
      ..symbol = 'List'
      ..types.add(type),
  );

  /// Generates a cast expression converting a JSON value to this
  /// [ResolvedType], guarded by `is$capSuffix`.
  Spec castExpression(
    Reference typeRef,
    String capSuffix,
    Expression val,
    CodegenContext ctx,
  ) {
    final actual = nonNull;
    final typeName = dartTypeName(actual);

    return switch (actual) {
      DartCoreType() => _castDartCore(val, typeName, capSuffix),
      ClassType(:final ref) => _castUnion(
        val,
        refer(ref.name),
        () => refer(ref.name).newInstanceNamed('fromJson', [
          val.bareAsA(jsonMapRef),
        ]),
        capSuffix,
      ),
      // Open enums are extension types erased to their representation primitive
      // — never emit `value is OpenEnum`.
      EnumType(:final ref) when ref.supportsCustomValues =>
        refer('is$capSuffix').conditional(
          refer(ref.name).newInstanceNamed('fromJson', [val]),
          literalNull,
        ),
      EnumType(:final ref) => _castUnion(
        val,
        refer(ref.name),
        () => refer(
          ref.name,
        ).property('decode').call([val.bareAsA(refer(ref.valueType))]),
        capSuffix,
      ),
      AliasType(:final ref) => _castAlias(val, ref, capSuffix, ctx),
      ListType(:final element) => _castList(val, element, capSuffix, ctx),
      MapType() => _castSimple(val, capSuffix, jsonMapRef),
      InlineRecord(:final fields) => _castInlineRecord(
        val,
        fields,
        capSuffix,
        ctx,
      ),
      TupleType(:final items) => _castTuple(val, items, capSuffix, ctx),
      _ => _castSimple(val, capSuffix, refer(typeName)),
    };
  }

  Expression _castDartCore(Expression val, String typeName, String capSuffix) {
    if (typeName == 'Null') {
      return literalNull;
    }

    final typeRef = refer(typeName);
    return refer('is$capSuffix').conditional(val.bareAsA(typeRef), literalNull);
  }

  /// Generates a runtime check + fallback conversion for real (non-erased)
  /// Dart classes and closed enums.
  Expression _castUnion(
    Expression val,
    Reference ref,
    Expression Function() conversion,
    String capSuffix,
  ) => val
      .isA(ref)
      .conditional(
        val.bareAsA(ref),
        refer('is$capSuffix').conditional(conversion(), literalNull),
      );

  /// Generates a cast expression for alias types.
  ///
  /// Union and open-enum `extension type`s are erased at runtime to `Object` /
  /// `Object?` / primitive types, so `value is AliasName` would always be
  /// `true` and corrupt sibling variants (e.g. `HoverContents.asMarkedString`
  /// wrapping a `MarkupContent` map). Always guard erased types strictly with
  /// `is$capSuffix`.
  Expression _castAlias(
    Expression val,
    ResolvedAlias ref,
    String capSuffix,
    CodegenContext ctx,
  ) {
    final aliasRef = refer(ref.name);
    if (ctx.sealedUnionNames.contains(ref.name) ||
        (ctx.enumMap[ref.name]?.supportsCustomValues ?? false)) {
      return refer('is$capSuffix').conditional(
        aliasRef.newInstanceNamed('fromJson', [val]),
        literalNull,
      );
    }
    final target = ctx.unwrapNonUnionAlias(AliasType(ref: ref));
    if (target case ClassType(ref: final classRef)) {
      return _castUnion(
        val,
        aliasRef,
        () => refer(classRef.name).newInstanceNamed('fromJson', [
          val.bareAsA(jsonMapRef),
        ]),
        capSuffix,
      );
    }
    return _castSimple(val, capSuffix, aliasRef);
  }

  Expression _castSimple(Expression val, String capSuffix, Reference typeRef) =>
      refer('is$capSuffix').conditional(val.bareAsA(typeRef), literalNull);

  /// Generates a cast expression for list types, avoiding `is List<Alias>` for
  /// erased extension-type elements and recursively decoding element types.
  Expression _castList(
    Expression val,
    ResolvedType element,
    String capSuffix,
    CodegenContext ctx,
  ) {
    final elActual = element.nonNull;
    final unwrappedEl = ctx.unwrapNonUnionAlias(elActual);
    final elName = dartTypeName(element);

    return switch (unwrappedEl) {
      ClassType() => _castListBlock(
        val,
        refer(elName),
        (e) => _decodeNestedValue(element, e, ctx),
        capSuffix,
        isErasedElement: false,
      ),
      AliasType(:final ref)
          when ctx.sealedUnionNames.contains(ref.name) ||
              ctx.scalarUnionNames.contains(ref.name) =>
        _castListBlock(
          val,
          refer(ref.name),
          (e) => _decodeNestedValue(element, e, ctx),
          capSuffix,
          isErasedElement: true,
        ),
      EnumType(:final ref) when ref.supportsCustomValues => _castListBlock(
        val,
        refer(ref.name),
        (e) => _decodeNestedValue(element, e, ctx),
        capSuffix,
        isErasedElement: true,
      ),
      EnumType() => _castListBlock(
        val,
        refer(elName),
        (e) => _decodeNestedValue(element, e, ctx),
        capSuffix,
        isErasedElement: false,
      ),
      ListType() => _castListBlock(
        val,
        refer(elName),
        (e) => _decodeNestedValue(element, e, ctx),
        capSuffix,
        isErasedElement: true,
      ),
      InlineRecord() => _castListBlock(
        val,
        refer(elName),
        (e) => _decodeNestedValue(element, e, ctx),
        capSuffix,
        isErasedElement: true,
      ),
      _ => refer('is$capSuffix').conditional(
        val
            .asA(refer('List'))
            .property('cast')
            .call([], {}, [refer(elName)])
            .property('toList')
            .call([]),
        literalNull,
      ),
    };
  }

  Expression _castListBlock(
    Expression val,
    Reference elRef,
    Expression Function(Expression e) convert,
    String capSuffix, {
    required bool isErasedElement,
  }) {
    final mapExpr = _listMapExpr(val, convert);
    if (isErasedElement) {
      return refer('is$capSuffix').conditional(mapExpr, literalNull);
    }
    final listTypeRef = _listOf(elRef);
    return val
        .isA(listTypeRef)
        .conditional(
          val.bareAsA(listTypeRef),
          refer('is$capSuffix').conditional(mapExpr, literalNull),
        );
  }

  Expression _listMapExpr(
    Expression val,
    Expression Function(Expression e) convert, {
    int depth = 0,
  }) {
    final emitter = DartEmitter.scoped(useNullSafetySyntax: true);
    final loopVar = depth == 0 ? 'e' : 'e$depth';
    final valCode = val.accept(emitter).toString();
    final castVal = val is Reference
        ? '$valCode as List'
        : '($valCode) as List';
    final bodyCode = convert(refer(loopVar)).accept(emitter).toString();
    return CodeExpression(Code('[for (final $loopVar in $castVal) $bodyCode]'));
  }

  /// Recursively decodes a single nested JSON value [expr] into [type].
  Expression _decodeNestedValue(
    ResolvedType type,
    Expression expr,
    CodegenContext ctx, {
    bool optional = false,
    int depth = 0,
  }) {
    final isNullable = optional || type is NullableType;
    final actual = type.nonNull;

    Expression wrapNullable(Expression nonNullExpr) => isNullable
        ? expr.notEqualTo(literalNull).conditional(nonNullExpr, literalNull)
        : nonNullExpr;

    return switch (actual) {
      ClassType(:final ref) => (() {
        final classRef = refer(ref.name);
        final fromJson = classRef.newInstanceNamed('fromJson', [
          expr.bareAsA(jsonMapRef),
        ]);
        final castOrCreate = expr
            .isA(classRef)
            .conditional(
              expr is Reference ? expr : expr.bareAsA(classRef),
              fromJson,
            );
        return wrapNullable(castOrCreate);
      })(),
      EnumType(:final ref) when ref.supportsCustomValues => wrapNullable(
        refer(ref.name).newInstanceNamed('fromJson', [expr]),
      ),
      EnumType(:final ref) => (() {
        final enumRef = refer(ref.name);
        final decoded = enumRef.property('decode').call([
          expr.bareAsA(refer(ref.valueType)),
        ]).nullChecked;
        final castOrDecode = expr
            .isA(enumRef)
            .conditional(
              expr is Reference ? expr : expr.bareAsA(enumRef),
              decoded,
            );
        return wrapNullable(castOrDecode);
      })(),
      AliasType(:final ref) when ctx.sealedUnionNames.contains(ref.name) =>
        (() {
          final allowNull = ctx.aliasUnionHasNull(ref.name);
          final arg = allowNull ? expr : expr.bareAsA(refer('Object'));
          final constructed = refer(
            ref.name,
          ).newInstanceNamed('fromJson', [arg]);
          return isNullable && !allowNull
              ? expr
                    .notEqualTo(literalNull)
                    .conditional(constructed, literalNull)
              : constructed;
        })(),
      AliasType(:final ref)
          when ctx.enumMap[ref.name]?.supportsCustomValues ?? false =>
        wrapNullable(refer(ref.name).newInstanceNamed('fromJson', [expr])),
      AliasType(:final ref) => _decodeNestedValue(
        ctx.aliasMap[ref.name]?.type ?? ref.type,
        expr,
        ctx,
        optional: isNullable,
        depth: depth,
      ),
      ListType(:final element) => wrapNullable(
        _listMapExpr(
          expr,
          (e) => _decodeNestedValue(element, e, ctx, depth: depth + 1),
          depth: depth + 1,
        ),
      ),
      InlineRecord(:final fields) => (() {
        final emitter = DartEmitter();
        final fieldStrs = [
          for (final f in fields)
            '${f.name}: ${_decodeNestedValue(
              f.type,
              expr.asA(jsonMapRef).index(literalString(f.name)),
              ctx,
              optional: f.optional,
              depth: depth,
            ).accept(emitter)}',
        ];
        return wrapNullable(CodeExpression(Code('(${fieldStrs.join(', ')})')));
      })(),
      _ => (() {
        final needsNullable = isNullable && actual.dartNameOrNull != 'Object?';
        final target = '${dartTypeName(actual)}${needsNullable ? '?' : ''}';
        return expr.bareAsA(refer(target));
      })(),
    };
  }

  Code _castInlineRecord(
    Expression val,
    List<ResolvedProperty> fields,
    String capSuffix,
    CodegenContext ctx,
  ) {
    final emitter = DartEmitter();
    final mapVar = refer('map');
    final mapDecl = fields.isNotEmpty
        ? declareFinal('map').assign(val.bareAsA(jsonMapRef)).statement
        : null;

    final fieldExprs = <String>[
      for (final f in fields)
        '${f.name}: ${_decodeNestedValue(
          f.type,
          mapVar.index(literalString(f.name)),
          ctx,
          optional: f.optional,
        ).accept(emitter)}',
    ];

    final recordCode = Code('return (${fieldExprs.join(', ')});');
    return Block.of([
      ifStatement(
        refer('is$capSuffix'),
        .of([?mapDecl, recordCode]),
      ),
      literalNull.returned.statement,
    ]);
  }

  Code _castTuple(
    Expression val,
    List<ResolvedType> items,
    String capSuffix,
    CodegenContext ctx,
  ) {
    final listVar = refer('list');
    final listDecl = declareFinal(
      'list',
    ).assign(val.bareAsA(refer('List'))).statement;
    final emitter = DartEmitter();

    final positionalExprs = <String>[
      for (var i = 0; i < items.length; i++)
        _decodeNestedValue(
          items[i],
          listVar.index(literalNum(i)),
          ctx,
        ).accept(emitter).toString(),
    ];

    final recordCode = Code('return (${positionalExprs.join(', ')});');
    return Block.of([
      ifStatement(refer('is$capSuffix'), .of([listDecl, recordCode])),
      literalNull.returned.statement,
    ]);
  }

  /// Converts a [ResolvedType] to its Dart type name as a String.
  static String dartTypeName(ResolvedType type) => switch (type) {
    DartCoreType(:final dartName) => dartName,
    ClassType(:final ref) => ref.name,
    EnumType(:final ref) => ref.name,
    AliasType(:final ref) => ref.name,
    ListType(:final element) => 'List<${dartTypeName(element)}>',
    MapType(:final key, :final value) =>
      'Map<${dartTypeName(key)}, ${dartTypeName(value)}>',
    NullableType(:final inner) => '${dartTypeName(inner)}?',
    UnionType() => 'Object',
    TupleType(:final items) => '(${items.map(dartTypeName).join(', ')})',
    StringLiteralType() => 'String',
    InlineRecord(:final fields) =>
      fields.isEmpty
          ? 'Object'
          : '({${fields.map((f) {
              final t = dartTypeName(f.type);
              final opt = f.optional && !t.endsWith('?') ? '?' : '';
              return '$t$opt ${f.name}';
            }).join(', ')}})',
  };
}

extension on ResolvedType {
  String? get dartNameOrNull => switch (this) {
    DartCoreType(:final dartName) => dartName,
    _ => null,
  };
}
