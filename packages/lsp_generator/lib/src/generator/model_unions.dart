part of 'model_generator.dart';

/// Extension providing union type generation capabilities for [ModelGenerator],
/// including variant constructors, safe type-check/cast getters, and
/// exhaustive `when` / `maybeWhen` matching.
extension ModelGeneratorUnions on ModelGenerator {
  Spec _buildExtensionTypeUnion(
    String name,
    UnionType ut, {
    String? deprecated,
    List<String> docs = const [],
  }) => ExtensionType((b) {
    final hasNull = CodegenContext.unionHasNull(ut);
    final representationType = hasNull ? refer('Object?') : refer('Object');
    final variants = _resolveVariants(ut, name);

    _addExtensionTypeStructure(b, name, representationType, deprecated);
    _addExtensionTypeAnnotations(b, docs, deprecated);
    _addExtensionTypeFromJson(b, name, representationType, deprecated);
    _addExtensionTypeVariantConstructors(b, name, variants, deprecated);
    _addExtensionTypeToJson(b, representationType);
    _addExtensionTypeVariantGetters(b, name, ut, variants, representationType);
    _addExtensionTypeWhenMethods(b, name, variants, deprecated);
  });

  void _addExtensionTypeStructure(
    ExtensionTypeBuilder b,
    String name,
    Reference representationType,
    String? deprecated,
  ) => b
    ..name = name
    ..constant = true
    ..primaryConstructorName = '_'
    ..representationDeclaration = .new(
      (r) {
        r
          ..name = 'value'
          ..declaredRepresentationType = representationType;
        if (deprecated != null) {
          r.annotations.add(
            refer('Deprecated').call([literalString(deprecated)]),
          );
        }
      },
    );

  void _addExtensionTypeAnnotations(
    ExtensionTypeBuilder b,
    List<String> docs,
    String? deprecated,
  ) {
    b.docs.addAll(docs);
    if (deprecated != null) {
      b.annotations.add(refer('Deprecated').call([literalString(deprecated)]));
    }
  }

  void _addExtensionTypeFromJson(
    ExtensionTypeBuilder b,
    String name,
    Reference representationType,
    String? deprecated,
  ) => b.constructors.add(
    .new(
      (b) {
        b
          ..factory = true
          ..constant = true
          ..name = 'fromJson'
          ..requiredParameters.add(
            .new(
              (b) => b
                ..name = 'json'
                ..type = representationType,
            ),
          )
          ..redirect = refer('$name._');

        if (deprecated != null) {
          b.annotations.add(
            refer('Deprecated').call([literalString(deprecated)]),
          );
        }
      },
    ),
  );

  void _addExtensionTypeVariantConstructors(
    ExtensionTypeBuilder b,
    String name,
    List<_UnionVariant> variants,
    String? deprecated,
  ) {
    for (final v in variants) {
      final isNullType =
          v.type is DartCoreType && (v.type as DartCoreType).dartName == 'Null';

      if (v.type case InlineRecord(:final fields)) {
        b.constructors.add(
          _buildInlineRecordConstructor(
            name,
            fields,
            v.memberName,
            deprecated,
          ),
        );
      } else {
        b.constructors.add(
          _buildVariantConstructor(
            name,
            v.type,
            v.memberName,
            isNullType,
            deprecated,
          ),
        );
      }
    }
  }

  Constructor _buildInlineRecordConstructor(
    String name,
    List<ResolvedProperty> fields,
    String constructorName,
    String? deprecated,
  ) => Constructor((b) {
    b
      ..factory = true
      ..name = constructorName;
    if (deprecated != null) {
      b.annotations.add(refer('Deprecated').call([literalString(deprecated)]));
    }

    final sortedFields = sortByRequired(fields, (f) => !f.optional);
    for (final f in sortedFields) {
      b.optionalParameters.add(
        .new(
          (p) => p
            ..name = f.name
            ..type = toRef(f.type, nullable: f.optional)
            ..named = true
            ..required = !f.optional,
        ),
      );
    }

    final mapEntries = <String>[];
    for (final f in fields) {
      final wireExpr = f.type
          .toWireExpression(refer(f.name), _ctx, nullable: f.optional)
          .accept(DartEmitter())
          .toString();
      if (f.optional) {
        mapEntries.add("'${f.name}': ?$wireExpr");
      } else {
        mapEntries.add("'${f.name}': $wireExpr");
      }
    }

    final constructorPrefix = fields.isEmpty ? 'const $name._' : '$name._';
    b
      ..lambda = true
      ..body = Code("$constructorPrefix({\n${mapEntries.join(',\n')}\n})");
  });

  Constructor _buildVariantConstructor(
    String name,
    ResolvedType item,
    String constructorName,
    bool isNullType,
    String? deprecated,
  ) {
    final wireExpr = isNullType
        ? null
        : item.toWireExpression(refer('value'), _ctx);
    final isSimpleRedirect =
        !isNullType && wireExpr is Reference && wireExpr.symbol == 'value';

    return .new((b) {
      b
        ..factory = true
        ..name = constructorName;
      if (deprecated != null) {
        b.annotations.add(
          refer('Deprecated').call([literalString(deprecated)]),
        );
      }

      if (!isNullType) {
        b.requiredParameters.add(
          .new(
            (p) => p
              ..name = 'value'
              ..type = toRef(item),
          ),
        );
      }

      if (isSimpleRedirect) {
        b
          ..constant = true
          ..redirect = refer('$name._');
      } else {
        final arg = isNullType ? literalNull : wireExpr!;
        final constructorRefer = isNullType
            ? refer('const $name._')
            : refer('$name._');
        b
          ..lambda = true
          ..body = constructorRefer.call([arg]).code;
      }
    });
  }

  void _addExtensionTypeToJson(
    ExtensionTypeBuilder b,
    Reference representationType,
  ) => b.methods.add(
    .new(
      (b) => b
        ..name = 'toJson'
        ..returns = representationType
        ..lambda = true
        ..body = refer('value').code,
    ),
  );

  void _addExtensionTypeVariantGetters(
    ExtensionTypeBuilder b,
    String name,
    UnionType ut,
    List<_UnionVariant> variants,
    Reference representationType,
  ) {
    final structs = variants
        .map((v) => v.type)
        .where((t) => t is ClassType || t is InlineRecord)
        .toList(growable: false);

    final structChecks = _ctx.findStructDiscriminator(structs);

    for (final v in variants) {
      final typeRef = toRef(v.type);
      final checkExpr = v.type.checkExpression(
        refer('value'),
        _ctx,
        structChecks,
        ut,
      );
      final val = representationType.symbol == 'Object?'
          ? const CodeExpression(.new('value!'))
          : refer('value');
      final castExpr = v.type.castExpression(typeRef, v.capSuffix, val, _ctx);

      b.methods.add(
        .new(
          (b) => b
            ..name = 'is${v.capSuffix}'
            ..returns = refer('bool')
            ..type = .getter
            ..lambda = true
            ..body = checkExpr.code,
        ),
      );

      final isNullType = typeRef.symbol == 'Null';
      final nullableTypeRef = isNullType
          ? refer('Object?')
          : (typeRef is TypeReference
                ? typeRef.rebuild((b) => b.isNullable = true)
                : (typeRef is RecordType
                      ? typeRef.rebuild((b) => b.isNullable = true)
                      : typeRef));

      b.methods.add(
        .new(
          (b) => b
            ..name = 'as${v.capSuffix}'
            ..returns = nullableTypeRef
            ..type = .getter
            ..lambda = castExpr is Expression
            ..body = castExpr is Expression ? castExpr.code : castExpr as Code,
        ),
      );
    }
  }

  /// Generates exhaustive `when<T>` and partial `maybeWhen<T>` pattern
  /// matching methods on the union extension type.
  void _addExtensionTypeWhenMethods(
    ExtensionTypeBuilder b,
    String name,
    List<_UnionVariant> variants,
    String? deprecated,
  ) {
    final emitter = DartEmitter.scoped(useNullSafetySyntax: true);

    // Sort matching order from most-specific to least-specific so e.g. `null`
    // matches first, real classes (such as NotebookCellTextDocumentFilter)
    // match before union aliases (such as TextDocumentFilter), and fallback
    // Map/else variants match last.
    int matchPriority(_UnionVariant v) => switch (v.type.nonNull) {
      DartCoreType(dartName: 'Null') => 0,
      ClassType() => 1,
      InlineRecord(:final fields) when fields.isNotEmpty => 2,
      EnumType() => 3,
      TupleType() => 4,
      DartCoreType(:final dartName) when dartName != 'Object?' => 5,
      ListType() => 6,
      AliasType() => 7,
      MapType() => 8,
      InlineRecord() => 9, // empty record `{}`
      _ => 10,
    };

    final ordered = [...variants]
      ..sort((a, b) => matchPriority(a).compareTo(matchPriority(b)));

    String callbackType(_UnionVariant v) {
      final isNull =
          v.type is DartCoreType && (v.type as DartCoreType).dartName == 'Null';
      final isEmptyRecord =
          v.type is InlineRecord && (v.type as InlineRecord).fields.isEmpty;
      if (isNull || isEmptyRecord) {
        return 'R Function()';
      }
      final refStr = toRef(v.type).accept(emitter);
      return 'R Function($refStr value)';
    }

    // when<R>
    final whenBody = StringBuffer();
    for (final v in ordered) {
      final isNull =
          v.type is DartCoreType && (v.type as DartCoreType).dartName == 'Null';
      final isEmptyRecord =
          v.type is InlineRecord && (v.type as InlineRecord).fields.isEmpty;
      if (isNull) {
        whenBody.writeln('if (is${v.capSuffix}) { return ${v.memberName}(); }');
      } else if (isEmptyRecord) {
        whenBody.writeln('if (is${v.capSuffix}) { return ${v.memberName}(); }');
      } else {
        whenBody.writeln(
          'if (as${v.capSuffix} case final v?) { return ${v.memberName}(v); }',
        );
      }
    }
    whenBody.writeln(
      "throw FormatException('Invalid $name union value: \$value');",
    );

    b.methods.add(
      Method((m) {
        m
          ..name = 'when'
          ..docs.add(
            '/// Exhaustively matches this `$name` union against all '
            'variants.',
          )
          ..types.add(refer('R'))
          ..returns = refer('R')
          ..optionalParameters.addAll([
            for (final v in variants)
              Parameter(
                (p) => p
                  ..name = v.memberName
                  ..named = true
                  ..required = true
                  ..type = refer(callbackType(v)),
              ),
          ])
          ..body = Code(whenBody.toString());
        if (deprecated != null) {
          m.annotations.add(
            refer('Deprecated').call([literalString(deprecated)]),
          );
        }
      }),
    );

    // maybeWhen<R>
    final maybeBody = StringBuffer();
    for (final v in ordered) {
      final isNull =
          v.type is DartCoreType && (v.type as DartCoreType).dartName == 'Null';
      final isEmptyRecord =
          v.type is InlineRecord && (v.type as InlineRecord).fields.isEmpty;
      if (isNull || isEmptyRecord) {
        maybeBody.writeln(
          'if (is${v.capSuffix}) { '
          'return ${v.memberName} != null ? ${v.memberName}() : orElse(); '
          '}',
        );
      } else {
        maybeBody.writeln(
          'if (as${v.capSuffix} case final v?) { '
          'return ${v.memberName} != null ? ${v.memberName}(v) : orElse(); '
          '}',
        );
      }
    }
    maybeBody.writeln('return orElse();');

    b.methods.add(
      Method((m) {
        m
          ..name = 'maybeWhen'
          ..docs.add(
            '/// Matches this `$name` union against the provided callbacks,\n'
            '/// falling back to [orElse].',
          )
          ..types.add(refer('R'))
          ..returns = refer('R')
          ..optionalParameters.addAll([
            Parameter(
              (p) => p
                ..name = 'orElse'
                ..named = true
                ..required = true
                ..type = refer('R Function()'),
            ),
            for (final v in variants)
              Parameter(
                (p) => p
                  ..name = v.memberName
                  ..named = true
                  ..type = refer('${callbackType(v)}?'),
              ),
          ])
          ..body = Code(maybeBody.toString());
        if (deprecated != null) {
          m.annotations.add(
            refer('Deprecated').call([literalString(deprecated)]),
          );
        }
      }),
    );
  }

  /// Computes unique variants for [ut], disambiguating colliding [InlineRecord]
  /// branches (such as `TextDocumentFilter` and `NotebookDocumentFilter`) by
  /// their required (non-optional) field names instead of dropping them.
  List<_UnionVariant> _resolveVariants(UnionType ut, String aliasName) {
    final rawSuffixes = [
      for (final item in ut.items) _variantSuffix(item, aliasName),
    ];

    final suffixCounts = <String, int>{};
    for (final s in rawSuffixes) {
      final cap = capitalize(s);
      suffixCounts[cap] = (suffixCounts[cap] ?? 0) + 1;
    }

    final variants = <_UnionVariant>[];
    final seenSuffixes = <String>{};

    for (var i = 0; i < ut.items.length; i++) {
      final item = ut.items[i];
      var suffix = rawSuffixes[i];
      final cap = capitalize(suffix);

      if (suffixCounts[cap]! > 1) {
        if (item case InlineRecord(:final fields)) {
          final requiredFields = fields.where((f) => !f.optional).toList();
          if (requiredFields.isNotEmpty) {
            suffix = requiredFields.map((f) => capitalize(f.name)).join();
          }
        }
      }

      final finalCap = capitalize(suffix);
      if (seenSuffixes.add(finalCap)) {
        var memberName = toLowerCamelCase(suffix);
        if (reservedDartKeywords.contains(memberName)) {
          memberName = '${memberName}Value';
        }
        variants.add((
          type: item,
          capSuffix: finalCap,
          memberName: memberName,
        ));
      }
    }

    return variants;
  }

  String _variantSuffix(ResolvedType item, String aliasName) {
    final actual = item.nonNull;

    return switch (actual) {
      DartCoreType(:final dartName) => switch (dartName) {
        'int' => 'Int',
        'String' => 'String',
        'bool' => 'Bool',
        'double' => 'Double',
        _ => dartName,
      },
      ClassType(:final ref) => _stripAliasPrefix(ref.name, aliasName),
      AliasType(:final ref) => _stripAliasPrefix(ref.name, aliasName),
      EnumType(:final ref) => _stripAliasPrefix(ref.name, aliasName),
      ListType(:final element) => '${_variantSuffix(element, aliasName)}List',
      MapType() => 'Map',
      InlineRecord(:final fields) =>
        fields.isEmpty ? 'Empty' : fields.map((f) => capitalize(f.name)).join(),
      TupleType() => 'Tuple',
      _ => 'Unknown',
    };
  }

  String _stripAliasPrefix(String name, String aliasName) =>
      name.startsWith(aliasName) && name.length > aliasName.length
      ? name.substring(aliasName.length)
      : name;
}

typedef _UnionVariant = ({
  ResolvedType type,
  String capSuffix,
  String memberName,
});
