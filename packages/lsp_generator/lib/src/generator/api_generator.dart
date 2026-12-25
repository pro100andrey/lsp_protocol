import 'package:code_builder/code_builder.dart';

import '../../lsp_generator.dart' show ResolveResult;
import '../models/protocol.dart';
import '../models/resolved_type.dart';
import 'codegen_type.dart';
import 'generator_helpers.dart';
import 'side_config.dart';
import 'type_ref_helpers.dart';

export 'side_config.dart' show SideConfig;

/// Generates LSP API classes (handlers, senders, proxy) for one side.
///
/// Side-specific details (client/server naming, message directions, etc.) come
/// from the injected [SideConfig]; this class handles grouping methods by
/// namespace, resolving types, and producing the AST [Library] via [buildApi].
final class ApiGenerator {
  ApiGenerator(this.resolved, this.config) : _ctx = CodegenContext(resolved) {
    requestMethods = {
      for (final e in dartNames(_ctx.state.requests, (r) => r.method).entries)
        e.key.method: e.value,
    };

    notificationMethods = {
      for (final e in dartNames(
        _ctx.state.notifications,
        (n) => n.method,
      ).entries)
        e.key.method: e.value,
    };
  }

  final ResolveResult resolved;
  final CodegenContext _ctx;
  final SideConfig config;

  late final Map<String, String> requestMethods;
  late final Map<String, String> notificationMethods;

  // Side-specific values, delegated to [config].

  String get side => config.side;
  String get otherSide => config.otherSide;
  String get proxyName => config.proxyName;
  String get proxyExampleAccess => config.proxyExampleAccess;
  String get proxyExampleType => config.proxyExampleType;
  String get proxyExampleDocsCall => config.proxyExampleDocsCall;
  MessageDirection get handlerDirection => config.handlerDirection;
  MessageDirection get senderDirection => config.senderDirection;
  Reference handlerMethodReturns(bool isNotification) =>
      config.handlerMethodReturns(isNotification);

  /// Builds the complete [Library] AST containing the proxy, handler, and
  /// sender extension types for all namespaces.
  Library buildApi() {
    final groups = groupByNamespace(
      handlerDir: handlerDirection,
      senderDir: senderDirection,
    );

    final specs = <Spec>[
      _buildProxy(groups.senderGroups.keys),
      ...groups.handlerGroups.entries.map(
        (e) => _buildHandlerClass(e.key, e.value),
      ),
      ...groups.senderGroups.entries.map(
        (e) => _buildSenderClass(e.key, e.value),
      ),
    ];

    final allEntries = [
      ...groups.handlerGroups.values.expand((e) => e),
      ...groups.senderGroups.values.expand((e) => e),
    ];
    final needsScalarUnions = allEntries.any(
      (e) =>
          _referencesScalarUnion(e.params) || _referencesScalarUnion(e.result),
    );

    return Library(
      (b) => b
        ..comments.addAll(['GENERATED — do not edit.'])
        ..directives.addAll([
          .import('dart:async'),
          .import('../../connection/cancellation_token.dart'),
          .import('../../connection/lsp_connection.dart'),
          .import('../../connection/lsp_exception.dart'),
          .import('../../connection/lsp_request.dart'),
          .import('../../connection/params_parser.dart'),
          if (needsScalarUnions) .import('../models/scalar_unions.dart'),
          .import('../models/structures.dart'),
          .import('../models/unions.dart'),
        ])
        ..body.addAll(specs),
    );
  }

  bool _referencesScalarUnion(ResolvedType? type) => switch (type) {
    null => false,
    AliasType(:final ref) => _ctx.scalarUnionNames.contains(ref.name),
    ListType(:final element) => _referencesScalarUnion(element),
    MapType(:final key, :final value) =>
      _referencesScalarUnion(key) || _referencesScalarUnion(value),
    NullableType(:final inner) => _referencesScalarUnion(inner),
    TupleType(:final items) => items.any(_referencesScalarUnion),
    InlineRecord(:final fields) => fields.any(
      (f) => _referencesScalarUnion(f.type),
    ),
    UnionType(:final items) => items.any(_referencesScalarUnion),
    _ => false,
  };

  GroupedMethods groupByNamespace({
    required MessageDirection handlerDir,
    required MessageDirection senderDir,
  }) {
    final handlerGroups = <String, List<MethodEntry>>{};
    final senderGroups = <String, List<MethodEntry>>{};

    void addTo(
      Map<String, List<MethodEntry>> map,
      String method,
      ResolvedType? params,
      ResolvedType? result, {
      required bool isNotification,
    }) {
      final (ns, dartName) = namespacedMethod(method);
      map
          .putIfAbsent(ns, () => [])
          .add(
            MethodEntry(
              wireMethod: method,
              dartName: dartName,
              params: params,
              result: result,
              isNotification: isNotification,
            ),
          );
    }

    void process(
      String method,
      MessageDirection dir,
      ResolvedType? params,
      ResolvedType? result, {
      required bool isNotification,
    }) {
      if (dir == handlerDir || dir == .both) {
        addTo(
          handlerGroups,
          method,
          params,
          result,
          isNotification: isNotification,
        );
      }
      if (dir == senderDir || dir == .both) {
        addTo(
          senderGroups,
          method,
          params,
          result,
          isNotification: isNotification,
        );
      }
    }

    for (final req in _ctx.state.requests) {
      process(
        req.method,
        req.messageDirection,
        req.params,
        req.result,
        isNotification: false,
      );
    }

    for (final notif in _ctx.state.notifications) {
      process(
        notif.method,
        notif.messageDirection,
        notif.params,
        null,
        isNotification: true,
      );
    }

    return .new(
      handlerGroups: handlerGroups,
      senderGroups: senderGroups,
    );
  }

  String resultTypeName(ResolvedType? result, String wireMethod) {
    if (result == null) {
      return 'void';
    }

    final actual = result.nonNull;
    if (actual case DartCoreType(dartName: 'Null')) {
      return 'void';
    }

    if (isRequestResultUnion(result)) {
      final unionName = requestResultUnionName(wireMethod);
      return result is NullableType ? '$unionName?' : unionName;
    }

    return ResolvedTypeCodegenX.dartTypeName(result);
  }

  String paramsTypeName(ResolvedType? params) {
    if (params == null) {
      return '';
    }

    final actual = params.nonNull;
    if (actual case DartCoreType(dartName: 'Null')) {
      return '';
    }

    return ResolvedTypeCodegenX.dartTypeName(params);
  }

  String handlerFunctionType({
    required String paramsType,
    required String resultType,
    required bool isNotification,
  }) {
    final returnType = isNotification
        ? 'FutureOr<void>'
        : 'FutureOr<$resultType>';
    final param = paramsType.isNotEmpty ? '$paramsType params' : '';
    final comma = param.isNotEmpty ? ', ' : '';

    return '$returnType Function($param${comma}LspRequest context)';
  }

  /// Generates wire-encoding return statements for a handler body driven
  /// directly by [ResolvedType] instead of string parsing.
  List<Code> _encodeResultStatements(
    ResolvedType resultType,
    Expression handlerExpr,
  ) {
    final isNullable = resultType is NullableType;
    final actual = resultType.nonNull;

    return switch (actual) {
      DartCoreType(
        dartName: 'Object?' ||
            'Object' ||
            'String' ||
            'int' ||
            'double' ||
            'bool',
      ) =>
        [
          handlerExpr.returned.statement,
        ],
      ListType(:final element) => [
        declareFinal('result').assign(handlerExpr.awaited).statement,
        _encodeListExpr(
          refer('result'),
          element,
          isNullable: isNullable,
        ).returned.statement,
      ],
      MapType() => [handlerExpr.returned.statement],
      _ => [
        declareFinal('result').assign(handlerExpr.awaited).statement,
        _encodeValueExpr(
          actual,
          refer('result'),
          isNullable: isNullable,
        ).returned.statement,
      ],
    };
  }

  Expression _encodeValueExpr(
    ResolvedType actual,
    Expression expr, {
    required bool isNullable,
  }) {
    if (actual.hasToJson(_ctx) || actual is UnionType) {
      return isNullable
          ? expr.nullSafeProperty('toJson').call([])
          : expr.property('toJson').call([]);
    }
    if (actual.isClosedEnum(_ctx)) {
      return isNullable
          ? expr.nullSafeProperty('value')
          : expr.property('value');
    }
    return expr;
  }

  Expression _encodeListExpr(
    Expression expr,
    ResolvedType element, {
    required bool isNullable,
    int depth = 0,
  }) {
    final elActual = element.nonNull;
    final needsDynamicToJson =
        elActual is UnionType ||
        (elActual is DartCoreType &&
            (elActual.dartName == 'Object' || elActual.dartName == 'Object?'));
    final needsToJson = elActual.hasToJson(_ctx);
    final needsValue = elActual.isClosedEnum(_ctx);

    if (!needsDynamicToJson && !needsToJson && !needsValue) {
      return expr;
    }

    final emitter = DartEmitter.scoped(useNullSafetySyntax: true);
    final exprCode = expr.accept(emitter).toString();
    final loopVar = depth == 0 ? 'e' : 'e$depth';
    final nullSafe = element is NullableType ? '?' : '';
    final itemCode = needsDynamicToJson
        ? '($loopVar as dynamic)$nullSafe.toJson()'
        : (needsToJson
              ? '$loopVar$nullSafe.toJson()'
              : '$loopVar$nullSafe.value');
    final listCode = '[for (final $loopVar in $exprCode) $itemCode]';
    return CodeExpression(
      Code(isNullable ? '$exprCode == null ? null : $listCode' : listCode),
    );
  }

  /// Generates wire-decoding return statements for a sender body driven
  /// directly by [ResolvedType] instead of string parsing.
  List<Code> _decodeResultStatements(
    ResolvedType resultType,
    String wireMethod,
  ) {
    final isNullable = resultType is NullableType;
    final actual = resultType.nonNull;
    final raw = refer('raw');

    if (actual case DartCoreType(dartName: 'Null')) {
      return const [];
    }
    if (actual case DartCoreType(dartName: 'Object?' || 'Object')) {
      return [raw.returned.statement];
    }

    final decodeExpr = _decodeValueExpr(
      actual,
      raw,
      wireMethod: wireMethod,
    );

    if (isNullable) {
      return [
        raw
            .equalTo(literalNull)
            .conditional(literalNull, decodeExpr)
            .returned
            .statement,
      ];
    }
    return [decodeExpr.returned.statement];
  }

  Expression _decodeValueExpr(
    ResolvedType actual,
    Expression expr, {
    String? wireMethod,
    int depth = 0,
  }) => switch (actual) {
    DartCoreType(dartName: 'Object?' || 'Object') => expr,
    DartCoreType(:final dartName) => expr.bareAsA(refer(dartName)),
    UnionType() => (() {
      final unionName = requestResultUnionName(wireMethod!);
      final allowNull = CodegenContext.unionHasNull(actual);
      return refer(unionName).newInstanceNamed('fromJson', [
        expr.bareAsA(refer(allowNull ? 'Object?' : 'Object')),
      ]);
    })(),
    ClassType(:final ref) => refer(ref.name).newInstanceNamed('fromJson', [
      expr.bareAsA(jsonMapRef),
    ]),
    EnumType(:final ref) when ref.supportsCustomValues => refer(
      ref.name,
    ).newInstanceNamed('fromJson', [expr]),
    EnumType(:final ref) => refer(
      ref.name,
    ).property('decode').call([expr.bareAsA(refer(ref.valueType))]).nullChecked,
    AliasType(:final ref) when _ctx.sealedUnionNames.contains(ref.name) => (() {
      final allowNull = _ctx.aliasUnionHasNull(ref.name);
      return refer(ref.name).newInstanceNamed('fromJson', [
        expr.bareAsA(refer(allowNull ? 'Object?' : 'Object')),
      ]);
    })(),
    AliasType(:final ref) when _ctx.enumMap[ref.name] != null => (() {
      final en = _ctx.enumMap[ref.name]!;
      return en.supportsCustomValues
          ? refer(ref.name).newInstanceNamed('fromJson', [expr])
          : refer(ref.name).property('decode').call([
              expr.bareAsA(refer(en.valueType)),
            ]).nullChecked;
    })(),
    AliasType(:final ref) => _decodeValueExpr(ref.type, expr, depth: depth),
    ListType(:final element) => _decodeListExpr(expr, element, depth: depth),
    MapType() => expr.bareAsA(jsonMapRef),
    _ => expr.bareAsA(refer(ResolvedTypeCodegenX.dartTypeName(actual))),
  };

  Expression _decodeListExpr(
    Expression expr,
    ResolvedType element, {
    int depth = 0,
  }) {
    final isElNullable = element is NullableType;
    final elActual = element.nonNull;
    final emitter = DartEmitter.scoped(useNullSafetySyntax: true);
    final exprCode = expr.accept(emitter).toString();
    final listExpr = expr is Reference
        ? '$exprCode as List'
        : '($exprCode) as List';
    final loopVar = depth == 0 ? 'e' : 'e$depth';
    final e = refer(loopVar);

    if (elActual is UnionType ||
        (elActual is DartCoreType &&
            (elActual.dartName == 'Object' ||
                elActual.dartName == 'Object?'))) {
      final castTarget =
          isElNullable ||
              (elActual is DartCoreType && elActual.dartName == 'Object?')
          ? 'Object?'
          : 'Object';
      return CodeExpression(
        Code('[for (final $loopVar in $listExpr) $loopVar as $castTarget]'),
      );
    }

    final decodedEl = isElNullable
        ? e
              .equalTo(literalNull)
              .conditional(
                literalNull,
                _decodeValueExpr(elActual, e, depth: depth + 1),
              )
        : _decodeValueExpr(elActual, e, depth: depth + 1);
    final decodedCode = decodedEl.accept(emitter).toString();

    return CodeExpression(
      Code('[for (final $loopVar in $listExpr) $decodedCode]'),
    );
  }

  Code _parseParamStatement(ResolvedType params) {
    final actual = params.nonNull;
    final paramsType = ResolvedTypeCodegenX.dartTypeName(params);
    if (actual is DartCoreType &&
        (actual.dartName == 'Object?' || actual.dartName == 'Object')) {
      return declareFinal('params').assign(refer('j')).statement;
    }
    if (actual is AliasType && _ctx.aliasUnionHasNull(actual.ref.name)) {
      return Code('final params = ${actual.ref.name}.fromJson(j);');
    }
    return Code('final params = parseParams(j, $paramsType.fromJson);');
  }

  Expression _encodeParamExpr(ResolvedType params) {
    final actual = params.nonNull;
    if (actual is DartCoreType &&
        (actual.dartName == 'Object?' || actual.dartName == 'Object')) {
      return refer('params');
    }
    return _encodeValueExpr(
      actual,
      refer('params'),
      isNullable: params is NullableType,
    );
  }

  Expression methodRef(String enumType, String wireMethod) {
    final map = enumType == 'RequestMethod'
        ? requestMethods
        : notificationMethods;
    final member = map[wireMethod];
    if (member != null) {
      return refer('').property(member);
    }

    return literalString(wireMethod, raw: wireMethod.contains(r'$'));
  }

  static String handlerClassName(String namespace) =>
      '${capitalize(namespace)}Handlers';

  static String senderClassName(String namespace) {
    final ns = namespace == r'$' || namespace == 'general'
        ? 'general'
        : namespace;
    return '${capitalize(ns)}Sender';
  }

  // AST generation

  ExtensionType _buildHandlerClass(
    String namespace,
    List<MethodEntry> entries,
  ) {
    final className = '$side${ApiGenerator.handlerClassName(namespace)}';

    return .new(
      (b) => b
        ..name = className
        ..docs.add(
          '/// Registers incoming LSP handlers for the '
          '`$namespace` namespace.',
        )
        ..representationDeclaration = .new(
          (b) => b
            ..name = '_c'
            ..declaredRepresentationType = refer('LspConnection'),
        )
        ..methods.addAll(entries.map(_buildHandlerMethod)),
    );
  }

  Method _buildHandlerMethod(MethodEntry entry) {
    final paramsType = paramsTypeName(entry.params);
    final resultType = resultTypeName(entry.result, entry.wireMethod);

    final handlerType = handlerFunctionType(
      paramsType: paramsType,
      resultType: resultType,
      isNotification: entry.isNotification,
    );

    final body = entry.isNotification
        ? _notificationHandlerBody(entry.wireMethod, entry.params, paramsType)
        : _requestHandlerBody(
            entry.wireMethod,
            entry.params,
            paramsType,
            entry.result,
            resultType,
          );

    return .new(
      (b) => b
        ..name = 'on${capitalize(entry.dartName)}'
        ..returns = handlerMethodReturns(entry.isNotification)
        ..docs.add('/// Registers handler for `${entry.wireMethod}`.')
        ..requiredParameters.add(
          .new(
            (b) => b
              ..name = 'handler'
              ..type = refer(handlerType),
          ),
        )
        ..lambda = true
        ..body = body.code,
    );
  }

  Expression _requestHandlerBody(
    String wireMethod,
    ResolvedType? params,
    String paramsType,
    ResolvedType? result,
    String resultType,
  ) {
    final hasParams = paramsType.isNotEmpty && params != null;
    final isVoidResult = resultType == 'void' || result == null;

    final statements = <Code>[
      if (hasParams) _parseParamStatement(params),
    ];
    final handlerExpr = hasParams
        ? refer('handler').call([refer('params'), refer('c')])
        : refer('handler').call([refer('c')]);

    if (isVoidResult) {
      statements
        ..add(handlerExpr.awaited.statement)
        ..add(literalNull.returned.statement);
    } else {
      statements.addAll(_encodeResultStatements(result, handlerExpr));
    }

    final needsAsync =
        isVoidResult || (resultType != 'Object?' && resultType != 'Object');

    final closure = Method(
      (b) => b
        ..modifier = needsAsync ? .async : null
        ..requiredParameters.addAll([
          .new((b) => b..name = 'j'),
          .new((b) => b..name = 'c'),
        ])
        ..body = Block.of(statements),
    ).closure;

    return refer('_c').property('registerRequestHandler').call([
      methodRef('RequestMethod', wireMethod),
      closure,
    ]);
  }

  Expression _notificationHandlerBody(
    String wireMethod,
    ResolvedType? params,
    String paramsType,
  ) {
    final hasParams = paramsType.isNotEmpty && params != null;

    final statements = <Code>[
      if (hasParams) _parseParamStatement(params),
    ];

    final handlerExpr = hasParams
        ? refer('handler').call([refer('params'), refer('c')]).awaited
        : refer('handler').call([refer('c')]).awaited;

    statements.add(handlerExpr.statement);

    final closure = Method(
      (b) => b
        ..modifier = .async
        ..requiredParameters.addAll([
          .new((b) => b..name = 'j'),
          .new((b) => b..name = 'c'),
        ])
        ..body = Block.of(statements),
    ).closure;

    return refer('_c').property('registerNotificationHandler').call([
      methodRef('NotificationMethod', wireMethod),
      closure,
    ]);
  }

  ExtensionType _buildSenderClass(String namespace, List<MethodEntry> entries) {
    final className = '$side${ApiGenerator.senderClassName(namespace)}';
    return .new(
      (b) => b
        ..name = className
        ..docs.add(
          '/// Sends LSP messages to the ${otherSide.toLowerCase()} for the '
          '`$namespace` namespace.',
        )
        ..representationDeclaration = .new(
          (b) => b
            ..name = '_c'
            ..declaredRepresentationType = refer('LspConnection'),
        )
        ..methods.addAll(entries.map(_buildSenderMethod)),
    );
  }

  Method _buildSenderMethod(MethodEntry entry) {
    final paramsType = paramsTypeName(entry.params);
    final resultType = entry.isNotification
        ? 'void'
        : resultTypeName(entry.result, entry.wireMethod);
    final isVoidResult = resultType == 'void';
    final hasParams = paramsType.isNotEmpty && entry.params != null;

    if (entry.isNotification) {
      return _buildNotificationSenderMethod(
        entry.dartName,
        entry.wireMethod,
        hasParams ? entry.params : null,
        paramsType,
      );
    }

    return _buildRequestSenderMethod(
      entry.dartName,
      entry.wireMethod,
      hasParams ? entry.params : null,
      paramsType,
      entry.result,
      resultType,
      isVoidResult,
    );
  }

  Method _buildNotificationSenderMethod(
    String dartName,
    String wireMethod,
    ResolvedType? params,
    String paramsType,
  ) {
    final hasParams = params != null;
    final sendCall = hasParams
        ? refer('_c').property('sendNotification').call([
            methodRef('NotificationMethod', wireMethod),
            _encodeParamExpr(params),
          ])
        : refer('_c').property('sendNotification').call([
            methodRef('NotificationMethod', wireMethod),
          ]);

    return .new(
      (b) => b
        ..name = dartName
        ..returns = refer('void')
        ..docs.add(
          '/// Sends the `$wireMethod` notification to the ${otherSide.toLowerCase()}.',
        )
        ..requiredParameters.addAll([
          if (hasParams)
            .new(
              (b) => b
                ..name = 'params'
                ..type = refer(paramsType),
            ),
        ])
        ..lambda = true
        ..body = sendCall.code,
    );
  }

  Method _buildRequestSenderMethod(
    String dartName,
    String wireMethod,
    ResolvedType? params,
    String paramsType,
    ResolvedType? result,
    String resultType,
    bool isVoidResult,
  ) {
    final hasParams = params != null;
    final returnRef = isVoidResult
        ? refer('Future<void>')
        : TypeReference(
            (b) => b
              ..symbol = 'Future'
              ..types.add(refer(resultType)),
          );

    final sendCallExpr = refer('_c')
        .property('sendRequest')
        .call(
          [
            methodRef('RequestMethod', wireMethod),
            if (hasParams) _encodeParamExpr(params) else literalNull,
          ],
          {
            'token': refer('token'),
            'timeout': refer('timeout'),
          },
        );

    final bodyStatements = <Code>[
      if (isVoidResult || result == null)
        sendCallExpr.awaited.statement
      else ...[
        declareFinal(
          'raw',
          type: refer('dynamic'),
        ).assign(sendCallExpr.awaited).statement,
        ..._decodeResultStatements(result, wireMethod),
      ],
    ];

    return Method(
      (b) => b
        ..name = dartName
        ..modifier = .async
        ..returns = returnRef
        ..docs.addAll([
          '/// Sends the `$wireMethod` request to the ${otherSide.toLowerCase()}.',
          '///',
          r'/// Pass [token] to cancel the request (sends `$/cancelRequest`) or',
          '/// [timeout] to abort it automatically. Peer error responses are',
          '/// thrown as [LspException].',
        ])
        ..requiredParameters.addAll([
          if (hasParams)
            .new(
              (b) => b
                ..name = 'params'
                ..type = refer(paramsType),
            ),
        ])
        ..optionalParameters.addAll([
          .new(
            (b) => b
              ..name = 'token'
              ..named = true
              ..type = refer('CancellationToken?'),
          ),
          .new(
            (b) => b
              ..name = 'timeout'
              ..named = true
              ..type = refer('Duration?'),
          ),
        ])
        ..body = Block.of(bodyStatements),
    );
  }

  ExtensionType _buildProxy(Iterable<String> senderNamespaces) {
    final namespaces = senderNamespaces.toList(growable: false);

    return .new(
      (b) => b
        ..name = proxyName
        ..docs.add(
          '/// Aggregates all outgoing sender classes.\n'
          '///\n'
          '/// Access via `$proxyExampleType.$proxyExampleAccess`:\n'
          '/// ```dart\n'
          '/// $proxyExampleDocsCall\n'
          '/// ```',
        )
        ..representationDeclaration = .new(
          (b) => b
            ..name = '_c'
            ..declaredRepresentationType = refer('LspConnection'),
        )
        ..methods.addAll(
          namespaces.map(
            (ns) {
              final propName = ns == r'$' ? 'protocol' : ns;
              final senderClass = '$side${ApiGenerator.senderClassName(ns)}';

              return .new(
                (b) => b
                  ..name = propName
                  ..type = .getter
                  ..returns = refer(senderClass)
                  ..docs.addAll(_getNamespaceDocs(ns))
                  ..lambda = true
                  ..body = refer(senderClass).call([refer('_c')]).code,
              );
            },
          ),
        ),
    );
  }

  List<String> _getNamespaceDocs(String ns) {
    final cleanNs = ns == r'$' ? 'protocol' : ns;
    final other = otherSide.toLowerCase();
    final self = side.toLowerCase();

    return switch (cleanNs) {
      'workspace' => [
        '/// Accesses workspace-related operations (e.g., configurations,',
        '/// file events) sent from the $self to the $other.',
      ],
      'window' => [
        '/// Accesses user interface operations (e.g., showMessage,',
        "/// showDocument) sent to the $other's window.",
      ],
      'client' => ['/// Accesses client-specific capabilities and requests.'],
      'telemetry' => ['/// Sends telemetry events and logs to the $other.'],
      'textDocument' =>
        side == 'Server'
            ? [
                '/// Accesses text document operations (e.g., publishing',
                '/// diagnostics) sent to the client.',
              ]
            : [
                '/// Accesses text document operations (e.g., completions,',
                '/// definitions, hover requests) sent to the server.',
              ],
      'general' => [
        '/// Accesses general LSP lifecycle notifications or requests.',
      ],
      'protocol' => [
        r'/// Accesses system-level protocol messages (e.g. $/progress',
        r'/// or $/cancelRequest).',
      ],
      'callHierarchy' => [
        '/// Accesses call hierarchy operations sent to the $other.',
      ],
      'typeHierarchy' => [
        '/// Accesses type hierarchy operations sent to the $other.',
      ],
      'inlayHint' => ['/// Accesses inlay hint operations sent to the $other.'],
      'completionItem' => [
        '/// Accesses completion item resolution requests sent to the $other.',
      ],
      'codeAction' => [
        '/// Accesses code action resolution requests sent to the $other.',
      ],
      'workspaceSymbol' => [
        '/// Accesses workspace symbol resolution requests sent to the $other.',
      ],
      'codeLens' => [
        '/// Accesses code lens resolution requests sent to the $other.',
      ],
      'documentLink' => [
        '/// Accesses document link resolution requests sent to the $other.',
      ],
      'notebookDocument' => [
        '/// Accesses notebook document operations sent to the $other.',
      ],
      _ => ['/// Accesses the `$cleanNs` namespace sender interface.'],
    };
  }
}

final class MethodEntry {
  const MethodEntry({
    required this.wireMethod,
    required this.dartName,
    required this.params,
    required this.result,
    required this.isNotification,
  });

  final String wireMethod;
  final String dartName;
  final ResolvedType? params;
  final ResolvedType? result;
  final bool isNotification;
}

final class GroupedMethods {
  const GroupedMethods({
    required this.handlerGroups,
    required this.senderGroups,
  });

  final Map<String, List<MethodEntry>> handlerGroups;
  final Map<String, List<MethodEntry>> senderGroups;
}
