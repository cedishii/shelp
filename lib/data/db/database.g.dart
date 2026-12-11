// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SourcesTable extends Sources with TableInfo<$SourcesTable, SourceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('builtin'),
  );
  static const VerificationMeta _engineMeta = const VerificationMeta('engine');
  @override
  late final GeneratedColumn<String> engine = GeneratedColumn<String>(
    'engine',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baseUrlMeta = const VerificationMeta(
    'baseUrl',
  );
  @override
  late final GeneratedColumn<String> baseUrl = GeneratedColumn<String>(
    'base_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _overridesMeta = const VerificationMeta(
    'overrides',
  );
  @override
  late final GeneratedColumn<String> overrides = GeneratedColumn<String>(
    'overrides',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _inCatalogMeta = const VerificationMeta(
    'inCatalog',
  );
  @override
  late final GeneratedColumn<bool> inCatalog = GeneratedColumn<bool>(
    'in_catalog',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("in_catalog" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _isPrimaryMeta = const VerificationMeta(
    'isPrimary',
  );
  @override
  late final GeneratedColumn<bool> isPrimary = GeneratedColumn<bool>(
    'is_primary',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_primary" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _priorityMeta = const VerificationMeta(
    'priority',
  );
  @override
  late final GeneratedColumn<int> priority = GeneratedColumn<int>(
    'priority',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastOkAtMeta = const VerificationMeta(
    'lastOkAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastOkAt = GeneratedColumn<DateTime>(
    'last_ok_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    engine,
    baseUrl,
    overrides,
    name,
    enabled,
    inCatalog,
    isPrimary,
    priority,
    lastOkAt,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('engine')) {
      context.handle(
        _engineMeta,
        engine.isAcceptableOrUnknown(data['engine']!, _engineMeta),
      );
    }
    if (data.containsKey('base_url')) {
      context.handle(
        _baseUrlMeta,
        baseUrl.isAcceptableOrUnknown(data['base_url']!, _baseUrlMeta),
      );
    }
    if (data.containsKey('overrides')) {
      context.handle(
        _overridesMeta,
        overrides.isAcceptableOrUnknown(data['overrides']!, _overridesMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    }
    if (data.containsKey('in_catalog')) {
      context.handle(
        _inCatalogMeta,
        inCatalog.isAcceptableOrUnknown(data['in_catalog']!, _inCatalogMeta),
      );
    }
    if (data.containsKey('is_primary')) {
      context.handle(
        _isPrimaryMeta,
        isPrimary.isAcceptableOrUnknown(data['is_primary']!, _isPrimaryMeta),
      );
    }
    if (data.containsKey('priority')) {
      context.handle(
        _priorityMeta,
        priority.isAcceptableOrUnknown(data['priority']!, _priorityMeta),
      );
    }
    if (data.containsKey('last_ok_at')) {
      context.handle(
        _lastOkAtMeta,
        lastOkAt.isAcceptableOrUnknown(data['last_ok_at']!, _lastOkAtMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SourceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      engine: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}engine'],
      ),
      baseUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}base_url'],
      ),
      overrides: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overrides'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      inCatalog: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}in_catalog'],
      )!,
      isPrimary: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_primary'],
      )!,
      priority: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}priority'],
      )!,
      lastOkAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_ok_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $SourcesTable createAlias(String alias) {
    return $SourcesTable(attachedDatabase, alias);
  }
}

class SourceRow extends DataClass implements Insertable<SourceRow> {
  final String id;
  final String kind;
  final String? engine;
  final String? baseUrl;
  final String? overrides;
  final String name;
  final bool enabled;
  final bool inCatalog;
  final bool isPrimary;
  final int priority;
  final DateTime? lastOkAt;
  final String? lastError;
  const SourceRow({
    required this.id,
    required this.kind,
    this.engine,
    this.baseUrl,
    this.overrides,
    required this.name,
    required this.enabled,
    required this.inCatalog,
    required this.isPrimary,
    required this.priority,
    this.lastOkAt,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || engine != null) {
      map['engine'] = Variable<String>(engine);
    }
    if (!nullToAbsent || baseUrl != null) {
      map['base_url'] = Variable<String>(baseUrl);
    }
    if (!nullToAbsent || overrides != null) {
      map['overrides'] = Variable<String>(overrides);
    }
    map['name'] = Variable<String>(name);
    map['enabled'] = Variable<bool>(enabled);
    map['in_catalog'] = Variable<bool>(inCatalog);
    map['is_primary'] = Variable<bool>(isPrimary);
    map['priority'] = Variable<int>(priority);
    if (!nullToAbsent || lastOkAt != null) {
      map['last_ok_at'] = Variable<DateTime>(lastOkAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  SourcesCompanion toCompanion(bool nullToAbsent) {
    return SourcesCompanion(
      id: Value(id),
      kind: Value(kind),
      engine: engine == null && nullToAbsent
          ? const Value.absent()
          : Value(engine),
      baseUrl: baseUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(baseUrl),
      overrides: overrides == null && nullToAbsent
          ? const Value.absent()
          : Value(overrides),
      name: Value(name),
      enabled: Value(enabled),
      inCatalog: Value(inCatalog),
      isPrimary: Value(isPrimary),
      priority: Value(priority),
      lastOkAt: lastOkAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastOkAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory SourceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceRow(
      id: serializer.fromJson<String>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      engine: serializer.fromJson<String?>(json['engine']),
      baseUrl: serializer.fromJson<String?>(json['baseUrl']),
      overrides: serializer.fromJson<String?>(json['overrides']),
      name: serializer.fromJson<String>(json['name']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      inCatalog: serializer.fromJson<bool>(json['inCatalog']),
      isPrimary: serializer.fromJson<bool>(json['isPrimary']),
      priority: serializer.fromJson<int>(json['priority']),
      lastOkAt: serializer.fromJson<DateTime?>(json['lastOkAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(kind),
      'engine': serializer.toJson<String?>(engine),
      'baseUrl': serializer.toJson<String?>(baseUrl),
      'overrides': serializer.toJson<String?>(overrides),
      'name': serializer.toJson<String>(name),
      'enabled': serializer.toJson<bool>(enabled),
      'inCatalog': serializer.toJson<bool>(inCatalog),
      'isPrimary': serializer.toJson<bool>(isPrimary),
      'priority': serializer.toJson<int>(priority),
      'lastOkAt': serializer.toJson<DateTime?>(lastOkAt),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  SourceRow copyWith({
    String? id,
    String? kind,
    Value<String?> engine = const Value.absent(),
    Value<String?> baseUrl = const Value.absent(),
    Value<String?> overrides = const Value.absent(),
    String? name,
    bool? enabled,
    bool? inCatalog,
    bool? isPrimary,
    int? priority,
    Value<DateTime?> lastOkAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => SourceRow(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    engine: engine.present ? engine.value : this.engine,
    baseUrl: baseUrl.present ? baseUrl.value : this.baseUrl,
    overrides: overrides.present ? overrides.value : this.overrides,
    name: name ?? this.name,
    enabled: enabled ?? this.enabled,
    inCatalog: inCatalog ?? this.inCatalog,
    isPrimary: isPrimary ?? this.isPrimary,
    priority: priority ?? this.priority,
    lastOkAt: lastOkAt.present ? lastOkAt.value : this.lastOkAt,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  SourceRow copyWithCompanion(SourcesCompanion data) {
    return SourceRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      engine: data.engine.present ? data.engine.value : this.engine,
      baseUrl: data.baseUrl.present ? data.baseUrl.value : this.baseUrl,
      overrides: data.overrides.present ? data.overrides.value : this.overrides,
      name: data.name.present ? data.name.value : this.name,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      inCatalog: data.inCatalog.present ? data.inCatalog.value : this.inCatalog,
      isPrimary: data.isPrimary.present ? data.isPrimary.value : this.isPrimary,
      priority: data.priority.present ? data.priority.value : this.priority,
      lastOkAt: data.lastOkAt.present ? data.lastOkAt.value : this.lastOkAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('engine: $engine, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('overrides: $overrides, ')
          ..write('name: $name, ')
          ..write('enabled: $enabled, ')
          ..write('inCatalog: $inCatalog, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('priority: $priority, ')
          ..write('lastOkAt: $lastOkAt, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    engine,
    baseUrl,
    overrides,
    name,
    enabled,
    inCatalog,
    isPrimary,
    priority,
    lastOkAt,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.engine == this.engine &&
          other.baseUrl == this.baseUrl &&
          other.overrides == this.overrides &&
          other.name == this.name &&
          other.enabled == this.enabled &&
          other.inCatalog == this.inCatalog &&
          other.isPrimary == this.isPrimary &&
          other.priority == this.priority &&
          other.lastOkAt == this.lastOkAt &&
          other.lastError == this.lastError);
}

class SourcesCompanion extends UpdateCompanion<SourceRow> {
  final Value<String> id;
  final Value<String> kind;
  final Value<String?> engine;
  final Value<String?> baseUrl;
  final Value<String?> overrides;
  final Value<String> name;
  final Value<bool> enabled;
  final Value<bool> inCatalog;
  final Value<bool> isPrimary;
  final Value<int> priority;
  final Value<DateTime?> lastOkAt;
  final Value<String?> lastError;
  final Value<int> rowid;
  const SourcesCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.engine = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.overrides = const Value.absent(),
    this.name = const Value.absent(),
    this.enabled = const Value.absent(),
    this.inCatalog = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.priority = const Value.absent(),
    this.lastOkAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SourcesCompanion.insert({
    required String id,
    this.kind = const Value.absent(),
    this.engine = const Value.absent(),
    this.baseUrl = const Value.absent(),
    this.overrides = const Value.absent(),
    required String name,
    this.enabled = const Value.absent(),
    this.inCatalog = const Value.absent(),
    this.isPrimary = const Value.absent(),
    this.priority = const Value.absent(),
    this.lastOkAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<SourceRow> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? engine,
    Expression<String>? baseUrl,
    Expression<String>? overrides,
    Expression<String>? name,
    Expression<bool>? enabled,
    Expression<bool>? inCatalog,
    Expression<bool>? isPrimary,
    Expression<int>? priority,
    Expression<DateTime>? lastOkAt,
    Expression<String>? lastError,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (engine != null) 'engine': engine,
      if (baseUrl != null) 'base_url': baseUrl,
      if (overrides != null) 'overrides': overrides,
      if (name != null) 'name': name,
      if (enabled != null) 'enabled': enabled,
      if (inCatalog != null) 'in_catalog': inCatalog,
      if (isPrimary != null) 'is_primary': isPrimary,
      if (priority != null) 'priority': priority,
      if (lastOkAt != null) 'last_ok_at': lastOkAt,
      if (lastError != null) 'last_error': lastError,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SourcesCompanion copyWith({
    Value<String>? id,
    Value<String>? kind,
    Value<String?>? engine,
    Value<String?>? baseUrl,
    Value<String?>? overrides,
    Value<String>? name,
    Value<bool>? enabled,
    Value<bool>? inCatalog,
    Value<bool>? isPrimary,
    Value<int>? priority,
    Value<DateTime?>? lastOkAt,
    Value<String?>? lastError,
    Value<int>? rowid,
  }) {
    return SourcesCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      engine: engine ?? this.engine,
      baseUrl: baseUrl ?? this.baseUrl,
      overrides: overrides ?? this.overrides,
      name: name ?? this.name,
      enabled: enabled ?? this.enabled,
      inCatalog: inCatalog ?? this.inCatalog,
      isPrimary: isPrimary ?? this.isPrimary,
      priority: priority ?? this.priority,
      lastOkAt: lastOkAt ?? this.lastOkAt,
      lastError: lastError ?? this.lastError,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (engine.present) {
      map['engine'] = Variable<String>(engine.value);
    }
    if (baseUrl.present) {
      map['base_url'] = Variable<String>(baseUrl.value);
    }
    if (overrides.present) {
      map['overrides'] = Variable<String>(overrides.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (inCatalog.present) {
      map['in_catalog'] = Variable<bool>(inCatalog.value);
    }
    if (isPrimary.present) {
      map['is_primary'] = Variable<bool>(isPrimary.value);
    }
    if (priority.present) {
      map['priority'] = Variable<int>(priority.value);
    }
    if (lastOkAt.present) {
      map['last_ok_at'] = Variable<DateTime>(lastOkAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourcesCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('engine: $engine, ')
          ..write('baseUrl: $baseUrl, ')
          ..write('overrides: $overrides, ')
          ..write('name: $name, ')
          ..write('enabled: $enabled, ')
          ..write('inCatalog: $inCatalog, ')
          ..write('isPrimary: $isPrimary, ')
          ..write('priority: $priority, ')
          ..write('lastOkAt: $lastOkAt, ')
          ..write('lastError: $lastError, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TitlesTable extends Titles with TableInfo<$TitlesTable, TitleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TitlesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'cover_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pubStatusMeta = const VerificationMeta(
    'pubStatus',
  );
  @override
  late final GeneratedColumn<String> pubStatus = GeneratedColumn<String>(
    'pub_status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    normalizedName,
    coverUrl,
    description,
    type,
    pubStatus,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'titles';
  @override
  VerificationContext validateIntegrity(
    Insertable<TitleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('cover_url')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['cover_url']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('pub_status')) {
      context.handle(
        _pubStatusMeta,
        pubStatus.isAcceptableOrUnknown(data['pub_status']!, _pubStatusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TitleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TitleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_url'],
      ),
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
      pubStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pub_status'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TitlesTable createAlias(String alias) {
    return $TitlesTable(attachedDatabase, alias);
  }
}

class TitleRow extends DataClass implements Insertable<TitleRow> {
  final int id;
  final String name;
  final String normalizedName;
  final String? coverUrl;
  final String? description;
  final String? type;
  final String? pubStatus;
  final DateTime createdAt;
  const TitleRow({
    required this.id,
    required this.name,
    required this.normalizedName,
    this.coverUrl,
    this.description,
    this.type,
    this.pubStatus,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['normalized_name'] = Variable<String>(normalizedName);
    if (!nullToAbsent || coverUrl != null) {
      map['cover_url'] = Variable<String>(coverUrl);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    if (!nullToAbsent || pubStatus != null) {
      map['pub_status'] = Variable<String>(pubStatus);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TitlesCompanion toCompanion(bool nullToAbsent) {
    return TitlesCompanion(
      id: Value(id),
      name: Value(name),
      normalizedName: Value(normalizedName),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      pubStatus: pubStatus == null && nullToAbsent
          ? const Value.absent()
          : Value(pubStatus),
      createdAt: Value(createdAt),
    );
  }

  factory TitleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TitleRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      description: serializer.fromJson<String?>(json['description']),
      type: serializer.fromJson<String?>(json['type']),
      pubStatus: serializer.fromJson<String?>(json['pubStatus']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'description': serializer.toJson<String?>(description),
      'type': serializer.toJson<String?>(type),
      'pubStatus': serializer.toJson<String?>(pubStatus),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  TitleRow copyWith({
    int? id,
    String? name,
    String? normalizedName,
    Value<String?> coverUrl = const Value.absent(),
    Value<String?> description = const Value.absent(),
    Value<String?> type = const Value.absent(),
    Value<String?> pubStatus = const Value.absent(),
    DateTime? createdAt,
  }) => TitleRow(
    id: id ?? this.id,
    name: name ?? this.name,
    normalizedName: normalizedName ?? this.normalizedName,
    coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
    description: description.present ? description.value : this.description,
    type: type.present ? type.value : this.type,
    pubStatus: pubStatus.present ? pubStatus.value : this.pubStatus,
    createdAt: createdAt ?? this.createdAt,
  );
  TitleRow copyWithCompanion(TitlesCompanion data) {
    return TitleRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      description: data.description.present
          ? data.description.value
          : this.description,
      type: data.type.present ? data.type.value : this.type,
      pubStatus: data.pubStatus.present ? data.pubStatus.value : this.pubStatus,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TitleRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('pubStatus: $pubStatus, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    normalizedName,
    coverUrl,
    description,
    type,
    pubStatus,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TitleRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.normalizedName == this.normalizedName &&
          other.coverUrl == this.coverUrl &&
          other.description == this.description &&
          other.type == this.type &&
          other.pubStatus == this.pubStatus &&
          other.createdAt == this.createdAt);
}

class TitlesCompanion extends UpdateCompanion<TitleRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> normalizedName;
  final Value<String?> coverUrl;
  final Value<String?> description;
  final Value<String?> type;
  final Value<String?> pubStatus;
  final Value<DateTime> createdAt;
  const TitlesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.description = const Value.absent(),
    this.type = const Value.absent(),
    this.pubStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  TitlesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String normalizedName,
    this.coverUrl = const Value.absent(),
    this.description = const Value.absent(),
    this.type = const Value.absent(),
    this.pubStatus = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       normalizedName = Value(normalizedName);
  static Insertable<TitleRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? normalizedName,
    Expression<String>? coverUrl,
    Expression<String>? description,
    Expression<String>? type,
    Expression<String>? pubStatus,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (description != null) 'description': description,
      if (type != null) 'type': type,
      if (pubStatus != null) 'pub_status': pubStatus,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  TitlesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? normalizedName,
    Value<String?>? coverUrl,
    Value<String?>? description,
    Value<String?>? type,
    Value<String?>? pubStatus,
    Value<DateTime>? createdAt,
  }) {
    return TitlesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      normalizedName: normalizedName ?? this.normalizedName,
      coverUrl: coverUrl ?? this.coverUrl,
      description: description ?? this.description,
      type: type ?? this.type,
      pubStatus: pubStatus ?? this.pubStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (coverUrl.present) {
      map['cover_url'] = Variable<String>(coverUrl.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (pubStatus.present) {
      map['pub_status'] = Variable<String>(pubStatus.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TitlesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('description: $description, ')
          ..write('type: $type, ')
          ..write('pubStatus: $pubStatus, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TitleAliasesTable extends TitleAliases
    with TableInfo<$TitleAliasesTable, TitleAliasRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TitleAliasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleIdMeta = const VerificationMeta(
    'titleId',
  );
  @override
  late final GeneratedColumn<int> titleId = GeneratedColumn<int>(
    'title_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES titles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  @override
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
    'alias',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedAliasMeta = const VerificationMeta(
    'normalizedAlias',
  );
  @override
  late final GeneratedColumn<String> normalizedAlias = GeneratedColumn<String>(
    'normalized_alias',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, titleId, alias, normalizedAlias];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'title_aliases';
  @override
  VerificationContext validateIntegrity(
    Insertable<TitleAliasRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title_id')) {
      context.handle(
        _titleIdMeta,
        titleId.isAcceptableOrUnknown(data['title_id']!, _titleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_titleIdMeta);
    }
    if (data.containsKey('alias')) {
      context.handle(
        _aliasMeta,
        alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta),
      );
    } else if (isInserting) {
      context.missing(_aliasMeta);
    }
    if (data.containsKey('normalized_alias')) {
      context.handle(
        _normalizedAliasMeta,
        normalizedAlias.isAcceptableOrUnknown(
          data['normalized_alias']!,
          _normalizedAliasMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedAliasMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {titleId, normalizedAlias},
  ];
  @override
  TitleAliasRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TitleAliasRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      )!,
      alias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alias'],
      )!,
      normalizedAlias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_alias'],
      )!,
    );
  }

  @override
  $TitleAliasesTable createAlias(String alias) {
    return $TitleAliasesTable(attachedDatabase, alias);
  }
}

class TitleAliasRow extends DataClass implements Insertable<TitleAliasRow> {
  final int id;
  final int titleId;
  final String alias;
  final String normalizedAlias;
  const TitleAliasRow({
    required this.id,
    required this.titleId,
    required this.alias,
    required this.normalizedAlias,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title_id'] = Variable<int>(titleId);
    map['alias'] = Variable<String>(alias);
    map['normalized_alias'] = Variable<String>(normalizedAlias);
    return map;
  }

  TitleAliasesCompanion toCompanion(bool nullToAbsent) {
    return TitleAliasesCompanion(
      id: Value(id),
      titleId: Value(titleId),
      alias: Value(alias),
      normalizedAlias: Value(normalizedAlias),
    );
  }

  factory TitleAliasRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TitleAliasRow(
      id: serializer.fromJson<int>(json['id']),
      titleId: serializer.fromJson<int>(json['titleId']),
      alias: serializer.fromJson<String>(json['alias']),
      normalizedAlias: serializer.fromJson<String>(json['normalizedAlias']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titleId': serializer.toJson<int>(titleId),
      'alias': serializer.toJson<String>(alias),
      'normalizedAlias': serializer.toJson<String>(normalizedAlias),
    };
  }

  TitleAliasRow copyWith({
    int? id,
    int? titleId,
    String? alias,
    String? normalizedAlias,
  }) => TitleAliasRow(
    id: id ?? this.id,
    titleId: titleId ?? this.titleId,
    alias: alias ?? this.alias,
    normalizedAlias: normalizedAlias ?? this.normalizedAlias,
  );
  TitleAliasRow copyWithCompanion(TitleAliasesCompanion data) {
    return TitleAliasRow(
      id: data.id.present ? data.id.value : this.id,
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      alias: data.alias.present ? data.alias.value : this.alias,
      normalizedAlias: data.normalizedAlias.present
          ? data.normalizedAlias.value
          : this.normalizedAlias,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TitleAliasRow(')
          ..write('id: $id, ')
          ..write('titleId: $titleId, ')
          ..write('alias: $alias, ')
          ..write('normalizedAlias: $normalizedAlias')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, titleId, alias, normalizedAlias);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TitleAliasRow &&
          other.id == this.id &&
          other.titleId == this.titleId &&
          other.alias == this.alias &&
          other.normalizedAlias == this.normalizedAlias);
}

class TitleAliasesCompanion extends UpdateCompanion<TitleAliasRow> {
  final Value<int> id;
  final Value<int> titleId;
  final Value<String> alias;
  final Value<String> normalizedAlias;
  const TitleAliasesCompanion({
    this.id = const Value.absent(),
    this.titleId = const Value.absent(),
    this.alias = const Value.absent(),
    this.normalizedAlias = const Value.absent(),
  });
  TitleAliasesCompanion.insert({
    this.id = const Value.absent(),
    required int titleId,
    required String alias,
    required String normalizedAlias,
  }) : titleId = Value(titleId),
       alias = Value(alias),
       normalizedAlias = Value(normalizedAlias);
  static Insertable<TitleAliasRow> custom({
    Expression<int>? id,
    Expression<int>? titleId,
    Expression<String>? alias,
    Expression<String>? normalizedAlias,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titleId != null) 'title_id': titleId,
      if (alias != null) 'alias': alias,
      if (normalizedAlias != null) 'normalized_alias': normalizedAlias,
    });
  }

  TitleAliasesCompanion copyWith({
    Value<int>? id,
    Value<int>? titleId,
    Value<String>? alias,
    Value<String>? normalizedAlias,
  }) {
    return TitleAliasesCompanion(
      id: id ?? this.id,
      titleId: titleId ?? this.titleId,
      alias: alias ?? this.alias,
      normalizedAlias: normalizedAlias ?? this.normalizedAlias,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (titleId.present) {
      map['title_id'] = Variable<int>(titleId.value);
    }
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (normalizedAlias.present) {
      map['normalized_alias'] = Variable<String>(normalizedAlias.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TitleAliasesCompanion(')
          ..write('id: $id, ')
          ..write('titleId: $titleId, ')
          ..write('alias: $alias, ')
          ..write('normalizedAlias: $normalizedAlias')
          ..write(')'))
        .toString();
  }
}

class $SourceEntriesTable extends SourceEntries
    with TableInfo<$SourceEntriesTable, SourceEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SourceEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _titleIdMeta = const VerificationMeta(
    'titleId',
  );
  @override
  late final GeneratedColumn<int> titleId = GeneratedColumn<int>(
    'title_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES titles (id)',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sources (id)',
    ),
  );
  static const VerificationMeta _sourceKeyMeta = const VerificationMeta(
    'sourceKey',
  );
  @override
  late final GeneratedColumn<String> sourceKey = GeneratedColumn<String>(
    'source_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlMeta = const VerificationMeta('url');
  @override
  late final GeneratedColumn<String> url = GeneratedColumn<String>(
    'url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coverUrlMeta = const VerificationMeta(
    'coverUrl',
  );
  @override
  late final GeneratedColumn<String> coverUrl = GeneratedColumn<String>(
    'cover_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _authorMeta = const VerificationMeta('author');
  @override
  late final GeneratedColumn<String> author = GeneratedColumn<String>(
    'author',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _artistMeta = const VerificationMeta('artist');
  @override
  late final GeneratedColumn<String> artist = GeneratedColumn<String>(
    'artist',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _latestChapterNumberMeta =
      const VerificationMeta('latestChapterNumber');
  @override
  late final GeneratedColumn<double> latestChapterNumber =
      GeneratedColumn<double>(
        'latest_chapter_number',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _latestChapterAtMeta = const VerificationMeta(
    'latestChapterAt',
  );
  @override
  late final GeneratedColumn<DateTime> latestChapterAt =
      GeneratedColumn<DateTime>(
        'latest_chapter_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _linkOriginMeta = const VerificationMeta(
    'linkOrigin',
  );
  @override
  late final GeneratedColumn<String> linkOrigin = GeneratedColumn<String>(
    'link_origin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('auto'),
  );
  static const VerificationMeta _detailsFetchedAtMeta = const VerificationMeta(
    'detailsFetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> detailsFetchedAt =
      GeneratedColumn<DateTime>(
        'details_fetched_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _chaptersFetchedAtMeta = const VerificationMeta(
    'chaptersFetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> chaptersFetchedAt =
      GeneratedColumn<DateTime>(
        'chapters_fetched_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    titleId,
    sourceId,
    sourceKey,
    url,
    name,
    coverUrl,
    author,
    artist,
    type,
    latestChapterNumber,
    latestChapterAt,
    linkOrigin,
    detailsFetchedAt,
    chaptersFetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'source_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<SourceEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title_id')) {
      context.handle(
        _titleIdMeta,
        titleId.isAcceptableOrUnknown(data['title_id']!, _titleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_titleIdMeta);
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('source_key')) {
      context.handle(
        _sourceKeyMeta,
        sourceKey.isAcceptableOrUnknown(data['source_key']!, _sourceKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKeyMeta);
    }
    if (data.containsKey('url')) {
      context.handle(
        _urlMeta,
        url.isAcceptableOrUnknown(data['url']!, _urlMeta),
      );
    } else if (isInserting) {
      context.missing(_urlMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('cover_url')) {
      context.handle(
        _coverUrlMeta,
        coverUrl.isAcceptableOrUnknown(data['cover_url']!, _coverUrlMeta),
      );
    }
    if (data.containsKey('author')) {
      context.handle(
        _authorMeta,
        author.isAcceptableOrUnknown(data['author']!, _authorMeta),
      );
    }
    if (data.containsKey('artist')) {
      context.handle(
        _artistMeta,
        artist.isAcceptableOrUnknown(data['artist']!, _artistMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    }
    if (data.containsKey('latest_chapter_number')) {
      context.handle(
        _latestChapterNumberMeta,
        latestChapterNumber.isAcceptableOrUnknown(
          data['latest_chapter_number']!,
          _latestChapterNumberMeta,
        ),
      );
    }
    if (data.containsKey('latest_chapter_at')) {
      context.handle(
        _latestChapterAtMeta,
        latestChapterAt.isAcceptableOrUnknown(
          data['latest_chapter_at']!,
          _latestChapterAtMeta,
        ),
      );
    }
    if (data.containsKey('link_origin')) {
      context.handle(
        _linkOriginMeta,
        linkOrigin.isAcceptableOrUnknown(data['link_origin']!, _linkOriginMeta),
      );
    }
    if (data.containsKey('details_fetched_at')) {
      context.handle(
        _detailsFetchedAtMeta,
        detailsFetchedAt.isAcceptableOrUnknown(
          data['details_fetched_at']!,
          _detailsFetchedAtMeta,
        ),
      );
    }
    if (data.containsKey('chapters_fetched_at')) {
      context.handle(
        _chaptersFetchedAtMeta,
        chaptersFetchedAt.isAcceptableOrUnknown(
          data['chapters_fetched_at']!,
          _chaptersFetchedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceId, sourceKey},
  ];
  @override
  SourceEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SourceEntryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      )!,
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      sourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_key'],
      )!,
      url: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      coverUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cover_url'],
      ),
      author: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}author'],
      ),
      artist: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}artist'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      ),
      latestChapterNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latest_chapter_number'],
      ),
      latestChapterAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}latest_chapter_at'],
      ),
      linkOrigin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}link_origin'],
      )!,
      detailsFetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}details_fetched_at'],
      ),
      chaptersFetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}chapters_fetched_at'],
      ),
    );
  }

  @override
  $SourceEntriesTable createAlias(String alias) {
    return $SourceEntriesTable(attachedDatabase, alias);
  }
}

class SourceEntryRow extends DataClass implements Insertable<SourceEntryRow> {
  final int id;
  final int titleId;
  final String sourceId;
  final String sourceKey;
  final String url;
  final String name;
  final String? coverUrl;
  final String? author;
  final String? artist;
  final String? type;
  final double? latestChapterNumber;
  final DateTime? latestChapterAt;

  /// `auto`, `confirmed` or `manual`.
  final String linkOrigin;
  final DateTime? detailsFetchedAt;
  final DateTime? chaptersFetchedAt;
  const SourceEntryRow({
    required this.id,
    required this.titleId,
    required this.sourceId,
    required this.sourceKey,
    required this.url,
    required this.name,
    this.coverUrl,
    this.author,
    this.artist,
    this.type,
    this.latestChapterNumber,
    this.latestChapterAt,
    required this.linkOrigin,
    this.detailsFetchedAt,
    this.chaptersFetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title_id'] = Variable<int>(titleId);
    map['source_id'] = Variable<String>(sourceId);
    map['source_key'] = Variable<String>(sourceKey);
    map['url'] = Variable<String>(url);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || coverUrl != null) {
      map['cover_url'] = Variable<String>(coverUrl);
    }
    if (!nullToAbsent || author != null) {
      map['author'] = Variable<String>(author);
    }
    if (!nullToAbsent || artist != null) {
      map['artist'] = Variable<String>(artist);
    }
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    if (!nullToAbsent || latestChapterNumber != null) {
      map['latest_chapter_number'] = Variable<double>(latestChapterNumber);
    }
    if (!nullToAbsent || latestChapterAt != null) {
      map['latest_chapter_at'] = Variable<DateTime>(latestChapterAt);
    }
    map['link_origin'] = Variable<String>(linkOrigin);
    if (!nullToAbsent || detailsFetchedAt != null) {
      map['details_fetched_at'] = Variable<DateTime>(detailsFetchedAt);
    }
    if (!nullToAbsent || chaptersFetchedAt != null) {
      map['chapters_fetched_at'] = Variable<DateTime>(chaptersFetchedAt);
    }
    return map;
  }

  SourceEntriesCompanion toCompanion(bool nullToAbsent) {
    return SourceEntriesCompanion(
      id: Value(id),
      titleId: Value(titleId),
      sourceId: Value(sourceId),
      sourceKey: Value(sourceKey),
      url: Value(url),
      name: Value(name),
      coverUrl: coverUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(coverUrl),
      author: author == null && nullToAbsent
          ? const Value.absent()
          : Value(author),
      artist: artist == null && nullToAbsent
          ? const Value.absent()
          : Value(artist),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      latestChapterNumber: latestChapterNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(latestChapterNumber),
      latestChapterAt: latestChapterAt == null && nullToAbsent
          ? const Value.absent()
          : Value(latestChapterAt),
      linkOrigin: Value(linkOrigin),
      detailsFetchedAt: detailsFetchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(detailsFetchedAt),
      chaptersFetchedAt: chaptersFetchedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(chaptersFetchedAt),
    );
  }

  factory SourceEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SourceEntryRow(
      id: serializer.fromJson<int>(json['id']),
      titleId: serializer.fromJson<int>(json['titleId']),
      sourceId: serializer.fromJson<String>(json['sourceId']),
      sourceKey: serializer.fromJson<String>(json['sourceKey']),
      url: serializer.fromJson<String>(json['url']),
      name: serializer.fromJson<String>(json['name']),
      coverUrl: serializer.fromJson<String?>(json['coverUrl']),
      author: serializer.fromJson<String?>(json['author']),
      artist: serializer.fromJson<String?>(json['artist']),
      type: serializer.fromJson<String?>(json['type']),
      latestChapterNumber: serializer.fromJson<double?>(
        json['latestChapterNumber'],
      ),
      latestChapterAt: serializer.fromJson<DateTime?>(json['latestChapterAt']),
      linkOrigin: serializer.fromJson<String>(json['linkOrigin']),
      detailsFetchedAt: serializer.fromJson<DateTime?>(
        json['detailsFetchedAt'],
      ),
      chaptersFetchedAt: serializer.fromJson<DateTime?>(
        json['chaptersFetchedAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titleId': serializer.toJson<int>(titleId),
      'sourceId': serializer.toJson<String>(sourceId),
      'sourceKey': serializer.toJson<String>(sourceKey),
      'url': serializer.toJson<String>(url),
      'name': serializer.toJson<String>(name),
      'coverUrl': serializer.toJson<String?>(coverUrl),
      'author': serializer.toJson<String?>(author),
      'artist': serializer.toJson<String?>(artist),
      'type': serializer.toJson<String?>(type),
      'latestChapterNumber': serializer.toJson<double?>(latestChapterNumber),
      'latestChapterAt': serializer.toJson<DateTime?>(latestChapterAt),
      'linkOrigin': serializer.toJson<String>(linkOrigin),
      'detailsFetchedAt': serializer.toJson<DateTime?>(detailsFetchedAt),
      'chaptersFetchedAt': serializer.toJson<DateTime?>(chaptersFetchedAt),
    };
  }

  SourceEntryRow copyWith({
    int? id,
    int? titleId,
    String? sourceId,
    String? sourceKey,
    String? url,
    String? name,
    Value<String?> coverUrl = const Value.absent(),
    Value<String?> author = const Value.absent(),
    Value<String?> artist = const Value.absent(),
    Value<String?> type = const Value.absent(),
    Value<double?> latestChapterNumber = const Value.absent(),
    Value<DateTime?> latestChapterAt = const Value.absent(),
    String? linkOrigin,
    Value<DateTime?> detailsFetchedAt = const Value.absent(),
    Value<DateTime?> chaptersFetchedAt = const Value.absent(),
  }) => SourceEntryRow(
    id: id ?? this.id,
    titleId: titleId ?? this.titleId,
    sourceId: sourceId ?? this.sourceId,
    sourceKey: sourceKey ?? this.sourceKey,
    url: url ?? this.url,
    name: name ?? this.name,
    coverUrl: coverUrl.present ? coverUrl.value : this.coverUrl,
    author: author.present ? author.value : this.author,
    artist: artist.present ? artist.value : this.artist,
    type: type.present ? type.value : this.type,
    latestChapterNumber: latestChapterNumber.present
        ? latestChapterNumber.value
        : this.latestChapterNumber,
    latestChapterAt: latestChapterAt.present
        ? latestChapterAt.value
        : this.latestChapterAt,
    linkOrigin: linkOrigin ?? this.linkOrigin,
    detailsFetchedAt: detailsFetchedAt.present
        ? detailsFetchedAt.value
        : this.detailsFetchedAt,
    chaptersFetchedAt: chaptersFetchedAt.present
        ? chaptersFetchedAt.value
        : this.chaptersFetchedAt,
  );
  SourceEntryRow copyWithCompanion(SourceEntriesCompanion data) {
    return SourceEntryRow(
      id: data.id.present ? data.id.value : this.id,
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      sourceKey: data.sourceKey.present ? data.sourceKey.value : this.sourceKey,
      url: data.url.present ? data.url.value : this.url,
      name: data.name.present ? data.name.value : this.name,
      coverUrl: data.coverUrl.present ? data.coverUrl.value : this.coverUrl,
      author: data.author.present ? data.author.value : this.author,
      artist: data.artist.present ? data.artist.value : this.artist,
      type: data.type.present ? data.type.value : this.type,
      latestChapterNumber: data.latestChapterNumber.present
          ? data.latestChapterNumber.value
          : this.latestChapterNumber,
      latestChapterAt: data.latestChapterAt.present
          ? data.latestChapterAt.value
          : this.latestChapterAt,
      linkOrigin: data.linkOrigin.present
          ? data.linkOrigin.value
          : this.linkOrigin,
      detailsFetchedAt: data.detailsFetchedAt.present
          ? data.detailsFetchedAt.value
          : this.detailsFetchedAt,
      chaptersFetchedAt: data.chaptersFetchedAt.present
          ? data.chaptersFetchedAt.value
          : this.chaptersFetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SourceEntryRow(')
          ..write('id: $id, ')
          ..write('titleId: $titleId, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('url: $url, ')
          ..write('name: $name, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('author: $author, ')
          ..write('artist: $artist, ')
          ..write('type: $type, ')
          ..write('latestChapterNumber: $latestChapterNumber, ')
          ..write('latestChapterAt: $latestChapterAt, ')
          ..write('linkOrigin: $linkOrigin, ')
          ..write('detailsFetchedAt: $detailsFetchedAt, ')
          ..write('chaptersFetchedAt: $chaptersFetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    titleId,
    sourceId,
    sourceKey,
    url,
    name,
    coverUrl,
    author,
    artist,
    type,
    latestChapterNumber,
    latestChapterAt,
    linkOrigin,
    detailsFetchedAt,
    chaptersFetchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SourceEntryRow &&
          other.id == this.id &&
          other.titleId == this.titleId &&
          other.sourceId == this.sourceId &&
          other.sourceKey == this.sourceKey &&
          other.url == this.url &&
          other.name == this.name &&
          other.coverUrl == this.coverUrl &&
          other.author == this.author &&
          other.artist == this.artist &&
          other.type == this.type &&
          other.latestChapterNumber == this.latestChapterNumber &&
          other.latestChapterAt == this.latestChapterAt &&
          other.linkOrigin == this.linkOrigin &&
          other.detailsFetchedAt == this.detailsFetchedAt &&
          other.chaptersFetchedAt == this.chaptersFetchedAt);
}

class SourceEntriesCompanion extends UpdateCompanion<SourceEntryRow> {
  final Value<int> id;
  final Value<int> titleId;
  final Value<String> sourceId;
  final Value<String> sourceKey;
  final Value<String> url;
  final Value<String> name;
  final Value<String?> coverUrl;
  final Value<String?> author;
  final Value<String?> artist;
  final Value<String?> type;
  final Value<double?> latestChapterNumber;
  final Value<DateTime?> latestChapterAt;
  final Value<String> linkOrigin;
  final Value<DateTime?> detailsFetchedAt;
  final Value<DateTime?> chaptersFetchedAt;
  const SourceEntriesCompanion({
    this.id = const Value.absent(),
    this.titleId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.sourceKey = const Value.absent(),
    this.url = const Value.absent(),
    this.name = const Value.absent(),
    this.coverUrl = const Value.absent(),
    this.author = const Value.absent(),
    this.artist = const Value.absent(),
    this.type = const Value.absent(),
    this.latestChapterNumber = const Value.absent(),
    this.latestChapterAt = const Value.absent(),
    this.linkOrigin = const Value.absent(),
    this.detailsFetchedAt = const Value.absent(),
    this.chaptersFetchedAt = const Value.absent(),
  });
  SourceEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int titleId,
    required String sourceId,
    required String sourceKey,
    required String url,
    required String name,
    this.coverUrl = const Value.absent(),
    this.author = const Value.absent(),
    this.artist = const Value.absent(),
    this.type = const Value.absent(),
    this.latestChapterNumber = const Value.absent(),
    this.latestChapterAt = const Value.absent(),
    this.linkOrigin = const Value.absent(),
    this.detailsFetchedAt = const Value.absent(),
    this.chaptersFetchedAt = const Value.absent(),
  }) : titleId = Value(titleId),
       sourceId = Value(sourceId),
       sourceKey = Value(sourceKey),
       url = Value(url),
       name = Value(name);
  static Insertable<SourceEntryRow> custom({
    Expression<int>? id,
    Expression<int>? titleId,
    Expression<String>? sourceId,
    Expression<String>? sourceKey,
    Expression<String>? url,
    Expression<String>? name,
    Expression<String>? coverUrl,
    Expression<String>? author,
    Expression<String>? artist,
    Expression<String>? type,
    Expression<double>? latestChapterNumber,
    Expression<DateTime>? latestChapterAt,
    Expression<String>? linkOrigin,
    Expression<DateTime>? detailsFetchedAt,
    Expression<DateTime>? chaptersFetchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titleId != null) 'title_id': titleId,
      if (sourceId != null) 'source_id': sourceId,
      if (sourceKey != null) 'source_key': sourceKey,
      if (url != null) 'url': url,
      if (name != null) 'name': name,
      if (coverUrl != null) 'cover_url': coverUrl,
      if (author != null) 'author': author,
      if (artist != null) 'artist': artist,
      if (type != null) 'type': type,
      if (latestChapterNumber != null)
        'latest_chapter_number': latestChapterNumber,
      if (latestChapterAt != null) 'latest_chapter_at': latestChapterAt,
      if (linkOrigin != null) 'link_origin': linkOrigin,
      if (detailsFetchedAt != null) 'details_fetched_at': detailsFetchedAt,
      if (chaptersFetchedAt != null) 'chapters_fetched_at': chaptersFetchedAt,
    });
  }

  SourceEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? titleId,
    Value<String>? sourceId,
    Value<String>? sourceKey,
    Value<String>? url,
    Value<String>? name,
    Value<String?>? coverUrl,
    Value<String?>? author,
    Value<String?>? artist,
    Value<String?>? type,
    Value<double?>? latestChapterNumber,
    Value<DateTime?>? latestChapterAt,
    Value<String>? linkOrigin,
    Value<DateTime?>? detailsFetchedAt,
    Value<DateTime?>? chaptersFetchedAt,
  }) {
    return SourceEntriesCompanion(
      id: id ?? this.id,
      titleId: titleId ?? this.titleId,
      sourceId: sourceId ?? this.sourceId,
      sourceKey: sourceKey ?? this.sourceKey,
      url: url ?? this.url,
      name: name ?? this.name,
      coverUrl: coverUrl ?? this.coverUrl,
      author: author ?? this.author,
      artist: artist ?? this.artist,
      type: type ?? this.type,
      latestChapterNumber: latestChapterNumber ?? this.latestChapterNumber,
      latestChapterAt: latestChapterAt ?? this.latestChapterAt,
      linkOrigin: linkOrigin ?? this.linkOrigin,
      detailsFetchedAt: detailsFetchedAt ?? this.detailsFetchedAt,
      chaptersFetchedAt: chaptersFetchedAt ?? this.chaptersFetchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (titleId.present) {
      map['title_id'] = Variable<int>(titleId.value);
    }
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (sourceKey.present) {
      map['source_key'] = Variable<String>(sourceKey.value);
    }
    if (url.present) {
      map['url'] = Variable<String>(url.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (coverUrl.present) {
      map['cover_url'] = Variable<String>(coverUrl.value);
    }
    if (author.present) {
      map['author'] = Variable<String>(author.value);
    }
    if (artist.present) {
      map['artist'] = Variable<String>(artist.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (latestChapterNumber.present) {
      map['latest_chapter_number'] = Variable<double>(
        latestChapterNumber.value,
      );
    }
    if (latestChapterAt.present) {
      map['latest_chapter_at'] = Variable<DateTime>(latestChapterAt.value);
    }
    if (linkOrigin.present) {
      map['link_origin'] = Variable<String>(linkOrigin.value);
    }
    if (detailsFetchedAt.present) {
      map['details_fetched_at'] = Variable<DateTime>(detailsFetchedAt.value);
    }
    if (chaptersFetchedAt.present) {
      map['chapters_fetched_at'] = Variable<DateTime>(chaptersFetchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SourceEntriesCompanion(')
          ..write('id: $id, ')
          ..write('titleId: $titleId, ')
          ..write('sourceId: $sourceId, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('url: $url, ')
          ..write('name: $name, ')
          ..write('coverUrl: $coverUrl, ')
          ..write('author: $author, ')
          ..write('artist: $artist, ')
          ..write('type: $type, ')
          ..write('latestChapterNumber: $latestChapterNumber, ')
          ..write('latestChapterAt: $latestChapterAt, ')
          ..write('linkOrigin: $linkOrigin, ')
          ..write('detailsFetchedAt: $detailsFetchedAt, ')
          ..write('chaptersFetchedAt: $chaptersFetchedAt')
          ..write(')'))
        .toString();
  }
}

class $ChaptersTable extends Chapters
    with TableInfo<$ChaptersTable, ChapterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChaptersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sourceEntryIdMeta = const VerificationMeta(
    'sourceEntryId',
  );
  @override
  late final GeneratedColumn<int> sourceEntryId = GeneratedColumn<int>(
    'source_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES source_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceKeyMeta = const VerificationMeta(
    'sourceKey',
  );
  @override
  late final GeneratedColumn<String> sourceKey = GeneratedColumn<String>(
    'source_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<double> number = GeneratedColumn<double>(
    'number',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numberTextMeta = const VerificationMeta(
    'numberText',
  );
  @override
  late final GeneratedColumn<String> numberText = GeneratedColumn<String>(
    'number_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  @override
  late final GeneratedColumn<String> volume = GeneratedColumn<String>(
    'volume',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _groupNameMeta = const VerificationMeta(
    'groupName',
  );
  @override
  late final GeneratedColumn<String> groupName = GeneratedColumn<String>(
    'group_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _uploadedAtMeta = const VerificationMeta(
    'uploadedAt',
  );
  @override
  late final GeneratedColumn<DateTime> uploadedAt = GeneratedColumn<DateTime>(
    'uploaded_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lockedMeta = const VerificationMeta('locked');
  @override
  late final GeneratedColumn<bool> locked = GeneratedColumn<bool>(
    'locked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("locked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sourceEntryId,
    sourceKey,
    number,
    numberText,
    name,
    volume,
    groupName,
    uploadedAt,
    locked,
    pageCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapters';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('source_entry_id')) {
      context.handle(
        _sourceEntryIdMeta,
        sourceEntryId.isAcceptableOrUnknown(
          data['source_entry_id']!,
          _sourceEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceEntryIdMeta);
    }
    if (data.containsKey('source_key')) {
      context.handle(
        _sourceKeyMeta,
        sourceKey.isAcceptableOrUnknown(data['source_key']!, _sourceKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceKeyMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('number_text')) {
      context.handle(
        _numberTextMeta,
        numberText.isAcceptableOrUnknown(data['number_text']!, _numberTextMeta),
      );
    } else if (isInserting) {
      context.missing(_numberTextMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('volume')) {
      context.handle(
        _volumeMeta,
        volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta),
      );
    }
    if (data.containsKey('group_name')) {
      context.handle(
        _groupNameMeta,
        groupName.isAcceptableOrUnknown(data['group_name']!, _groupNameMeta),
      );
    }
    if (data.containsKey('uploaded_at')) {
      context.handle(
        _uploadedAtMeta,
        uploadedAt.isAcceptableOrUnknown(data['uploaded_at']!, _uploadedAtMeta),
      );
    }
    if (data.containsKey('locked')) {
      context.handle(
        _lockedMeta,
        locked.isAcceptableOrUnknown(data['locked']!, _lockedMeta),
      );
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {sourceEntryId, sourceKey},
  ];
  @override
  ChapterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sourceEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_entry_id'],
      )!,
      sourceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_key'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}number'],
      ),
      numberText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}number_text'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      volume: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}volume'],
      ),
      groupName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_name'],
      ),
      uploadedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}uploaded_at'],
      ),
      locked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}locked'],
      )!,
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      ),
    );
  }

  @override
  $ChaptersTable createAlias(String alias) {
    return $ChaptersTable(attachedDatabase, alias);
  }
}

class ChapterRow extends DataClass implements Insertable<ChapterRow> {
  final int id;
  final int sourceEntryId;
  final String sourceKey;
  final double? number;
  final String numberText;
  final String? name;
  final String? volume;
  final String? groupName;
  final DateTime? uploadedAt;
  final bool locked;
  final int? pageCount;
  const ChapterRow({
    required this.id,
    required this.sourceEntryId,
    required this.sourceKey,
    this.number,
    required this.numberText,
    this.name,
    this.volume,
    this.groupName,
    this.uploadedAt,
    required this.locked,
    this.pageCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['source_entry_id'] = Variable<int>(sourceEntryId);
    map['source_key'] = Variable<String>(sourceKey);
    if (!nullToAbsent || number != null) {
      map['number'] = Variable<double>(number);
    }
    map['number_text'] = Variable<String>(numberText);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || volume != null) {
      map['volume'] = Variable<String>(volume);
    }
    if (!nullToAbsent || groupName != null) {
      map['group_name'] = Variable<String>(groupName);
    }
    if (!nullToAbsent || uploadedAt != null) {
      map['uploaded_at'] = Variable<DateTime>(uploadedAt);
    }
    map['locked'] = Variable<bool>(locked);
    if (!nullToAbsent || pageCount != null) {
      map['page_count'] = Variable<int>(pageCount);
    }
    return map;
  }

  ChaptersCompanion toCompanion(bool nullToAbsent) {
    return ChaptersCompanion(
      id: Value(id),
      sourceEntryId: Value(sourceEntryId),
      sourceKey: Value(sourceKey),
      number: number == null && nullToAbsent
          ? const Value.absent()
          : Value(number),
      numberText: Value(numberText),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      volume: volume == null && nullToAbsent
          ? const Value.absent()
          : Value(volume),
      groupName: groupName == null && nullToAbsent
          ? const Value.absent()
          : Value(groupName),
      uploadedAt: uploadedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(uploadedAt),
      locked: Value(locked),
      pageCount: pageCount == null && nullToAbsent
          ? const Value.absent()
          : Value(pageCount),
    );
  }

  factory ChapterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterRow(
      id: serializer.fromJson<int>(json['id']),
      sourceEntryId: serializer.fromJson<int>(json['sourceEntryId']),
      sourceKey: serializer.fromJson<String>(json['sourceKey']),
      number: serializer.fromJson<double?>(json['number']),
      numberText: serializer.fromJson<String>(json['numberText']),
      name: serializer.fromJson<String?>(json['name']),
      volume: serializer.fromJson<String?>(json['volume']),
      groupName: serializer.fromJson<String?>(json['groupName']),
      uploadedAt: serializer.fromJson<DateTime?>(json['uploadedAt']),
      locked: serializer.fromJson<bool>(json['locked']),
      pageCount: serializer.fromJson<int?>(json['pageCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sourceEntryId': serializer.toJson<int>(sourceEntryId),
      'sourceKey': serializer.toJson<String>(sourceKey),
      'number': serializer.toJson<double?>(number),
      'numberText': serializer.toJson<String>(numberText),
      'name': serializer.toJson<String?>(name),
      'volume': serializer.toJson<String?>(volume),
      'groupName': serializer.toJson<String?>(groupName),
      'uploadedAt': serializer.toJson<DateTime?>(uploadedAt),
      'locked': serializer.toJson<bool>(locked),
      'pageCount': serializer.toJson<int?>(pageCount),
    };
  }

  ChapterRow copyWith({
    int? id,
    int? sourceEntryId,
    String? sourceKey,
    Value<double?> number = const Value.absent(),
    String? numberText,
    Value<String?> name = const Value.absent(),
    Value<String?> volume = const Value.absent(),
    Value<String?> groupName = const Value.absent(),
    Value<DateTime?> uploadedAt = const Value.absent(),
    bool? locked,
    Value<int?> pageCount = const Value.absent(),
  }) => ChapterRow(
    id: id ?? this.id,
    sourceEntryId: sourceEntryId ?? this.sourceEntryId,
    sourceKey: sourceKey ?? this.sourceKey,
    number: number.present ? number.value : this.number,
    numberText: numberText ?? this.numberText,
    name: name.present ? name.value : this.name,
    volume: volume.present ? volume.value : this.volume,
    groupName: groupName.present ? groupName.value : this.groupName,
    uploadedAt: uploadedAt.present ? uploadedAt.value : this.uploadedAt,
    locked: locked ?? this.locked,
    pageCount: pageCount.present ? pageCount.value : this.pageCount,
  );
  ChapterRow copyWithCompanion(ChaptersCompanion data) {
    return ChapterRow(
      id: data.id.present ? data.id.value : this.id,
      sourceEntryId: data.sourceEntryId.present
          ? data.sourceEntryId.value
          : this.sourceEntryId,
      sourceKey: data.sourceKey.present ? data.sourceKey.value : this.sourceKey,
      number: data.number.present ? data.number.value : this.number,
      numberText: data.numberText.present
          ? data.numberText.value
          : this.numberText,
      name: data.name.present ? data.name.value : this.name,
      volume: data.volume.present ? data.volume.value : this.volume,
      groupName: data.groupName.present ? data.groupName.value : this.groupName,
      uploadedAt: data.uploadedAt.present
          ? data.uploadedAt.value
          : this.uploadedAt,
      locked: data.locked.present ? data.locked.value : this.locked,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterRow(')
          ..write('id: $id, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('number: $number, ')
          ..write('numberText: $numberText, ')
          ..write('name: $name, ')
          ..write('volume: $volume, ')
          ..write('groupName: $groupName, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('locked: $locked, ')
          ..write('pageCount: $pageCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sourceEntryId,
    sourceKey,
    number,
    numberText,
    name,
    volume,
    groupName,
    uploadedAt,
    locked,
    pageCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterRow &&
          other.id == this.id &&
          other.sourceEntryId == this.sourceEntryId &&
          other.sourceKey == this.sourceKey &&
          other.number == this.number &&
          other.numberText == this.numberText &&
          other.name == this.name &&
          other.volume == this.volume &&
          other.groupName == this.groupName &&
          other.uploadedAt == this.uploadedAt &&
          other.locked == this.locked &&
          other.pageCount == this.pageCount);
}

class ChaptersCompanion extends UpdateCompanion<ChapterRow> {
  final Value<int> id;
  final Value<int> sourceEntryId;
  final Value<String> sourceKey;
  final Value<double?> number;
  final Value<String> numberText;
  final Value<String?> name;
  final Value<String?> volume;
  final Value<String?> groupName;
  final Value<DateTime?> uploadedAt;
  final Value<bool> locked;
  final Value<int?> pageCount;
  const ChaptersCompanion({
    this.id = const Value.absent(),
    this.sourceEntryId = const Value.absent(),
    this.sourceKey = const Value.absent(),
    this.number = const Value.absent(),
    this.numberText = const Value.absent(),
    this.name = const Value.absent(),
    this.volume = const Value.absent(),
    this.groupName = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.locked = const Value.absent(),
    this.pageCount = const Value.absent(),
  });
  ChaptersCompanion.insert({
    this.id = const Value.absent(),
    required int sourceEntryId,
    required String sourceKey,
    this.number = const Value.absent(),
    required String numberText,
    this.name = const Value.absent(),
    this.volume = const Value.absent(),
    this.groupName = const Value.absent(),
    this.uploadedAt = const Value.absent(),
    this.locked = const Value.absent(),
    this.pageCount = const Value.absent(),
  }) : sourceEntryId = Value(sourceEntryId),
       sourceKey = Value(sourceKey),
       numberText = Value(numberText);
  static Insertable<ChapterRow> custom({
    Expression<int>? id,
    Expression<int>? sourceEntryId,
    Expression<String>? sourceKey,
    Expression<double>? number,
    Expression<String>? numberText,
    Expression<String>? name,
    Expression<String>? volume,
    Expression<String>? groupName,
    Expression<DateTime>? uploadedAt,
    Expression<bool>? locked,
    Expression<int>? pageCount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sourceEntryId != null) 'source_entry_id': sourceEntryId,
      if (sourceKey != null) 'source_key': sourceKey,
      if (number != null) 'number': number,
      if (numberText != null) 'number_text': numberText,
      if (name != null) 'name': name,
      if (volume != null) 'volume': volume,
      if (groupName != null) 'group_name': groupName,
      if (uploadedAt != null) 'uploaded_at': uploadedAt,
      if (locked != null) 'locked': locked,
      if (pageCount != null) 'page_count': pageCount,
    });
  }

  ChaptersCompanion copyWith({
    Value<int>? id,
    Value<int>? sourceEntryId,
    Value<String>? sourceKey,
    Value<double?>? number,
    Value<String>? numberText,
    Value<String?>? name,
    Value<String?>? volume,
    Value<String?>? groupName,
    Value<DateTime?>? uploadedAt,
    Value<bool>? locked,
    Value<int?>? pageCount,
  }) {
    return ChaptersCompanion(
      id: id ?? this.id,
      sourceEntryId: sourceEntryId ?? this.sourceEntryId,
      sourceKey: sourceKey ?? this.sourceKey,
      number: number ?? this.number,
      numberText: numberText ?? this.numberText,
      name: name ?? this.name,
      volume: volume ?? this.volume,
      groupName: groupName ?? this.groupName,
      uploadedAt: uploadedAt ?? this.uploadedAt,
      locked: locked ?? this.locked,
      pageCount: pageCount ?? this.pageCount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sourceEntryId.present) {
      map['source_entry_id'] = Variable<int>(sourceEntryId.value);
    }
    if (sourceKey.present) {
      map['source_key'] = Variable<String>(sourceKey.value);
    }
    if (number.present) {
      map['number'] = Variable<double>(number.value);
    }
    if (numberText.present) {
      map['number_text'] = Variable<String>(numberText.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (volume.present) {
      map['volume'] = Variable<String>(volume.value);
    }
    if (groupName.present) {
      map['group_name'] = Variable<String>(groupName.value);
    }
    if (uploadedAt.present) {
      map['uploaded_at'] = Variable<DateTime>(uploadedAt.value);
    }
    if (locked.present) {
      map['locked'] = Variable<bool>(locked.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChaptersCompanion(')
          ..write('id: $id, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('sourceKey: $sourceKey, ')
          ..write('number: $number, ')
          ..write('numberText: $numberText, ')
          ..write('name: $name, ')
          ..write('volume: $volume, ')
          ..write('groupName: $groupName, ')
          ..write('uploadedAt: $uploadedAt, ')
          ..write('locked: $locked, ')
          ..write('pageCount: $pageCount')
          ..write(')'))
        .toString();
  }
}

class $LibraryEntriesTable extends LibraryEntries
    with TableInfo<$LibraryEntriesTable, LibraryEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _titleIdMeta = const VerificationMeta(
    'titleId',
  );
  @override
  late final GeneratedColumn<int> titleId = GeneratedColumn<int>(
    'title_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES titles (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<ReadingStatus?, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<ReadingStatus?>($LibraryEntriesTable.$converterstatusn);
  static const VerificationMeta _bookmarkedMeta = const VerificationMeta(
    'bookmarked',
  );
  @override
  late final GeneratedColumn<bool> bookmarked = GeneratedColumn<bool>(
    'bookmarked',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("bookmarked" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _preferredSourceEntryIdMeta =
      const VerificationMeta('preferredSourceEntryId');
  @override
  late final GeneratedColumn<int> preferredSourceEntryId = GeneratedColumn<int>(
    'preferred_source_entry_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES source_entries (id)',
    ),
  );
  static const VerificationMeta _lockSourceMeta = const VerificationMeta(
    'lockSource',
  );
  @override
  late final GeneratedColumn<bool> lockSource = GeneratedColumn<bool>(
    'lock_source',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("lock_source" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<DateTime> addedAt = GeneratedColumn<DateTime>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _statusChangedAtMeta = const VerificationMeta(
    'statusChangedAt',
  );
  @override
  late final GeneratedColumn<DateTime> statusChangedAt =
      GeneratedColumn<DateTime>(
        'status_changed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newChapterAtMeta = const VerificationMeta(
    'newChapterAt',
  );
  @override
  late final GeneratedColumn<DateTime> newChapterAt = GeneratedColumn<DateTime>(
    'new_chapter_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waitsForChapterMeta = const VerificationMeta(
    'waitsForChapter',
  );
  @override
  late final GeneratedColumn<bool> waitsForChapter = GeneratedColumn<bool>(
    'waits_for_chapter',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("waits_for_chapter" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    titleId,
    status,
    bookmarked,
    preferredSourceEntryId,
    lockSource,
    addedAt,
    statusChangedAt,
    completedAt,
    newChapterAt,
    waitsForChapter,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('title_id')) {
      context.handle(
        _titleIdMeta,
        titleId.isAcceptableOrUnknown(data['title_id']!, _titleIdMeta),
      );
    }
    if (data.containsKey('bookmarked')) {
      context.handle(
        _bookmarkedMeta,
        bookmarked.isAcceptableOrUnknown(data['bookmarked']!, _bookmarkedMeta),
      );
    }
    if (data.containsKey('preferred_source_entry_id')) {
      context.handle(
        _preferredSourceEntryIdMeta,
        preferredSourceEntryId.isAcceptableOrUnknown(
          data['preferred_source_entry_id']!,
          _preferredSourceEntryIdMeta,
        ),
      );
    }
    if (data.containsKey('lock_source')) {
      context.handle(
        _lockSourceMeta,
        lockSource.isAcceptableOrUnknown(data['lock_source']!, _lockSourceMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    if (data.containsKey('status_changed_at')) {
      context.handle(
        _statusChangedAtMeta,
        statusChangedAt.isAcceptableOrUnknown(
          data['status_changed_at']!,
          _statusChangedAtMeta,
        ),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('new_chapter_at')) {
      context.handle(
        _newChapterAtMeta,
        newChapterAt.isAcceptableOrUnknown(
          data['new_chapter_at']!,
          _newChapterAtMeta,
        ),
      );
    }
    if (data.containsKey('waits_for_chapter')) {
      context.handle(
        _waitsForChapterMeta,
        waitsForChapter.isAcceptableOrUnknown(
          data['waits_for_chapter']!,
          _waitsForChapterMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {titleId};
  @override
  LibraryEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryEntryRow(
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      )!,
      status: $LibraryEntriesTable.$converterstatusn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        ),
      ),
      bookmarked: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}bookmarked'],
      )!,
      preferredSourceEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}preferred_source_entry_id'],
      ),
      lockSource: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}lock_source'],
      )!,
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
      statusChangedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}status_changed_at'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      newChapterAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}new_chapter_at'],
      ),
      waitsForChapter: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}waits_for_chapter'],
      ),
    );
  }

  @override
  $LibraryEntriesTable createAlias(String alias) {
    return $LibraryEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ReadingStatus, String, String> $converterstatus =
      const EnumNameConverter<ReadingStatus>(ReadingStatus.values);
  static JsonTypeConverter2<ReadingStatus?, String?, String?>
  $converterstatusn = JsonTypeConverter2.asNullable($converterstatus);
}

class LibraryEntryRow extends DataClass implements Insertable<LibraryEntryRow> {
  final int titleId;
  final ReadingStatus? status;
  final bool bookmarked;
  final int? preferredSourceEntryId;
  final bool lockSource;
  final DateTime addedAt;
  final DateTime? statusChangedAt;
  final DateTime? completedAt;

  /// When a new chapter brought the title back to Reading; null once the user
  /// opens a chapter or moves the title. Since v2.
  final DateTime? newChapterAt;

  /// For a bookmarked title: true when the user had read everything and waits
  /// for more, false when it was set aside, null when not known yet. Since v2.
  final bool? waitsForChapter;
  const LibraryEntryRow({
    required this.titleId,
    this.status,
    required this.bookmarked,
    this.preferredSourceEntryId,
    required this.lockSource,
    required this.addedAt,
    this.statusChangedAt,
    this.completedAt,
    this.newChapterAt,
    this.waitsForChapter,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['title_id'] = Variable<int>(titleId);
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(
        $LibraryEntriesTable.$converterstatusn.toSql(status),
      );
    }
    map['bookmarked'] = Variable<bool>(bookmarked);
    if (!nullToAbsent || preferredSourceEntryId != null) {
      map['preferred_source_entry_id'] = Variable<int>(preferredSourceEntryId);
    }
    map['lock_source'] = Variable<bool>(lockSource);
    map['added_at'] = Variable<DateTime>(addedAt);
    if (!nullToAbsent || statusChangedAt != null) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt);
    }
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || newChapterAt != null) {
      map['new_chapter_at'] = Variable<DateTime>(newChapterAt);
    }
    if (!nullToAbsent || waitsForChapter != null) {
      map['waits_for_chapter'] = Variable<bool>(waitsForChapter);
    }
    return map;
  }

  LibraryEntriesCompanion toCompanion(bool nullToAbsent) {
    return LibraryEntriesCompanion(
      titleId: Value(titleId),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      bookmarked: Value(bookmarked),
      preferredSourceEntryId: preferredSourceEntryId == null && nullToAbsent
          ? const Value.absent()
          : Value(preferredSourceEntryId),
      lockSource: Value(lockSource),
      addedAt: Value(addedAt),
      statusChangedAt: statusChangedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(statusChangedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      newChapterAt: newChapterAt == null && nullToAbsent
          ? const Value.absent()
          : Value(newChapterAt),
      waitsForChapter: waitsForChapter == null && nullToAbsent
          ? const Value.absent()
          : Value(waitsForChapter),
    );
  }

  factory LibraryEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryEntryRow(
      titleId: serializer.fromJson<int>(json['titleId']),
      status: $LibraryEntriesTable.$converterstatusn.fromJson(
        serializer.fromJson<String?>(json['status']),
      ),
      bookmarked: serializer.fromJson<bool>(json['bookmarked']),
      preferredSourceEntryId: serializer.fromJson<int?>(
        json['preferredSourceEntryId'],
      ),
      lockSource: serializer.fromJson<bool>(json['lockSource']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
      statusChangedAt: serializer.fromJson<DateTime?>(json['statusChangedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      newChapterAt: serializer.fromJson<DateTime?>(json['newChapterAt']),
      waitsForChapter: serializer.fromJson<bool?>(json['waitsForChapter']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'titleId': serializer.toJson<int>(titleId),
      'status': serializer.toJson<String?>(
        $LibraryEntriesTable.$converterstatusn.toJson(status),
      ),
      'bookmarked': serializer.toJson<bool>(bookmarked),
      'preferredSourceEntryId': serializer.toJson<int?>(preferredSourceEntryId),
      'lockSource': serializer.toJson<bool>(lockSource),
      'addedAt': serializer.toJson<DateTime>(addedAt),
      'statusChangedAt': serializer.toJson<DateTime?>(statusChangedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'newChapterAt': serializer.toJson<DateTime?>(newChapterAt),
      'waitsForChapter': serializer.toJson<bool?>(waitsForChapter),
    };
  }

  LibraryEntryRow copyWith({
    int? titleId,
    Value<ReadingStatus?> status = const Value.absent(),
    bool? bookmarked,
    Value<int?> preferredSourceEntryId = const Value.absent(),
    bool? lockSource,
    DateTime? addedAt,
    Value<DateTime?> statusChangedAt = const Value.absent(),
    Value<DateTime?> completedAt = const Value.absent(),
    Value<DateTime?> newChapterAt = const Value.absent(),
    Value<bool?> waitsForChapter = const Value.absent(),
  }) => LibraryEntryRow(
    titleId: titleId ?? this.titleId,
    status: status.present ? status.value : this.status,
    bookmarked: bookmarked ?? this.bookmarked,
    preferredSourceEntryId: preferredSourceEntryId.present
        ? preferredSourceEntryId.value
        : this.preferredSourceEntryId,
    lockSource: lockSource ?? this.lockSource,
    addedAt: addedAt ?? this.addedAt,
    statusChangedAt: statusChangedAt.present
        ? statusChangedAt.value
        : this.statusChangedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    newChapterAt: newChapterAt.present ? newChapterAt.value : this.newChapterAt,
    waitsForChapter: waitsForChapter.present
        ? waitsForChapter.value
        : this.waitsForChapter,
  );
  LibraryEntryRow copyWithCompanion(LibraryEntriesCompanion data) {
    return LibraryEntryRow(
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      status: data.status.present ? data.status.value : this.status,
      bookmarked: data.bookmarked.present
          ? data.bookmarked.value
          : this.bookmarked,
      preferredSourceEntryId: data.preferredSourceEntryId.present
          ? data.preferredSourceEntryId.value
          : this.preferredSourceEntryId,
      lockSource: data.lockSource.present
          ? data.lockSource.value
          : this.lockSource,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      statusChangedAt: data.statusChangedAt.present
          ? data.statusChangedAt.value
          : this.statusChangedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      newChapterAt: data.newChapterAt.present
          ? data.newChapterAt.value
          : this.newChapterAt,
      waitsForChapter: data.waitsForChapter.present
          ? data.waitsForChapter.value
          : this.waitsForChapter,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryEntryRow(')
          ..write('titleId: $titleId, ')
          ..write('status: $status, ')
          ..write('bookmarked: $bookmarked, ')
          ..write('preferredSourceEntryId: $preferredSourceEntryId, ')
          ..write('lockSource: $lockSource, ')
          ..write('addedAt: $addedAt, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('newChapterAt: $newChapterAt, ')
          ..write('waitsForChapter: $waitsForChapter')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    titleId,
    status,
    bookmarked,
    preferredSourceEntryId,
    lockSource,
    addedAt,
    statusChangedAt,
    completedAt,
    newChapterAt,
    waitsForChapter,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryEntryRow &&
          other.titleId == this.titleId &&
          other.status == this.status &&
          other.bookmarked == this.bookmarked &&
          other.preferredSourceEntryId == this.preferredSourceEntryId &&
          other.lockSource == this.lockSource &&
          other.addedAt == this.addedAt &&
          other.statusChangedAt == this.statusChangedAt &&
          other.completedAt == this.completedAt &&
          other.newChapterAt == this.newChapterAt &&
          other.waitsForChapter == this.waitsForChapter);
}

class LibraryEntriesCompanion extends UpdateCompanion<LibraryEntryRow> {
  final Value<int> titleId;
  final Value<ReadingStatus?> status;
  final Value<bool> bookmarked;
  final Value<int?> preferredSourceEntryId;
  final Value<bool> lockSource;
  final Value<DateTime> addedAt;
  final Value<DateTime?> statusChangedAt;
  final Value<DateTime?> completedAt;
  final Value<DateTime?> newChapterAt;
  final Value<bool?> waitsForChapter;
  const LibraryEntriesCompanion({
    this.titleId = const Value.absent(),
    this.status = const Value.absent(),
    this.bookmarked = const Value.absent(),
    this.preferredSourceEntryId = const Value.absent(),
    this.lockSource = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.newChapterAt = const Value.absent(),
    this.waitsForChapter = const Value.absent(),
  });
  LibraryEntriesCompanion.insert({
    this.titleId = const Value.absent(),
    this.status = const Value.absent(),
    this.bookmarked = const Value.absent(),
    this.preferredSourceEntryId = const Value.absent(),
    this.lockSource = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.statusChangedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.newChapterAt = const Value.absent(),
    this.waitsForChapter = const Value.absent(),
  });
  static Insertable<LibraryEntryRow> custom({
    Expression<int>? titleId,
    Expression<String>? status,
    Expression<bool>? bookmarked,
    Expression<int>? preferredSourceEntryId,
    Expression<bool>? lockSource,
    Expression<DateTime>? addedAt,
    Expression<DateTime>? statusChangedAt,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? newChapterAt,
    Expression<bool>? waitsForChapter,
  }) {
    return RawValuesInsertable({
      if (titleId != null) 'title_id': titleId,
      if (status != null) 'status': status,
      if (bookmarked != null) 'bookmarked': bookmarked,
      if (preferredSourceEntryId != null)
        'preferred_source_entry_id': preferredSourceEntryId,
      if (lockSource != null) 'lock_source': lockSource,
      if (addedAt != null) 'added_at': addedAt,
      if (statusChangedAt != null) 'status_changed_at': statusChangedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (newChapterAt != null) 'new_chapter_at': newChapterAt,
      if (waitsForChapter != null) 'waits_for_chapter': waitsForChapter,
    });
  }

  LibraryEntriesCompanion copyWith({
    Value<int>? titleId,
    Value<ReadingStatus?>? status,
    Value<bool>? bookmarked,
    Value<int?>? preferredSourceEntryId,
    Value<bool>? lockSource,
    Value<DateTime>? addedAt,
    Value<DateTime?>? statusChangedAt,
    Value<DateTime?>? completedAt,
    Value<DateTime?>? newChapterAt,
    Value<bool?>? waitsForChapter,
  }) {
    return LibraryEntriesCompanion(
      titleId: titleId ?? this.titleId,
      status: status ?? this.status,
      bookmarked: bookmarked ?? this.bookmarked,
      preferredSourceEntryId:
          preferredSourceEntryId ?? this.preferredSourceEntryId,
      lockSource: lockSource ?? this.lockSource,
      addedAt: addedAt ?? this.addedAt,
      statusChangedAt: statusChangedAt ?? this.statusChangedAt,
      completedAt: completedAt ?? this.completedAt,
      newChapterAt: newChapterAt ?? this.newChapterAt,
      waitsForChapter: waitsForChapter ?? this.waitsForChapter,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (titleId.present) {
      map['title_id'] = Variable<int>(titleId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $LibraryEntriesTable.$converterstatusn.toSql(status.value),
      );
    }
    if (bookmarked.present) {
      map['bookmarked'] = Variable<bool>(bookmarked.value);
    }
    if (preferredSourceEntryId.present) {
      map['preferred_source_entry_id'] = Variable<int>(
        preferredSourceEntryId.value,
      );
    }
    if (lockSource.present) {
      map['lock_source'] = Variable<bool>(lockSource.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (statusChangedAt.present) {
      map['status_changed_at'] = Variable<DateTime>(statusChangedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (newChapterAt.present) {
      map['new_chapter_at'] = Variable<DateTime>(newChapterAt.value);
    }
    if (waitsForChapter.present) {
      map['waits_for_chapter'] = Variable<bool>(waitsForChapter.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LibraryEntriesCompanion(')
          ..write('titleId: $titleId, ')
          ..write('status: $status, ')
          ..write('bookmarked: $bookmarked, ')
          ..write('preferredSourceEntryId: $preferredSourceEntryId, ')
          ..write('lockSource: $lockSource, ')
          ..write('addedAt: $addedAt, ')
          ..write('statusChangedAt: $statusChangedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('newChapterAt: $newChapterAt, ')
          ..write('waitsForChapter: $waitsForChapter')
          ..write(')'))
        .toString();
  }
}

class $ProgressTable extends Progress
    with TableInfo<$ProgressTable, ProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _titleIdMeta = const VerificationMeta(
    'titleId',
  );
  @override
  late final GeneratedColumn<int> titleId = GeneratedColumn<int>(
    'title_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES titles (id)',
    ),
  );
  static const VerificationMeta _sourceEntryIdMeta = const VerificationMeta(
    'sourceEntryId',
  );
  @override
  late final GeneratedColumn<int> sourceEntryId = GeneratedColumn<int>(
    'source_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES source_entries (id)',
    ),
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
    'chapter_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES chapters (id)',
    ),
  );
  static const VerificationMeta _chapterNumberMeta = const VerificationMeta(
    'chapterNumber',
  );
  @override
  late final GeneratedColumn<double> chapterNumber = GeneratedColumn<double>(
    'chapter_number',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pageIndexMeta = const VerificationMeta(
    'pageIndex',
  );
  @override
  late final GeneratedColumn<int> pageIndex = GeneratedColumn<int>(
    'page_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pageOffsetMeta = const VerificationMeta(
    'pageOffset',
  );
  @override
  late final GeneratedColumn<double> pageOffset = GeneratedColumn<double>(
    'page_offset',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _chapterFractionMeta = const VerificationMeta(
    'chapterFraction',
  );
  @override
  late final GeneratedColumn<double> chapterFraction = GeneratedColumn<double>(
    'chapter_fraction',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    titleId,
    sourceEntryId,
    chapterId,
    chapterNumber,
    pageIndex,
    pageOffset,
    chapterFraction,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('title_id')) {
      context.handle(
        _titleIdMeta,
        titleId.isAcceptableOrUnknown(data['title_id']!, _titleIdMeta),
      );
    }
    if (data.containsKey('source_entry_id')) {
      context.handle(
        _sourceEntryIdMeta,
        sourceEntryId.isAcceptableOrUnknown(
          data['source_entry_id']!,
          _sourceEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceEntryIdMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_chapterIdMeta);
    }
    if (data.containsKey('chapter_number')) {
      context.handle(
        _chapterNumberMeta,
        chapterNumber.isAcceptableOrUnknown(
          data['chapter_number']!,
          _chapterNumberMeta,
        ),
      );
    }
    if (data.containsKey('page_index')) {
      context.handle(
        _pageIndexMeta,
        pageIndex.isAcceptableOrUnknown(data['page_index']!, _pageIndexMeta),
      );
    }
    if (data.containsKey('page_offset')) {
      context.handle(
        _pageOffsetMeta,
        pageOffset.isAcceptableOrUnknown(data['page_offset']!, _pageOffsetMeta),
      );
    }
    if (data.containsKey('chapter_fraction')) {
      context.handle(
        _chapterFractionMeta,
        chapterFraction.isAcceptableOrUnknown(
          data['chapter_fraction']!,
          _chapterFractionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {titleId};
  @override
  ProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressRow(
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      )!,
      sourceEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_entry_id'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_id'],
      )!,
      chapterNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chapter_number'],
      ),
      pageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_index'],
      )!,
      pageOffset: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}page_offset'],
      )!,
      chapterFraction: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}chapter_fraction'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ProgressTable createAlias(String alias) {
    return $ProgressTable(attachedDatabase, alias);
  }
}

class ProgressRow extends DataClass implements Insertable<ProgressRow> {
  final int titleId;
  final int sourceEntryId;
  final int chapterId;
  final double? chapterNumber;
  final int pageIndex;
  final double pageOffset;
  final double chapterFraction;
  final DateTime updatedAt;
  const ProgressRow({
    required this.titleId,
    required this.sourceEntryId,
    required this.chapterId,
    this.chapterNumber,
    required this.pageIndex,
    required this.pageOffset,
    required this.chapterFraction,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['title_id'] = Variable<int>(titleId);
    map['source_entry_id'] = Variable<int>(sourceEntryId);
    map['chapter_id'] = Variable<int>(chapterId);
    if (!nullToAbsent || chapterNumber != null) {
      map['chapter_number'] = Variable<double>(chapterNumber);
    }
    map['page_index'] = Variable<int>(pageIndex);
    map['page_offset'] = Variable<double>(pageOffset);
    map['chapter_fraction'] = Variable<double>(chapterFraction);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ProgressCompanion toCompanion(bool nullToAbsent) {
    return ProgressCompanion(
      titleId: Value(titleId),
      sourceEntryId: Value(sourceEntryId),
      chapterId: Value(chapterId),
      chapterNumber: chapterNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterNumber),
      pageIndex: Value(pageIndex),
      pageOffset: Value(pageOffset),
      chapterFraction: Value(chapterFraction),
      updatedAt: Value(updatedAt),
    );
  }

  factory ProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressRow(
      titleId: serializer.fromJson<int>(json['titleId']),
      sourceEntryId: serializer.fromJson<int>(json['sourceEntryId']),
      chapterId: serializer.fromJson<int>(json['chapterId']),
      chapterNumber: serializer.fromJson<double?>(json['chapterNumber']),
      pageIndex: serializer.fromJson<int>(json['pageIndex']),
      pageOffset: serializer.fromJson<double>(json['pageOffset']),
      chapterFraction: serializer.fromJson<double>(json['chapterFraction']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'titleId': serializer.toJson<int>(titleId),
      'sourceEntryId': serializer.toJson<int>(sourceEntryId),
      'chapterId': serializer.toJson<int>(chapterId),
      'chapterNumber': serializer.toJson<double?>(chapterNumber),
      'pageIndex': serializer.toJson<int>(pageIndex),
      'pageOffset': serializer.toJson<double>(pageOffset),
      'chapterFraction': serializer.toJson<double>(chapterFraction),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ProgressRow copyWith({
    int? titleId,
    int? sourceEntryId,
    int? chapterId,
    Value<double?> chapterNumber = const Value.absent(),
    int? pageIndex,
    double? pageOffset,
    double? chapterFraction,
    DateTime? updatedAt,
  }) => ProgressRow(
    titleId: titleId ?? this.titleId,
    sourceEntryId: sourceEntryId ?? this.sourceEntryId,
    chapterId: chapterId ?? this.chapterId,
    chapterNumber: chapterNumber.present
        ? chapterNumber.value
        : this.chapterNumber,
    pageIndex: pageIndex ?? this.pageIndex,
    pageOffset: pageOffset ?? this.pageOffset,
    chapterFraction: chapterFraction ?? this.chapterFraction,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ProgressRow copyWithCompanion(ProgressCompanion data) {
    return ProgressRow(
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      sourceEntryId: data.sourceEntryId.present
          ? data.sourceEntryId.value
          : this.sourceEntryId,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      chapterNumber: data.chapterNumber.present
          ? data.chapterNumber.value
          : this.chapterNumber,
      pageIndex: data.pageIndex.present ? data.pageIndex.value : this.pageIndex,
      pageOffset: data.pageOffset.present
          ? data.pageOffset.value
          : this.pageOffset,
      chapterFraction: data.chapterFraction.present
          ? data.chapterFraction.value
          : this.chapterFraction,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressRow(')
          ..write('titleId: $titleId, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('chapterId: $chapterId, ')
          ..write('chapterNumber: $chapterNumber, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('pageOffset: $pageOffset, ')
          ..write('chapterFraction: $chapterFraction, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    titleId,
    sourceEntryId,
    chapterId,
    chapterNumber,
    pageIndex,
    pageOffset,
    chapterFraction,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressRow &&
          other.titleId == this.titleId &&
          other.sourceEntryId == this.sourceEntryId &&
          other.chapterId == this.chapterId &&
          other.chapterNumber == this.chapterNumber &&
          other.pageIndex == this.pageIndex &&
          other.pageOffset == this.pageOffset &&
          other.chapterFraction == this.chapterFraction &&
          other.updatedAt == this.updatedAt);
}

class ProgressCompanion extends UpdateCompanion<ProgressRow> {
  final Value<int> titleId;
  final Value<int> sourceEntryId;
  final Value<int> chapterId;
  final Value<double?> chapterNumber;
  final Value<int> pageIndex;
  final Value<double> pageOffset;
  final Value<double> chapterFraction;
  final Value<DateTime> updatedAt;
  const ProgressCompanion({
    this.titleId = const Value.absent(),
    this.sourceEntryId = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.chapterNumber = const Value.absent(),
    this.pageIndex = const Value.absent(),
    this.pageOffset = const Value.absent(),
    this.chapterFraction = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ProgressCompanion.insert({
    this.titleId = const Value.absent(),
    required int sourceEntryId,
    required int chapterId,
    this.chapterNumber = const Value.absent(),
    this.pageIndex = const Value.absent(),
    this.pageOffset = const Value.absent(),
    this.chapterFraction = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : sourceEntryId = Value(sourceEntryId),
       chapterId = Value(chapterId);
  static Insertable<ProgressRow> custom({
    Expression<int>? titleId,
    Expression<int>? sourceEntryId,
    Expression<int>? chapterId,
    Expression<double>? chapterNumber,
    Expression<int>? pageIndex,
    Expression<double>? pageOffset,
    Expression<double>? chapterFraction,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (titleId != null) 'title_id': titleId,
      if (sourceEntryId != null) 'source_entry_id': sourceEntryId,
      if (chapterId != null) 'chapter_id': chapterId,
      if (chapterNumber != null) 'chapter_number': chapterNumber,
      if (pageIndex != null) 'page_index': pageIndex,
      if (pageOffset != null) 'page_offset': pageOffset,
      if (chapterFraction != null) 'chapter_fraction': chapterFraction,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ProgressCompanion copyWith({
    Value<int>? titleId,
    Value<int>? sourceEntryId,
    Value<int>? chapterId,
    Value<double?>? chapterNumber,
    Value<int>? pageIndex,
    Value<double>? pageOffset,
    Value<double>? chapterFraction,
    Value<DateTime>? updatedAt,
  }) {
    return ProgressCompanion(
      titleId: titleId ?? this.titleId,
      sourceEntryId: sourceEntryId ?? this.sourceEntryId,
      chapterId: chapterId ?? this.chapterId,
      chapterNumber: chapterNumber ?? this.chapterNumber,
      pageIndex: pageIndex ?? this.pageIndex,
      pageOffset: pageOffset ?? this.pageOffset,
      chapterFraction: chapterFraction ?? this.chapterFraction,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (titleId.present) {
      map['title_id'] = Variable<int>(titleId.value);
    }
    if (sourceEntryId.present) {
      map['source_entry_id'] = Variable<int>(sourceEntryId.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (chapterNumber.present) {
      map['chapter_number'] = Variable<double>(chapterNumber.value);
    }
    if (pageIndex.present) {
      map['page_index'] = Variable<int>(pageIndex.value);
    }
    if (pageOffset.present) {
      map['page_offset'] = Variable<double>(pageOffset.value);
    }
    if (chapterFraction.present) {
      map['chapter_fraction'] = Variable<double>(chapterFraction.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressCompanion(')
          ..write('titleId: $titleId, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('chapterId: $chapterId, ')
          ..write('chapterNumber: $chapterNumber, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('pageOffset: $pageOffset, ')
          ..write('chapterFraction: $chapterFraction, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ChapterReadsTable extends ChapterReads
    with TableInfo<$ChapterReadsTable, ChapterReadRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChapterReadsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _titleIdMeta = const VerificationMeta(
    'titleId',
  );
  @override
  late final GeneratedColumn<int> titleId = GeneratedColumn<int>(
    'title_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES titles (id)',
    ),
  );
  static const VerificationMeta _readKeyMeta = const VerificationMeta(
    'readKey',
  );
  @override
  late final GeneratedColumn<String> readKey = GeneratedColumn<String>(
    'read_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chapterIdMeta = const VerificationMeta(
    'chapterId',
  );
  @override
  late final GeneratedColumn<int> chapterId = GeneratedColumn<int>(
    'chapter_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceEntryIdMeta = const VerificationMeta(
    'sourceEntryId',
  );
  @override
  late final GeneratedColumn<int> sourceEntryId = GeneratedColumn<int>(
    'source_entry_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedMeta = const VerificationMeta(
    'completed',
  );
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
    'completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lastFractionMeta = const VerificationMeta(
    'lastFraction',
  );
  @override
  late final GeneratedColumn<double> lastFraction = GeneratedColumn<double>(
    'last_fraction',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _firstReadAtMeta = const VerificationMeta(
    'firstReadAt',
  );
  @override
  late final GeneratedColumn<DateTime> firstReadAt = GeneratedColumn<DateTime>(
    'first_read_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _lastReadAtMeta = const VerificationMeta(
    'lastReadAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReadAt = GeneratedColumn<DateTime>(
    'last_read_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    titleId,
    readKey,
    chapterId,
    sourceEntryId,
    completed,
    lastFraction,
    firstReadAt,
    lastReadAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'chapter_reads';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChapterReadRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('title_id')) {
      context.handle(
        _titleIdMeta,
        titleId.isAcceptableOrUnknown(data['title_id']!, _titleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_titleIdMeta);
    }
    if (data.containsKey('read_key')) {
      context.handle(
        _readKeyMeta,
        readKey.isAcceptableOrUnknown(data['read_key']!, _readKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_readKeyMeta);
    }
    if (data.containsKey('chapter_id')) {
      context.handle(
        _chapterIdMeta,
        chapterId.isAcceptableOrUnknown(data['chapter_id']!, _chapterIdMeta),
      );
    }
    if (data.containsKey('source_entry_id')) {
      context.handle(
        _sourceEntryIdMeta,
        sourceEntryId.isAcceptableOrUnknown(
          data['source_entry_id']!,
          _sourceEntryIdMeta,
        ),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('last_fraction')) {
      context.handle(
        _lastFractionMeta,
        lastFraction.isAcceptableOrUnknown(
          data['last_fraction']!,
          _lastFractionMeta,
        ),
      );
    }
    if (data.containsKey('first_read_at')) {
      context.handle(
        _firstReadAtMeta,
        firstReadAt.isAcceptableOrUnknown(
          data['first_read_at']!,
          _firstReadAtMeta,
        ),
      );
    }
    if (data.containsKey('last_read_at')) {
      context.handle(
        _lastReadAtMeta,
        lastReadAt.isAcceptableOrUnknown(
          data['last_read_at']!,
          _lastReadAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {titleId, readKey};
  @override
  ChapterReadRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChapterReadRow(
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      )!,
      readKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}read_key'],
      )!,
      chapterId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}chapter_id'],
      ),
      sourceEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_entry_id'],
      ),
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      lastFraction: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}last_fraction'],
      )!,
      firstReadAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_read_at'],
      )!,
      lastReadAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_read_at'],
      )!,
    );
  }

  @override
  $ChapterReadsTable createAlias(String alias) {
    return $ChapterReadsTable(attachedDatabase, alias);
  }
}

class ChapterReadRow extends DataClass implements Insertable<ChapterReadRow> {
  final int titleId;
  final String readKey;
  final int? chapterId;
  final int? sourceEntryId;
  final bool completed;
  final double lastFraction;
  final DateTime firstReadAt;
  final DateTime lastReadAt;
  const ChapterReadRow({
    required this.titleId,
    required this.readKey,
    this.chapterId,
    this.sourceEntryId,
    required this.completed,
    required this.lastFraction,
    required this.firstReadAt,
    required this.lastReadAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['title_id'] = Variable<int>(titleId);
    map['read_key'] = Variable<String>(readKey);
    if (!nullToAbsent || chapterId != null) {
      map['chapter_id'] = Variable<int>(chapterId);
    }
    if (!nullToAbsent || sourceEntryId != null) {
      map['source_entry_id'] = Variable<int>(sourceEntryId);
    }
    map['completed'] = Variable<bool>(completed);
    map['last_fraction'] = Variable<double>(lastFraction);
    map['first_read_at'] = Variable<DateTime>(firstReadAt);
    map['last_read_at'] = Variable<DateTime>(lastReadAt);
    return map;
  }

  ChapterReadsCompanion toCompanion(bool nullToAbsent) {
    return ChapterReadsCompanion(
      titleId: Value(titleId),
      readKey: Value(readKey),
      chapterId: chapterId == null && nullToAbsent
          ? const Value.absent()
          : Value(chapterId),
      sourceEntryId: sourceEntryId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceEntryId),
      completed: Value(completed),
      lastFraction: Value(lastFraction),
      firstReadAt: Value(firstReadAt),
      lastReadAt: Value(lastReadAt),
    );
  }

  factory ChapterReadRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChapterReadRow(
      titleId: serializer.fromJson<int>(json['titleId']),
      readKey: serializer.fromJson<String>(json['readKey']),
      chapterId: serializer.fromJson<int?>(json['chapterId']),
      sourceEntryId: serializer.fromJson<int?>(json['sourceEntryId']),
      completed: serializer.fromJson<bool>(json['completed']),
      lastFraction: serializer.fromJson<double>(json['lastFraction']),
      firstReadAt: serializer.fromJson<DateTime>(json['firstReadAt']),
      lastReadAt: serializer.fromJson<DateTime>(json['lastReadAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'titleId': serializer.toJson<int>(titleId),
      'readKey': serializer.toJson<String>(readKey),
      'chapterId': serializer.toJson<int?>(chapterId),
      'sourceEntryId': serializer.toJson<int?>(sourceEntryId),
      'completed': serializer.toJson<bool>(completed),
      'lastFraction': serializer.toJson<double>(lastFraction),
      'firstReadAt': serializer.toJson<DateTime>(firstReadAt),
      'lastReadAt': serializer.toJson<DateTime>(lastReadAt),
    };
  }

  ChapterReadRow copyWith({
    int? titleId,
    String? readKey,
    Value<int?> chapterId = const Value.absent(),
    Value<int?> sourceEntryId = const Value.absent(),
    bool? completed,
    double? lastFraction,
    DateTime? firstReadAt,
    DateTime? lastReadAt,
  }) => ChapterReadRow(
    titleId: titleId ?? this.titleId,
    readKey: readKey ?? this.readKey,
    chapterId: chapterId.present ? chapterId.value : this.chapterId,
    sourceEntryId: sourceEntryId.present
        ? sourceEntryId.value
        : this.sourceEntryId,
    completed: completed ?? this.completed,
    lastFraction: lastFraction ?? this.lastFraction,
    firstReadAt: firstReadAt ?? this.firstReadAt,
    lastReadAt: lastReadAt ?? this.lastReadAt,
  );
  ChapterReadRow copyWithCompanion(ChapterReadsCompanion data) {
    return ChapterReadRow(
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      readKey: data.readKey.present ? data.readKey.value : this.readKey,
      chapterId: data.chapterId.present ? data.chapterId.value : this.chapterId,
      sourceEntryId: data.sourceEntryId.present
          ? data.sourceEntryId.value
          : this.sourceEntryId,
      completed: data.completed.present ? data.completed.value : this.completed,
      lastFraction: data.lastFraction.present
          ? data.lastFraction.value
          : this.lastFraction,
      firstReadAt: data.firstReadAt.present
          ? data.firstReadAt.value
          : this.firstReadAt,
      lastReadAt: data.lastReadAt.present
          ? data.lastReadAt.value
          : this.lastReadAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChapterReadRow(')
          ..write('titleId: $titleId, ')
          ..write('readKey: $readKey, ')
          ..write('chapterId: $chapterId, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('completed: $completed, ')
          ..write('lastFraction: $lastFraction, ')
          ..write('firstReadAt: $firstReadAt, ')
          ..write('lastReadAt: $lastReadAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    titleId,
    readKey,
    chapterId,
    sourceEntryId,
    completed,
    lastFraction,
    firstReadAt,
    lastReadAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChapterReadRow &&
          other.titleId == this.titleId &&
          other.readKey == this.readKey &&
          other.chapterId == this.chapterId &&
          other.sourceEntryId == this.sourceEntryId &&
          other.completed == this.completed &&
          other.lastFraction == this.lastFraction &&
          other.firstReadAt == this.firstReadAt &&
          other.lastReadAt == this.lastReadAt);
}

class ChapterReadsCompanion extends UpdateCompanion<ChapterReadRow> {
  final Value<int> titleId;
  final Value<String> readKey;
  final Value<int?> chapterId;
  final Value<int?> sourceEntryId;
  final Value<bool> completed;
  final Value<double> lastFraction;
  final Value<DateTime> firstReadAt;
  final Value<DateTime> lastReadAt;
  final Value<int> rowid;
  const ChapterReadsCompanion({
    this.titleId = const Value.absent(),
    this.readKey = const Value.absent(),
    this.chapterId = const Value.absent(),
    this.sourceEntryId = const Value.absent(),
    this.completed = const Value.absent(),
    this.lastFraction = const Value.absent(),
    this.firstReadAt = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChapterReadsCompanion.insert({
    required int titleId,
    required String readKey,
    this.chapterId = const Value.absent(),
    this.sourceEntryId = const Value.absent(),
    this.completed = const Value.absent(),
    this.lastFraction = const Value.absent(),
    this.firstReadAt = const Value.absent(),
    this.lastReadAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : titleId = Value(titleId),
       readKey = Value(readKey);
  static Insertable<ChapterReadRow> custom({
    Expression<int>? titleId,
    Expression<String>? readKey,
    Expression<int>? chapterId,
    Expression<int>? sourceEntryId,
    Expression<bool>? completed,
    Expression<double>? lastFraction,
    Expression<DateTime>? firstReadAt,
    Expression<DateTime>? lastReadAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (titleId != null) 'title_id': titleId,
      if (readKey != null) 'read_key': readKey,
      if (chapterId != null) 'chapter_id': chapterId,
      if (sourceEntryId != null) 'source_entry_id': sourceEntryId,
      if (completed != null) 'completed': completed,
      if (lastFraction != null) 'last_fraction': lastFraction,
      if (firstReadAt != null) 'first_read_at': firstReadAt,
      if (lastReadAt != null) 'last_read_at': lastReadAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChapterReadsCompanion copyWith({
    Value<int>? titleId,
    Value<String>? readKey,
    Value<int?>? chapterId,
    Value<int?>? sourceEntryId,
    Value<bool>? completed,
    Value<double>? lastFraction,
    Value<DateTime>? firstReadAt,
    Value<DateTime>? lastReadAt,
    Value<int>? rowid,
  }) {
    return ChapterReadsCompanion(
      titleId: titleId ?? this.titleId,
      readKey: readKey ?? this.readKey,
      chapterId: chapterId ?? this.chapterId,
      sourceEntryId: sourceEntryId ?? this.sourceEntryId,
      completed: completed ?? this.completed,
      lastFraction: lastFraction ?? this.lastFraction,
      firstReadAt: firstReadAt ?? this.firstReadAt,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (titleId.present) {
      map['title_id'] = Variable<int>(titleId.value);
    }
    if (readKey.present) {
      map['read_key'] = Variable<String>(readKey.value);
    }
    if (chapterId.present) {
      map['chapter_id'] = Variable<int>(chapterId.value);
    }
    if (sourceEntryId.present) {
      map['source_entry_id'] = Variable<int>(sourceEntryId.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (lastFraction.present) {
      map['last_fraction'] = Variable<double>(lastFraction.value);
    }
    if (firstReadAt.present) {
      map['first_read_at'] = Variable<DateTime>(firstReadAt.value);
    }
    if (lastReadAt.present) {
      map['last_read_at'] = Variable<DateTime>(lastReadAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChapterReadsCompanion(')
          ..write('titleId: $titleId, ')
          ..write('readKey: $readKey, ')
          ..write('chapterId: $chapterId, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('completed: $completed, ')
          ..write('lastFraction: $lastFraction, ')
          ..write('firstReadAt: $firstReadAt, ')
          ..write('lastReadAt: $lastReadAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LinkRejectionsTable extends LinkRejections
    with TableInfo<$LinkRejectionsTable, LinkRejectionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LinkRejectionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _titleIdMeta = const VerificationMeta(
    'titleId',
  );
  @override
  late final GeneratedColumn<int> titleId = GeneratedColumn<int>(
    'title_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES titles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sourceEntryIdMeta = const VerificationMeta(
    'sourceEntryId',
  );
  @override
  late final GeneratedColumn<int> sourceEntryId = GeneratedColumn<int>(
    'source_entry_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES source_entries (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _rejectedAtMeta = const VerificationMeta(
    'rejectedAt',
  );
  @override
  late final GeneratedColumn<DateTime> rejectedAt = GeneratedColumn<DateTime>(
    'rejected_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [titleId, sourceEntryId, rejectedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'link_rejections';
  @override
  VerificationContext validateIntegrity(
    Insertable<LinkRejectionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('title_id')) {
      context.handle(
        _titleIdMeta,
        titleId.isAcceptableOrUnknown(data['title_id']!, _titleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_titleIdMeta);
    }
    if (data.containsKey('source_entry_id')) {
      context.handle(
        _sourceEntryIdMeta,
        sourceEntryId.isAcceptableOrUnknown(
          data['source_entry_id']!,
          _sourceEntryIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sourceEntryIdMeta);
    }
    if (data.containsKey('rejected_at')) {
      context.handle(
        _rejectedAtMeta,
        rejectedAt.isAcceptableOrUnknown(data['rejected_at']!, _rejectedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {titleId, sourceEntryId};
  @override
  LinkRejectionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LinkRejectionRow(
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      )!,
      sourceEntryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_entry_id'],
      )!,
      rejectedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rejected_at'],
      )!,
    );
  }

  @override
  $LinkRejectionsTable createAlias(String alias) {
    return $LinkRejectionsTable(attachedDatabase, alias);
  }
}

class LinkRejectionRow extends DataClass
    implements Insertable<LinkRejectionRow> {
  final int titleId;
  final int sourceEntryId;
  final DateTime rejectedAt;
  const LinkRejectionRow({
    required this.titleId,
    required this.sourceEntryId,
    required this.rejectedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['title_id'] = Variable<int>(titleId);
    map['source_entry_id'] = Variable<int>(sourceEntryId);
    map['rejected_at'] = Variable<DateTime>(rejectedAt);
    return map;
  }

  LinkRejectionsCompanion toCompanion(bool nullToAbsent) {
    return LinkRejectionsCompanion(
      titleId: Value(titleId),
      sourceEntryId: Value(sourceEntryId),
      rejectedAt: Value(rejectedAt),
    );
  }

  factory LinkRejectionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LinkRejectionRow(
      titleId: serializer.fromJson<int>(json['titleId']),
      sourceEntryId: serializer.fromJson<int>(json['sourceEntryId']),
      rejectedAt: serializer.fromJson<DateTime>(json['rejectedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'titleId': serializer.toJson<int>(titleId),
      'sourceEntryId': serializer.toJson<int>(sourceEntryId),
      'rejectedAt': serializer.toJson<DateTime>(rejectedAt),
    };
  }

  LinkRejectionRow copyWith({
    int? titleId,
    int? sourceEntryId,
    DateTime? rejectedAt,
  }) => LinkRejectionRow(
    titleId: titleId ?? this.titleId,
    sourceEntryId: sourceEntryId ?? this.sourceEntryId,
    rejectedAt: rejectedAt ?? this.rejectedAt,
  );
  LinkRejectionRow copyWithCompanion(LinkRejectionsCompanion data) {
    return LinkRejectionRow(
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      sourceEntryId: data.sourceEntryId.present
          ? data.sourceEntryId.value
          : this.sourceEntryId,
      rejectedAt: data.rejectedAt.present
          ? data.rejectedAt.value
          : this.rejectedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LinkRejectionRow(')
          ..write('titleId: $titleId, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('rejectedAt: $rejectedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(titleId, sourceEntryId, rejectedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LinkRejectionRow &&
          other.titleId == this.titleId &&
          other.sourceEntryId == this.sourceEntryId &&
          other.rejectedAt == this.rejectedAt);
}

class LinkRejectionsCompanion extends UpdateCompanion<LinkRejectionRow> {
  final Value<int> titleId;
  final Value<int> sourceEntryId;
  final Value<DateTime> rejectedAt;
  final Value<int> rowid;
  const LinkRejectionsCompanion({
    this.titleId = const Value.absent(),
    this.sourceEntryId = const Value.absent(),
    this.rejectedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LinkRejectionsCompanion.insert({
    required int titleId,
    required int sourceEntryId,
    this.rejectedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : titleId = Value(titleId),
       sourceEntryId = Value(sourceEntryId);
  static Insertable<LinkRejectionRow> custom({
    Expression<int>? titleId,
    Expression<int>? sourceEntryId,
    Expression<DateTime>? rejectedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (titleId != null) 'title_id': titleId,
      if (sourceEntryId != null) 'source_entry_id': sourceEntryId,
      if (rejectedAt != null) 'rejected_at': rejectedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LinkRejectionsCompanion copyWith({
    Value<int>? titleId,
    Value<int>? sourceEntryId,
    Value<DateTime>? rejectedAt,
    Value<int>? rowid,
  }) {
    return LinkRejectionsCompanion(
      titleId: titleId ?? this.titleId,
      sourceEntryId: sourceEntryId ?? this.sourceEntryId,
      rejectedAt: rejectedAt ?? this.rejectedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (titleId.present) {
      map['title_id'] = Variable<int>(titleId.value);
    }
    if (sourceEntryId.present) {
      map['source_entry_id'] = Variable<int>(sourceEntryId.value);
    }
    if (rejectedAt.present) {
      map['rejected_at'] = Variable<DateTime>(rejectedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LinkRejectionsCompanion(')
          ..write('titleId: $titleId, ')
          ..write('sourceEntryId: $sourceEntryId, ')
          ..write('rejectedAt: $rejectedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CatalogCacheTable extends CatalogCache
    with TableInfo<$CatalogCacheTable, CatalogCacheRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CatalogCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<String> sourceId = GeneratedColumn<String>(
    'source_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<String> section = GeneratedColumn<String>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageMeta = const VerificationMeta('page');
  @override
  late final GeneratedColumn<int> page = GeneratedColumn<int>(
    'page',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    sourceId,
    section,
    page,
    payload,
    fetchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'catalog_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<CatalogCacheRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceIdMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('page')) {
      context.handle(
        _pageMeta,
        page.isAcceptableOrUnknown(data['page']!, _pageMeta),
      );
    } else if (isInserting) {
      context.missing(_pageMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {sourceId, section, page};
  @override
  CatalogCacheRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CatalogCacheRow(
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_id'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}section'],
      )!,
      page: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $CatalogCacheTable createAlias(String alias) {
    return $CatalogCacheTable(attachedDatabase, alias);
  }
}

class CatalogCacheRow extends DataClass implements Insertable<CatalogCacheRow> {
  final String sourceId;
  final String section;
  final int page;
  final String payload;
  final DateTime fetchedAt;
  const CatalogCacheRow({
    required this.sourceId,
    required this.section,
    required this.page,
    required this.payload,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['source_id'] = Variable<String>(sourceId);
    map['section'] = Variable<String>(section);
    map['page'] = Variable<int>(page);
    map['payload'] = Variable<String>(payload);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  CatalogCacheCompanion toCompanion(bool nullToAbsent) {
    return CatalogCacheCompanion(
      sourceId: Value(sourceId),
      section: Value(section),
      page: Value(page),
      payload: Value(payload),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory CatalogCacheRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CatalogCacheRow(
      sourceId: serializer.fromJson<String>(json['sourceId']),
      section: serializer.fromJson<String>(json['section']),
      page: serializer.fromJson<int>(json['page']),
      payload: serializer.fromJson<String>(json['payload']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'sourceId': serializer.toJson<String>(sourceId),
      'section': serializer.toJson<String>(section),
      'page': serializer.toJson<int>(page),
      'payload': serializer.toJson<String>(payload),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  CatalogCacheRow copyWith({
    String? sourceId,
    String? section,
    int? page,
    String? payload,
    DateTime? fetchedAt,
  }) => CatalogCacheRow(
    sourceId: sourceId ?? this.sourceId,
    section: section ?? this.section,
    page: page ?? this.page,
    payload: payload ?? this.payload,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  CatalogCacheRow copyWithCompanion(CatalogCacheCompanion data) {
    return CatalogCacheRow(
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      section: data.section.present ? data.section.value : this.section,
      page: data.page.present ? data.page.value : this.page,
      payload: data.payload.present ? data.payload.value : this.payload,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CatalogCacheRow(')
          ..write('sourceId: $sourceId, ')
          ..write('section: $section, ')
          ..write('page: $page, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(sourceId, section, page, payload, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CatalogCacheRow &&
          other.sourceId == this.sourceId &&
          other.section == this.section &&
          other.page == this.page &&
          other.payload == this.payload &&
          other.fetchedAt == this.fetchedAt);
}

class CatalogCacheCompanion extends UpdateCompanion<CatalogCacheRow> {
  final Value<String> sourceId;
  final Value<String> section;
  final Value<int> page;
  final Value<String> payload;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const CatalogCacheCompanion({
    this.sourceId = const Value.absent(),
    this.section = const Value.absent(),
    this.page = const Value.absent(),
    this.payload = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CatalogCacheCompanion.insert({
    required String sourceId,
    required String section,
    required int page,
    required String payload,
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : sourceId = Value(sourceId),
       section = Value(section),
       page = Value(page),
       payload = Value(payload);
  static Insertable<CatalogCacheRow> custom({
    Expression<String>? sourceId,
    Expression<String>? section,
    Expression<int>? page,
    Expression<String>? payload,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (sourceId != null) 'source_id': sourceId,
      if (section != null) 'section': section,
      if (page != null) 'page': page,
      if (payload != null) 'payload': payload,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CatalogCacheCompanion copyWith({
    Value<String>? sourceId,
    Value<String>? section,
    Value<int>? page,
    Value<String>? payload,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return CatalogCacheCompanion(
      sourceId: sourceId ?? this.sourceId,
      section: section ?? this.section,
      page: page ?? this.page,
      payload: payload ?? this.payload,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (sourceId.present) {
      map['source_id'] = Variable<String>(sourceId.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(section.value);
    }
    if (page.present) {
      map['page'] = Variable<int>(page.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CatalogCacheCompanion(')
          ..write('sourceId: $sourceId, ')
          ..write('section: $section, ')
          ..write('page: $page, ')
          ..write('payload: $payload, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SourcesTable sources = $SourcesTable(this);
  late final $TitlesTable titles = $TitlesTable(this);
  late final $TitleAliasesTable titleAliases = $TitleAliasesTable(this);
  late final $SourceEntriesTable sourceEntries = $SourceEntriesTable(this);
  late final $ChaptersTable chapters = $ChaptersTable(this);
  late final $LibraryEntriesTable libraryEntries = $LibraryEntriesTable(this);
  late final $ProgressTable progress = $ProgressTable(this);
  late final $ChapterReadsTable chapterReads = $ChapterReadsTable(this);
  late final $LinkRejectionsTable linkRejections = $LinkRejectionsTable(this);
  late final $CatalogCacheTable catalogCache = $CatalogCacheTable(this);
  late final Index titlesNormalizedName = Index(
    'titles_normalized_name',
    'CREATE INDEX titles_normalized_name ON titles (normalized_name)',
  );
  late final Index titleAliasesNormalized = Index(
    'title_aliases_normalized',
    'CREATE INDEX title_aliases_normalized ON title_aliases (normalized_alias)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sources,
    titles,
    titleAliases,
    sourceEntries,
    chapters,
    libraryEntries,
    progress,
    chapterReads,
    linkRejections,
    catalogCache,
    titlesNormalizedName,
    titleAliasesNormalized,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'titles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('title_aliases', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'source_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('chapters', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'titles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('link_rejections', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'source_entries',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('link_rejections', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SourcesTableCreateCompanionBuilder = SourcesCompanion Function({
  required String id,
  Value<String> kind,
  Value<String?> engine,
  Value<String?> baseUrl,
  Value<String?> overrides,
  required String name,
  Value<bool> enabled,
  Value<bool> inCatalog,
  Value<bool> isPrimary,
  Value<int> priority,
  Value<DateTime?> lastOkAt,
  Value<String?> lastError,
  Value<int> rowid,
});
typedef $$SourcesTableUpdateCompanionBuilder = SourcesCompanion Function({
  Value<String> id,
  Value<String> kind,
  Value<String?> engine,
  Value<String?> baseUrl,
  Value<String?> overrides,
  Value<String> name,
  Value<bool> enabled,
  Value<bool> inCatalog,
  Value<bool> isPrimary,
  Value<int> priority,
  Value<DateTime?> lastOkAt,
  Value<String?> lastError,
  Value<int> rowid,
});

final class $$SourcesTableReferences
    extends BaseReferences<_$AppDatabase, $SourcesTable, SourceRow> {
  $$SourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SourceEntriesTable, List<SourceEntryRow>>
  _sourceEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sourceEntries,
    aliasName: 'sources__id__source_entries__source_id',
  );

  $$SourceEntriesTableProcessedTableManager get sourceEntriesRefs {
    final manager = $$SourceEntriesTableTableManager(
      $_db,
      $_db.sourceEntries,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_sourceEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SourcesTableFilterComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overrides => $composableBuilder(
    column: $table.overrides,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get inCatalog => $composableBuilder(
    column: $table.inCatalog,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastOkAt => $composableBuilder(
    column: $table.lastOkAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> sourceEntriesRefs(
    Expression<bool> Function($$SourceEntriesTableFilterComposer f) f,
  ) {
    final $$SourceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableFilterComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourcesTableOrderingComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get engine => $composableBuilder(
    column: $table.engine,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baseUrl => $composableBuilder(
    column: $table.baseUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overrides => $composableBuilder(
    column: $table.overrides,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get inCatalog => $composableBuilder(
    column: $table.inCatalog,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPrimary => $composableBuilder(
    column: $table.isPrimary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priority => $composableBuilder(
    column: $table.priority,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastOkAt => $composableBuilder(
    column: $table.lastOkAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SourcesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SourcesTable> {
  $$SourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get engine =>
      $composableBuilder(column: $table.engine, builder: (column) => column);

  GeneratedColumn<String> get baseUrl =>
      $composableBuilder(column: $table.baseUrl, builder: (column) => column);

  GeneratedColumn<String> get overrides =>
      $composableBuilder(column: $table.overrides, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<bool> get inCatalog =>
      $composableBuilder(column: $table.inCatalog, builder: (column) => column);

  GeneratedColumn<bool> get isPrimary =>
      $composableBuilder(column: $table.isPrimary, builder: (column) => column);

  GeneratedColumn<int> get priority =>
      $composableBuilder(column: $table.priority, builder: (column) => column);

  GeneratedColumn<DateTime> get lastOkAt =>
      $composableBuilder(column: $table.lastOkAt, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  Expression<T> sourceEntriesRefs<T extends Object>(
    Expression<T> Function($$SourceEntriesTableAnnotationComposer a) f,
  ) {
    final $$SourceEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourcesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SourcesTable,
          SourceRow,
          $$SourcesTableFilterComposer,
          $$SourcesTableOrderingComposer,
          $$SourcesTableAnnotationComposer,
          $$SourcesTableCreateCompanionBuilder,
          $$SourcesTableUpdateCompanionBuilder,
          (SourceRow, $$SourcesTableReferences),
          SourceRow,
          PrefetchHooks Function({bool sourceEntriesRefs})
        > {
  $$SourcesTableTableManager(_$AppDatabase db, $SourcesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> engine = const Value.absent(),
                Value<String?> baseUrl = const Value.absent(),
                Value<String?> overrides = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<bool> inCatalog = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<DateTime?> lastOkAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourcesCompanion(
                id: id,
                kind: kind,
                engine: engine,
                baseUrl: baseUrl,
                overrides: overrides,
                name: name,
                enabled: enabled,
                inCatalog: inCatalog,
                isPrimary: isPrimary,
                priority: priority,
                lastOkAt: lastOkAt,
                lastError: lastError,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String> kind = const Value.absent(),
                Value<String?> engine = const Value.absent(),
                Value<String?> baseUrl = const Value.absent(),
                Value<String?> overrides = const Value.absent(),
                required String name,
                Value<bool> enabled = const Value.absent(),
                Value<bool> inCatalog = const Value.absent(),
                Value<bool> isPrimary = const Value.absent(),
                Value<int> priority = const Value.absent(),
                Value<DateTime?> lastOkAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SourcesCompanion.insert(
                id: id,
                kind: kind,
                engine: engine,
                baseUrl: baseUrl,
                overrides: overrides,
                name: name,
                enabled: enabled,
                inCatalog: inCatalog,
                isPrimary: isPrimary,
                priority: priority,
                lastOkAt: lastOkAt,
                lastError: lastError,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourcesTable, SourceRow>(table),
                  $$SourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sourceEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sourceEntriesRefs) db.sourceEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sourceEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      SourceRow,
                      $SourcesTable,
                      SourceEntryRow,
                      $SourceEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$SourcesTableReferences
                          ._sourceEntriesRefsTable(db),
                      managerFromTypedResult: (p0) => $$SourcesTableReferences(
                        db,
                        table,
                        p0,
                      ).sourceEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'source_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SourcesTable,
      SourceRow,
      $$SourcesTableFilterComposer,
      $$SourcesTableOrderingComposer,
      $$SourcesTableAnnotationComposer,
      $$SourcesTableCreateCompanionBuilder,
      $$SourcesTableUpdateCompanionBuilder,
      (SourceRow, $$SourcesTableReferences),
      SourceRow,
      PrefetchHooks Function({bool sourceEntriesRefs})
    >;
typedef $$TitlesTableCreateCompanionBuilder = TitlesCompanion Function({
  Value<int> id,
  required String name,
  required String normalizedName,
  Value<String?> coverUrl,
  Value<String?> description,
  Value<String?> type,
  Value<String?> pubStatus,
  Value<DateTime> createdAt,
});
typedef $$TitlesTableUpdateCompanionBuilder = TitlesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> normalizedName,
  Value<String?> coverUrl,
  Value<String?> description,
  Value<String?> type,
  Value<String?> pubStatus,
  Value<DateTime> createdAt,
});

final class $$TitlesTableReferences
    extends BaseReferences<_$AppDatabase, $TitlesTable, TitleRow> {
  $$TitlesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TitleAliasesTable, List<TitleAliasRow>>
  _titleAliasesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.titleAliases,
    aliasName: 'titles__id__title_aliases__title_id',
  );

  $$TitleAliasesTableProcessedTableManager get titleAliasesRefs {
    final manager = $$TitleAliasesTableTableManager(
      $_db,
      $_db.titleAliases,
    ).filter((f) => f.titleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_titleAliasesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SourceEntriesTable, List<SourceEntryRow>>
  _sourceEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.sourceEntries,
    aliasName: 'titles__id__source_entries__title_id',
  );

  $$SourceEntriesTableProcessedTableManager get sourceEntriesRefs {
    final manager = $$SourceEntriesTableTableManager(
      $_db,
      $_db.sourceEntries,
    ).filter((f) => f.titleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sourceEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LibraryEntriesTable, List<LibraryEntryRow>>
  _libraryEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.libraryEntries,
    aliasName: 'titles__id__library_entries__title_id',
  );

  $$LibraryEntriesTableProcessedTableManager get libraryEntriesRefs {
    final manager = $$LibraryEntriesTableTableManager(
      $_db,
      $_db.libraryEntries,
    ).filter((f) => f.titleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_libraryEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProgressTable, List<ProgressRow>>
  _progressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.progress,
    aliasName: 'titles__id__progress__title_id',
  );

  $$ProgressTableProcessedTableManager get progressRefs {
    final manager = $$ProgressTableTableManager(
      $_db,
      $_db.progress,
    ).filter((f) => f.titleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_progressRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChapterReadsTable, List<ChapterReadRow>>
  _chapterReadsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chapterReads,
    aliasName: 'titles__id__chapter_reads__title_id',
  );

  $$ChapterReadsTableProcessedTableManager get chapterReadsRefs {
    final manager = $$ChapterReadsTableTableManager(
      $_db,
      $_db.chapterReads,
    ).filter((f) => f.titleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_chapterReadsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LinkRejectionsTable, List<LinkRejectionRow>>
  _linkRejectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.linkRejections,
    aliasName: 'titles__id__link_rejections__title_id',
  );

  $$LinkRejectionsTableProcessedTableManager get linkRejectionsRefs {
    final manager = $$LinkRejectionsTableTableManager(
      $_db,
      $_db.linkRejections,
    ).filter((f) => f.titleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_linkRejectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TitlesTableFilterComposer
    extends Composer<_$AppDatabase, $TitlesTable> {
  $$TitlesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pubStatus => $composableBuilder(
    column: $table.pubStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> titleAliasesRefs(
    Expression<bool> Function($$TitleAliasesTableFilterComposer f) f,
  ) {
    final $$TitleAliasesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.titleAliases,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitleAliasesTableFilterComposer(
            $db: $db,
            $table: $db.titleAliases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sourceEntriesRefs(
    Expression<bool> Function($$SourceEntriesTableFilterComposer f) f,
  ) {
    final $$SourceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableFilterComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> libraryEntriesRefs(
    Expression<bool> Function($$LibraryEntriesTableFilterComposer f) f,
  ) {
    final $$LibraryEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.libraryEntries,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEntriesTableFilterComposer(
            $db: $db,
            $table: $db.libraryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> progressRefs(
    Expression<bool> Function($$ProgressTableFilterComposer f) f,
  ) {
    final $$ProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.progress,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgressTableFilterComposer(
            $db: $db,
            $table: $db.progress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> chapterReadsRefs(
    Expression<bool> Function($$ChapterReadsTableFilterComposer f) f,
  ) {
    final $$ChapterReadsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapterReads,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChapterReadsTableFilterComposer(
            $db: $db,
            $table: $db.chapterReads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> linkRejectionsRefs(
    Expression<bool> Function($$LinkRejectionsTableFilterComposer f) f,
  ) {
    final $$LinkRejectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.linkRejections,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinkRejectionsTableFilterComposer(
            $db: $db,
            $table: $db.linkRejections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TitlesTableOrderingComposer
    extends Composer<_$AppDatabase, $TitlesTable> {
  $$TitlesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pubStatus => $composableBuilder(
    column: $table.pubStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TitlesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TitlesTable> {
  $$TitlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get pubStatus =>
      $composableBuilder(column: $table.pubStatus, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> titleAliasesRefs<T extends Object>(
    Expression<T> Function($$TitleAliasesTableAnnotationComposer a) f,
  ) {
    final $$TitleAliasesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.titleAliases,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitleAliasesTableAnnotationComposer(
            $db: $db,
            $table: $db.titleAliases,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sourceEntriesRefs<T extends Object>(
    Expression<T> Function($$SourceEntriesTableAnnotationComposer a) f,
  ) {
    final $$SourceEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> libraryEntriesRefs<T extends Object>(
    Expression<T> Function($$LibraryEntriesTableAnnotationComposer a) f,
  ) {
    final $$LibraryEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.libraryEntries,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> progressRefs<T extends Object>(
    Expression<T> Function($$ProgressTableAnnotationComposer a) f,
  ) {
    final $$ProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.progress,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.progress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> chapterReadsRefs<T extends Object>(
    Expression<T> Function($$ChapterReadsTableAnnotationComposer a) f,
  ) {
    final $$ChapterReadsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapterReads,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChapterReadsTableAnnotationComposer(
            $db: $db,
            $table: $db.chapterReads,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> linkRejectionsRefs<T extends Object>(
    Expression<T> Function($$LinkRejectionsTableAnnotationComposer a) f,
  ) {
    final $$LinkRejectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.linkRejections,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinkRejectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.linkRejections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TitlesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TitlesTable,
          TitleRow,
          $$TitlesTableFilterComposer,
          $$TitlesTableOrderingComposer,
          $$TitlesTableAnnotationComposer,
          $$TitlesTableCreateCompanionBuilder,
          $$TitlesTableUpdateCompanionBuilder,
          (TitleRow, $$TitlesTableReferences),
          TitleRow,
          PrefetchHooks Function({
            bool titleAliasesRefs,
            bool sourceEntriesRefs,
            bool libraryEntriesRefs,
            bool progressRefs,
            bool chapterReadsRefs,
            bool linkRejectionsRefs,
          })
        > {
  $$TitlesTableTableManager(_$AppDatabase db, $TitlesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TitlesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TitlesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TitlesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<String?> pubStatus = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TitlesCompanion(
                id: id,
                name: name,
                normalizedName: normalizedName,
                coverUrl: coverUrl,
                description: description,
                type: type,
                pubStatus: pubStatus,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String normalizedName,
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<String?> pubStatus = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => TitlesCompanion.insert(
                id: id,
                name: name,
                normalizedName: normalizedName,
                coverUrl: coverUrl,
                description: description,
                type: type,
                pubStatus: pubStatus,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TitlesTable, TitleRow>(table),
                  $$TitlesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                titleAliasesRefs = false,
                sourceEntriesRefs = false,
                libraryEntriesRefs = false,
                progressRefs = false,
                chapterReadsRefs = false,
                linkRejectionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (titleAliasesRefs) db.titleAliases,
                    if (sourceEntriesRefs) db.sourceEntries,
                    if (libraryEntriesRefs) db.libraryEntries,
                    if (progressRefs) db.progress,
                    if (chapterReadsRefs) db.chapterReads,
                    if (linkRejectionsRefs) db.linkRejections,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (titleAliasesRefs)
                        await $_getPrefetchedDataByColumns<
                          TitleRow,
                          $TitlesTable,
                          TitleAliasRow,
                          $TitleAliasesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TitlesTableReferences
                              ._titleAliasesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TitlesTableReferences(
                                db,
                                table,
                                p0,
                              ).titleAliasesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'title_id',
                          typedResults: items,
                        ),
                      if (sourceEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          TitleRow,
                          $TitlesTable,
                          SourceEntryRow,
                          $SourceEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TitlesTableReferences
                              ._sourceEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TitlesTableReferences(
                                db,
                                table,
                                p0,
                              ).sourceEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'title_id',
                          typedResults: items,
                        ),
                      if (libraryEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          TitleRow,
                          $TitlesTable,
                          LibraryEntryRow,
                          $LibraryEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TitlesTableReferences
                              ._libraryEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TitlesTableReferences(
                                db,
                                table,
                                p0,
                              ).libraryEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'title_id',
                          typedResults: items,
                        ),
                      if (progressRefs)
                        await $_getPrefetchedDataByColumns<
                          TitleRow,
                          $TitlesTable,
                          ProgressRow,
                          $ProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$TitlesTableReferences
                              ._progressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TitlesTableReferences(
                                db,
                                table,
                                p0,
                              ).progressRefs,
                          currentColumn: 'id',
                          referencedColumn: 'title_id',
                          typedResults: items,
                        ),
                      if (chapterReadsRefs)
                        await $_getPrefetchedDataByColumns<
                          TitleRow,
                          $TitlesTable,
                          ChapterReadRow,
                          $ChapterReadsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TitlesTableReferences
                              ._chapterReadsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TitlesTableReferences(
                                db,
                                table,
                                p0,
                              ).chapterReadsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'title_id',
                          typedResults: items,
                        ),
                      if (linkRejectionsRefs)
                        await $_getPrefetchedDataByColumns<
                          TitleRow,
                          $TitlesTable,
                          LinkRejectionRow,
                          $LinkRejectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TitlesTableReferences
                              ._linkRejectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TitlesTableReferences(
                                db,
                                table,
                                p0,
                              ).linkRejectionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'title_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$TitlesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TitlesTable,
      TitleRow,
      $$TitlesTableFilterComposer,
      $$TitlesTableOrderingComposer,
      $$TitlesTableAnnotationComposer,
      $$TitlesTableCreateCompanionBuilder,
      $$TitlesTableUpdateCompanionBuilder,
      (TitleRow, $$TitlesTableReferences),
      TitleRow,
      PrefetchHooks Function({
        bool titleAliasesRefs,
        bool sourceEntriesRefs,
        bool libraryEntriesRefs,
        bool progressRefs,
        bool chapterReadsRefs,
        bool linkRejectionsRefs,
      })
    >;
typedef $$TitleAliasesTableCreateCompanionBuilder =
    TitleAliasesCompanion Function({
      Value<int> id,
      required int titleId,
      required String alias,
      required String normalizedAlias,
    });
typedef $$TitleAliasesTableUpdateCompanionBuilder =
    TitleAliasesCompanion Function({
      Value<int> id,
      Value<int> titleId,
      Value<String> alias,
      Value<String> normalizedAlias,
    });

final class $$TitleAliasesTableReferences
    extends BaseReferences<_$AppDatabase, $TitleAliasesTable, TitleAliasRow> {
  $$TitleAliasesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TitlesTable _titleIdTable(_$AppDatabase db) =>
      db.titles.createAlias('title_aliases__title_id__titles__id');

  $$TitlesTableProcessedTableManager get titleId {
    final $_column = $_itemColumn<int>('title_id')!;

    final manager = $$TitlesTableTableManager(
      $_db,
      $_db.titles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_titleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TitleAliasesTableFilterComposer
    extends Composer<_$AppDatabase, $TitleAliasesTable> {
  $$TitleAliasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedAlias => $composableBuilder(
    column: $table.normalizedAlias,
    builder: (column) => ColumnFilters(column),
  );

  $$TitlesTableFilterComposer get titleId {
    final $$TitlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableFilterComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TitleAliasesTableOrderingComposer
    extends Composer<_$AppDatabase, $TitleAliasesTable> {
  $$TitleAliasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alias => $composableBuilder(
    column: $table.alias,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedAlias => $composableBuilder(
    column: $table.normalizedAlias,
    builder: (column) => ColumnOrderings(column),
  );

  $$TitlesTableOrderingComposer get titleId {
    final $$TitlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableOrderingComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TitleAliasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TitleAliasesTable> {
  $$TitleAliasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  GeneratedColumn<String> get normalizedAlias => $composableBuilder(
    column: $table.normalizedAlias,
    builder: (column) => column,
  );

  $$TitlesTableAnnotationComposer get titleId {
    final $$TitlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableAnnotationComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TitleAliasesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TitleAliasesTable,
          TitleAliasRow,
          $$TitleAliasesTableFilterComposer,
          $$TitleAliasesTableOrderingComposer,
          $$TitleAliasesTableAnnotationComposer,
          $$TitleAliasesTableCreateCompanionBuilder,
          $$TitleAliasesTableUpdateCompanionBuilder,
          (TitleAliasRow, $$TitleAliasesTableReferences),
          TitleAliasRow,
          PrefetchHooks Function({bool titleId})
        > {
  $$TitleAliasesTableTableManager(_$AppDatabase db, $TitleAliasesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TitleAliasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TitleAliasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TitleAliasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> titleId = const Value.absent(),
                Value<String> alias = const Value.absent(),
                Value<String> normalizedAlias = const Value.absent(),
              }) => TitleAliasesCompanion(
                id: id,
                titleId: titleId,
                alias: alias,
                normalizedAlias: normalizedAlias,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int titleId,
                required String alias,
                required String normalizedAlias,
              }) => TitleAliasesCompanion.insert(
                id: id,
                titleId: titleId,
                alias: alias,
                normalizedAlias: normalizedAlias,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TitleAliasesTable, TitleAliasRow>(table),
                  $$TitleAliasesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({titleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (titleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.titleId,
                        referencedTable: $$TitleAliasesTableReferences
                            ._titleIdTable(db),
                        referencedColumn: $$TitleAliasesTableReferences
                            ._titleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$TitleAliasesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TitleAliasesTable,
      TitleAliasRow,
      $$TitleAliasesTableFilterComposer,
      $$TitleAliasesTableOrderingComposer,
      $$TitleAliasesTableAnnotationComposer,
      $$TitleAliasesTableCreateCompanionBuilder,
      $$TitleAliasesTableUpdateCompanionBuilder,
      (TitleAliasRow, $$TitleAliasesTableReferences),
      TitleAliasRow,
      PrefetchHooks Function({bool titleId})
    >;
typedef $$SourceEntriesTableCreateCompanionBuilder =
    SourceEntriesCompanion Function({
      Value<int> id,
      required int titleId,
      required String sourceId,
      required String sourceKey,
      required String url,
      required String name,
      Value<String?> coverUrl,
      Value<String?> author,
      Value<String?> artist,
      Value<String?> type,
      Value<double?> latestChapterNumber,
      Value<DateTime?> latestChapterAt,
      Value<String> linkOrigin,
      Value<DateTime?> detailsFetchedAt,
      Value<DateTime?> chaptersFetchedAt,
    });
typedef $$SourceEntriesTableUpdateCompanionBuilder =
    SourceEntriesCompanion Function({
      Value<int> id,
      Value<int> titleId,
      Value<String> sourceId,
      Value<String> sourceKey,
      Value<String> url,
      Value<String> name,
      Value<String?> coverUrl,
      Value<String?> author,
      Value<String?> artist,
      Value<String?> type,
      Value<double?> latestChapterNumber,
      Value<DateTime?> latestChapterAt,
      Value<String> linkOrigin,
      Value<DateTime?> detailsFetchedAt,
      Value<DateTime?> chaptersFetchedAt,
    });

final class $$SourceEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $SourceEntriesTable, SourceEntryRow> {
  $$SourceEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TitlesTable _titleIdTable(_$AppDatabase db) =>
      db.titles.createAlias('source_entries__title_id__titles__id');

  $$TitlesTableProcessedTableManager get titleId {
    final $_column = $_itemColumn<int>('title_id')!;

    final manager = $$TitlesTableTableManager(
      $_db,
      $_db.titles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_titleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourcesTable _sourceIdTable(_$AppDatabase db) =>
      db.sources.createAlias('source_entries__source_id__sources__id');

  $$SourcesTableProcessedTableManager get sourceId {
    final $_column = $_itemColumn<String>('source_id')!;

    final manager = $$SourcesTableTableManager(
      $_db,
      $_db.sources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ChaptersTable, List<ChapterRow>>
  _chaptersRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.chapters,
    aliasName: 'source_entries__id__chapters__source_entry_id',
  );

  $$ChaptersTableProcessedTableManager get chaptersRefs {
    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.sourceEntryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_chaptersRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LibraryEntriesTable, List<LibraryEntryRow>>
  _libraryEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.libraryEntries,
    aliasName: 'source_entries__id__library_entries__preferred_source_entry_id',
  );

  $$LibraryEntriesTableProcessedTableManager get libraryEntriesRefs {
    final manager = $$LibraryEntriesTableTableManager($_db, $_db.libraryEntries)
        .filter(
          (f) =>
              f.preferredSourceEntryId.id.sqlEquals($_itemColumn<int>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_libraryEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ProgressTable, List<ProgressRow>>
  _progressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.progress,
    aliasName: 'source_entries__id__progress__source_entry_id',
  );

  $$ProgressTableProcessedTableManager get progressRefs {
    final manager = $$ProgressTableTableManager(
      $_db,
      $_db.progress,
    ).filter((f) => f.sourceEntryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_progressRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LinkRejectionsTable, List<LinkRejectionRow>>
  _linkRejectionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.linkRejections,
    aliasName: 'source_entries__id__link_rejections__source_entry_id',
  );

  $$LinkRejectionsTableProcessedTableManager get linkRejectionsRefs {
    final manager = $$LinkRejectionsTableTableManager(
      $_db,
      $_db.linkRejections,
    ).filter((f) => f.sourceEntryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_linkRejectionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SourceEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SourceEntriesTable> {
  $$SourceEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latestChapterNumber => $composableBuilder(
    column: $table.latestChapterNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get latestChapterAt => $composableBuilder(
    column: $table.latestChapterAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get linkOrigin => $composableBuilder(
    column: $table.linkOrigin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get detailsFetchedAt => $composableBuilder(
    column: $table.detailsFetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get chaptersFetchedAt => $composableBuilder(
    column: $table.chaptersFetchedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TitlesTableFilterComposer get titleId {
    final $$TitlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableFilterComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableFilterComposer get sourceId {
    final $$SourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableFilterComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> chaptersRefs(
    Expression<bool> Function($$ChaptersTableFilterComposer f) f,
  ) {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.sourceEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> libraryEntriesRefs(
    Expression<bool> Function($$LibraryEntriesTableFilterComposer f) f,
  ) {
    final $$LibraryEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.libraryEntries,
      getReferencedColumn: (t) => t.preferredSourceEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEntriesTableFilterComposer(
            $db: $db,
            $table: $db.libraryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> progressRefs(
    Expression<bool> Function($$ProgressTableFilterComposer f) f,
  ) {
    final $$ProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.progress,
      getReferencedColumn: (t) => t.sourceEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgressTableFilterComposer(
            $db: $db,
            $table: $db.progress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> linkRejectionsRefs(
    Expression<bool> Function($$LinkRejectionsTableFilterComposer f) f,
  ) {
    final $$LinkRejectionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.linkRejections,
      getReferencedColumn: (t) => t.sourceEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinkRejectionsTableFilterComposer(
            $db: $db,
            $table: $db.linkRejections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourceEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SourceEntriesTable> {
  $$SourceEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get url => $composableBuilder(
    column: $table.url,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coverUrl => $composableBuilder(
    column: $table.coverUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get author => $composableBuilder(
    column: $table.author,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get artist => $composableBuilder(
    column: $table.artist,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latestChapterNumber => $composableBuilder(
    column: $table.latestChapterNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get latestChapterAt => $composableBuilder(
    column: $table.latestChapterAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get linkOrigin => $composableBuilder(
    column: $table.linkOrigin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get detailsFetchedAt => $composableBuilder(
    column: $table.detailsFetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get chaptersFetchedAt => $composableBuilder(
    column: $table.chaptersFetchedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TitlesTableOrderingComposer get titleId {
    final $$TitlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableOrderingComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableOrderingComposer get sourceId {
    final $$SourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableOrderingComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SourceEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SourceEntriesTable> {
  $$SourceEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceKey =>
      $composableBuilder(column: $table.sourceKey, builder: (column) => column);

  GeneratedColumn<String> get url =>
      $composableBuilder(column: $table.url, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get coverUrl =>
      $composableBuilder(column: $table.coverUrl, builder: (column) => column);

  GeneratedColumn<String> get author =>
      $composableBuilder(column: $table.author, builder: (column) => column);

  GeneratedColumn<String> get artist =>
      $composableBuilder(column: $table.artist, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get latestChapterNumber => $composableBuilder(
    column: $table.latestChapterNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get latestChapterAt => $composableBuilder(
    column: $table.latestChapterAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get linkOrigin => $composableBuilder(
    column: $table.linkOrigin,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get detailsFetchedAt => $composableBuilder(
    column: $table.detailsFetchedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get chaptersFetchedAt => $composableBuilder(
    column: $table.chaptersFetchedAt,
    builder: (column) => column,
  );

  $$TitlesTableAnnotationComposer get titleId {
    final $$TitlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableAnnotationComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourcesTableAnnotationComposer get sourceId {
    final $$SourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.sources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.sources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> chaptersRefs<T extends Object>(
    Expression<T> Function($$ChaptersTableAnnotationComposer a) f,
  ) {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.sourceEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> libraryEntriesRefs<T extends Object>(
    Expression<T> Function($$LibraryEntriesTableAnnotationComposer a) f,
  ) {
    final $$LibraryEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.libraryEntries,
      getReferencedColumn: (t) => t.preferredSourceEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LibraryEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.libraryEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> progressRefs<T extends Object>(
    Expression<T> Function($$ProgressTableAnnotationComposer a) f,
  ) {
    final $$ProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.progress,
      getReferencedColumn: (t) => t.sourceEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.progress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> linkRejectionsRefs<T extends Object>(
    Expression<T> Function($$LinkRejectionsTableAnnotationComposer a) f,
  ) {
    final $$LinkRejectionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.linkRejections,
      getReferencedColumn: (t) => t.sourceEntryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LinkRejectionsTableAnnotationComposer(
            $db: $db,
            $table: $db.linkRejections,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SourceEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SourceEntriesTable,
          SourceEntryRow,
          $$SourceEntriesTableFilterComposer,
          $$SourceEntriesTableOrderingComposer,
          $$SourceEntriesTableAnnotationComposer,
          $$SourceEntriesTableCreateCompanionBuilder,
          $$SourceEntriesTableUpdateCompanionBuilder,
          (SourceEntryRow, $$SourceEntriesTableReferences),
          SourceEntryRow,
          PrefetchHooks Function({
            bool titleId,
            bool sourceId,
            bool chaptersRefs,
            bool libraryEntriesRefs,
            bool progressRefs,
            bool linkRejectionsRefs,
          })
        > {
  $$SourceEntriesTableTableManager(_$AppDatabase db, $SourceEntriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SourceEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SourceEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SourceEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> titleId = const Value.absent(),
                Value<String> sourceId = const Value.absent(),
                Value<String> sourceKey = const Value.absent(),
                Value<String> url = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<double?> latestChapterNumber = const Value.absent(),
                Value<DateTime?> latestChapterAt = const Value.absent(),
                Value<String> linkOrigin = const Value.absent(),
                Value<DateTime?> detailsFetchedAt = const Value.absent(),
                Value<DateTime?> chaptersFetchedAt = const Value.absent(),
              }) => SourceEntriesCompanion(
                id: id,
                titleId: titleId,
                sourceId: sourceId,
                sourceKey: sourceKey,
                url: url,
                name: name,
                coverUrl: coverUrl,
                author: author,
                artist: artist,
                type: type,
                latestChapterNumber: latestChapterNumber,
                latestChapterAt: latestChapterAt,
                linkOrigin: linkOrigin,
                detailsFetchedAt: detailsFetchedAt,
                chaptersFetchedAt: chaptersFetchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int titleId,
                required String sourceId,
                required String sourceKey,
                required String url,
                required String name,
                Value<String?> coverUrl = const Value.absent(),
                Value<String?> author = const Value.absent(),
                Value<String?> artist = const Value.absent(),
                Value<String?> type = const Value.absent(),
                Value<double?> latestChapterNumber = const Value.absent(),
                Value<DateTime?> latestChapterAt = const Value.absent(),
                Value<String> linkOrigin = const Value.absent(),
                Value<DateTime?> detailsFetchedAt = const Value.absent(),
                Value<DateTime?> chaptersFetchedAt = const Value.absent(),
              }) => SourceEntriesCompanion.insert(
                id: id,
                titleId: titleId,
                sourceId: sourceId,
                sourceKey: sourceKey,
                url: url,
                name: name,
                coverUrl: coverUrl,
                author: author,
                artist: artist,
                type: type,
                latestChapterNumber: latestChapterNumber,
                latestChapterAt: latestChapterAt,
                linkOrigin: linkOrigin,
                detailsFetchedAt: detailsFetchedAt,
                chaptersFetchedAt: chaptersFetchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SourceEntriesTable, SourceEntryRow>(table),
                  $$SourceEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                titleId = false,
                sourceId = false,
                chaptersRefs = false,
                libraryEntriesRefs = false,
                progressRefs = false,
                linkRejectionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (chaptersRefs) db.chapters,
                    if (libraryEntriesRefs) db.libraryEntries,
                    if (progressRefs) db.progress,
                    if (linkRejectionsRefs) db.linkRejections,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (titleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.titleId,
                            referencedTable: $$SourceEntriesTableReferences
                                ._titleIdTable(db),
                            referencedColumn: $$SourceEntriesTableReferences
                                ._titleIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sourceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceId,
                            referencedTable: $$SourceEntriesTableReferences
                                ._sourceIdTable(db),
                            referencedColumn: $$SourceEntriesTableReferences
                                ._sourceIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (chaptersRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceEntryRow,
                          $SourceEntriesTable,
                          ChapterRow,
                          $ChaptersTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourceEntriesTableReferences
                              ._chaptersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourceEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).chaptersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_entry_id',
                          typedResults: items,
                        ),
                      if (libraryEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceEntryRow,
                          $SourceEntriesTable,
                          LibraryEntryRow,
                          $LibraryEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourceEntriesTableReferences
                              ._libraryEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourceEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).libraryEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'preferred_source_entry_id',
                          typedResults: items,
                        ),
                      if (progressRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceEntryRow,
                          $SourceEntriesTable,
                          ProgressRow,
                          $ProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourceEntriesTableReferences
                              ._progressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourceEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).progressRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_entry_id',
                          typedResults: items,
                        ),
                      if (linkRejectionsRefs)
                        await $_getPrefetchedDataByColumns<
                          SourceEntryRow,
                          $SourceEntriesTable,
                          LinkRejectionRow,
                          $LinkRejectionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SourceEntriesTableReferences
                              ._linkRejectionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SourceEntriesTableReferences(
                                db,
                                table,
                                p0,
                              ).linkRejectionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_entry_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SourceEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SourceEntriesTable,
      SourceEntryRow,
      $$SourceEntriesTableFilterComposer,
      $$SourceEntriesTableOrderingComposer,
      $$SourceEntriesTableAnnotationComposer,
      $$SourceEntriesTableCreateCompanionBuilder,
      $$SourceEntriesTableUpdateCompanionBuilder,
      (SourceEntryRow, $$SourceEntriesTableReferences),
      SourceEntryRow,
      PrefetchHooks Function({
        bool titleId,
        bool sourceId,
        bool chaptersRefs,
        bool libraryEntriesRefs,
        bool progressRefs,
        bool linkRejectionsRefs,
      })
    >;
typedef $$ChaptersTableCreateCompanionBuilder = ChaptersCompanion Function({
  Value<int> id,
  required int sourceEntryId,
  required String sourceKey,
  Value<double?> number,
  required String numberText,
  Value<String?> name,
  Value<String?> volume,
  Value<String?> groupName,
  Value<DateTime?> uploadedAt,
  Value<bool> locked,
  Value<int?> pageCount,
});
typedef $$ChaptersTableUpdateCompanionBuilder = ChaptersCompanion Function({
  Value<int> id,
  Value<int> sourceEntryId,
  Value<String> sourceKey,
  Value<double?> number,
  Value<String> numberText,
  Value<String?> name,
  Value<String?> volume,
  Value<String?> groupName,
  Value<DateTime?> uploadedAt,
  Value<bool> locked,
  Value<int?> pageCount,
});

final class $$ChaptersTableReferences
    extends BaseReferences<_$AppDatabase, $ChaptersTable, ChapterRow> {
  $$ChaptersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SourceEntriesTable _sourceEntryIdTable(_$AppDatabase db) => db
      .sourceEntries
      .createAlias('chapters__source_entry_id__source_entries__id');

  $$SourceEntriesTableProcessedTableManager get sourceEntryId {
    final $_column = $_itemColumn<int>('source_entry_id')!;

    final manager = $$SourceEntriesTableTableManager(
      $_db,
      $_db.sourceEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ProgressTable, List<ProgressRow>>
  _progressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.progress,
    aliasName: 'chapters__id__progress__chapter_id',
  );

  $$ProgressTableProcessedTableManager get progressRefs {
    final manager = $$ProgressTableTableManager(
      $_db,
      $_db.progress,
    ).filter((f) => f.chapterId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_progressRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChaptersTableFilterComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numberText => $composableBuilder(
    column: $table.numberText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  $$SourceEntriesTableFilterComposer get sourceEntryId {
    final $$SourceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableFilterComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> progressRefs(
    Expression<bool> Function($$ProgressTableFilterComposer f) f,
  ) {
    final $$ProgressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.progress,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgressTableFilterComposer(
            $db: $db,
            $table: $db.progress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChaptersTableOrderingComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceKey => $composableBuilder(
    column: $table.sourceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numberText => $composableBuilder(
    column: $table.numberText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupName => $composableBuilder(
    column: $table.groupName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get locked => $composableBuilder(
    column: $table.locked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  $$SourceEntriesTableOrderingComposer get sourceEntryId {
    final $$SourceEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChaptersTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChaptersTable> {
  $$ChaptersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sourceKey =>
      $composableBuilder(column: $table.sourceKey, builder: (column) => column);

  GeneratedColumn<double> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get numberText => $composableBuilder(
    column: $table.numberText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<String> get groupName =>
      $composableBuilder(column: $table.groupName, builder: (column) => column);

  GeneratedColumn<DateTime> get uploadedAt => $composableBuilder(
    column: $table.uploadedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get locked =>
      $composableBuilder(column: $table.locked, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  $$SourceEntriesTableAnnotationComposer get sourceEntryId {
    final $$SourceEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> progressRefs<T extends Object>(
    Expression<T> Function($$ProgressTableAnnotationComposer a) f,
  ) {
    final $$ProgressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.progress,
      getReferencedColumn: (t) => t.chapterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProgressTableAnnotationComposer(
            $db: $db,
            $table: $db.progress,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChaptersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChaptersTable,
          ChapterRow,
          $$ChaptersTableFilterComposer,
          $$ChaptersTableOrderingComposer,
          $$ChaptersTableAnnotationComposer,
          $$ChaptersTableCreateCompanionBuilder,
          $$ChaptersTableUpdateCompanionBuilder,
          (ChapterRow, $$ChaptersTableReferences),
          ChapterRow,
          PrefetchHooks Function({bool sourceEntryId, bool progressRefs})
        > {
  $$ChaptersTableTableManager(_$AppDatabase db, $ChaptersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChaptersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChaptersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChaptersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sourceEntryId = const Value.absent(),
                Value<String> sourceKey = const Value.absent(),
                Value<double?> number = const Value.absent(),
                Value<String> numberText = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> volume = const Value.absent(),
                Value<String?> groupName = const Value.absent(),
                Value<DateTime?> uploadedAt = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
              }) => ChaptersCompanion(
                id: id,
                sourceEntryId: sourceEntryId,
                sourceKey: sourceKey,
                number: number,
                numberText: numberText,
                name: name,
                volume: volume,
                groupName: groupName,
                uploadedAt: uploadedAt,
                locked: locked,
                pageCount: pageCount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sourceEntryId,
                required String sourceKey,
                Value<double?> number = const Value.absent(),
                required String numberText,
                Value<String?> name = const Value.absent(),
                Value<String?> volume = const Value.absent(),
                Value<String?> groupName = const Value.absent(),
                Value<DateTime?> uploadedAt = const Value.absent(),
                Value<bool> locked = const Value.absent(),
                Value<int?> pageCount = const Value.absent(),
              }) => ChaptersCompanion.insert(
                id: id,
                sourceEntryId: sourceEntryId,
                sourceKey: sourceKey,
                number: number,
                numberText: numberText,
                name: name,
                volume: volume,
                groupName: groupName,
                uploadedAt: uploadedAt,
                locked: locked,
                pageCount: pageCount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChaptersTable, ChapterRow>(table),
                  $$ChaptersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({sourceEntryId = false, progressRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [if (progressRefs) db.progress],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (sourceEntryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceEntryId,
                            referencedTable: $$ChaptersTableReferences
                                ._sourceEntryIdTable(db),
                            referencedColumn: $$ChaptersTableReferences
                                ._sourceEntryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (progressRefs)
                        await $_getPrefetchedDataByColumns<
                          ChapterRow,
                          $ChaptersTable,
                          ProgressRow,
                          $ProgressTable
                        >(
                          currentTable: table,
                          referencedTable: $$ChaptersTableReferences
                              ._progressRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChaptersTableReferences(
                                db,
                                table,
                                p0,
                              ).progressRefs,
                          currentColumn: 'id',
                          referencedColumn: 'chapter_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ChaptersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChaptersTable,
      ChapterRow,
      $$ChaptersTableFilterComposer,
      $$ChaptersTableOrderingComposer,
      $$ChaptersTableAnnotationComposer,
      $$ChaptersTableCreateCompanionBuilder,
      $$ChaptersTableUpdateCompanionBuilder,
      (ChapterRow, $$ChaptersTableReferences),
      ChapterRow,
      PrefetchHooks Function({bool sourceEntryId, bool progressRefs})
    >;
typedef $$LibraryEntriesTableCreateCompanionBuilder =
    LibraryEntriesCompanion Function({
      Value<int> titleId,
      Value<ReadingStatus?> status,
      Value<bool> bookmarked,
      Value<int?> preferredSourceEntryId,
      Value<bool> lockSource,
      Value<DateTime> addedAt,
      Value<DateTime?> statusChangedAt,
      Value<DateTime?> completedAt,
      Value<DateTime?> newChapterAt,
      Value<bool?> waitsForChapter,
    });
typedef $$LibraryEntriesTableUpdateCompanionBuilder =
    LibraryEntriesCompanion Function({
      Value<int> titleId,
      Value<ReadingStatus?> status,
      Value<bool> bookmarked,
      Value<int?> preferredSourceEntryId,
      Value<bool> lockSource,
      Value<DateTime> addedAt,
      Value<DateTime?> statusChangedAt,
      Value<DateTime?> completedAt,
      Value<DateTime?> newChapterAt,
      Value<bool?> waitsForChapter,
    });

final class $$LibraryEntriesTableReferences
    extends
        BaseReferences<_$AppDatabase, $LibraryEntriesTable, LibraryEntryRow> {
  $$LibraryEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TitlesTable _titleIdTable(_$AppDatabase db) =>
      db.titles.createAlias('library_entries__title_id__titles__id');

  $$TitlesTableProcessedTableManager get titleId {
    final $_column = $_itemColumn<int>('title_id')!;

    final manager = $$TitlesTableTableManager(
      $_db,
      $_db.titles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_titleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourceEntriesTable _preferredSourceEntryIdTable(_$AppDatabase db) =>
      db.sourceEntries.createAlias(
        'library_entries__preferred_source_entry_id__source_entries__id',
      );

  $$SourceEntriesTableProcessedTableManager? get preferredSourceEntryId {
    final $_column = $_itemColumn<int>('preferred_source_entry_id');
    if ($_column == null) return null;
    final manager = $$SourceEntriesTableTableManager(
      $_db,
      $_db.sourceEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _preferredSourceEntryIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LibraryEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<ReadingStatus?, ReadingStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get bookmarked => $composableBuilder(
    column: $table.bookmarked,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get lockSource => $composableBuilder(
    column: $table.lockSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get newChapterAt => $composableBuilder(
    column: $table.newChapterAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get waitsForChapter => $composableBuilder(
    column: $table.waitsForChapter,
    builder: (column) => ColumnFilters(column),
  );

  $$TitlesTableFilterComposer get titleId {
    final $$TitlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableFilterComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceEntriesTableFilterComposer get preferredSourceEntryId {
    final $$SourceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.preferredSourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableFilterComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibraryEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get bookmarked => $composableBuilder(
    column: $table.bookmarked,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get lockSource => $composableBuilder(
    column: $table.lockSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get newChapterAt => $composableBuilder(
    column: $table.newChapterAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get waitsForChapter => $composableBuilder(
    column: $table.waitsForChapter,
    builder: (column) => ColumnOrderings(column),
  );

  $$TitlesTableOrderingComposer get titleId {
    final $$TitlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableOrderingComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceEntriesTableOrderingComposer get preferredSourceEntryId {
    final $$SourceEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.preferredSourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibraryEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LibraryEntriesTable> {
  $$LibraryEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<ReadingStatus?, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get bookmarked => $composableBuilder(
    column: $table.bookmarked,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get lockSource => $composableBuilder(
    column: $table.lockSource,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get statusChangedAt => $composableBuilder(
    column: $table.statusChangedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get newChapterAt => $composableBuilder(
    column: $table.newChapterAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get waitsForChapter => $composableBuilder(
    column: $table.waitsForChapter,
    builder: (column) => column,
  );

  $$TitlesTableAnnotationComposer get titleId {
    final $$TitlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableAnnotationComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceEntriesTableAnnotationComposer get preferredSourceEntryId {
    final $$SourceEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.preferredSourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LibraryEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LibraryEntriesTable,
          LibraryEntryRow,
          $$LibraryEntriesTableFilterComposer,
          $$LibraryEntriesTableOrderingComposer,
          $$LibraryEntriesTableAnnotationComposer,
          $$LibraryEntriesTableCreateCompanionBuilder,
          $$LibraryEntriesTableUpdateCompanionBuilder,
          (LibraryEntryRow, $$LibraryEntriesTableReferences),
          LibraryEntryRow,
          PrefetchHooks Function({bool titleId, bool preferredSourceEntryId})
        > {
  $$LibraryEntriesTableTableManager(
    _$AppDatabase db,
    $LibraryEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> titleId = const Value.absent(),
                Value<ReadingStatus?> status = const Value.absent(),
                Value<bool> bookmarked = const Value.absent(),
                Value<int?> preferredSourceEntryId = const Value.absent(),
                Value<bool> lockSource = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> newChapterAt = const Value.absent(),
                Value<bool?> waitsForChapter = const Value.absent(),
              }) => LibraryEntriesCompanion(
                titleId: titleId,
                status: status,
                bookmarked: bookmarked,
                preferredSourceEntryId: preferredSourceEntryId,
                lockSource: lockSource,
                addedAt: addedAt,
                statusChangedAt: statusChangedAt,
                completedAt: completedAt,
                newChapterAt: newChapterAt,
                waitsForChapter: waitsForChapter,
              ),
          createCompanionCallback:
              ({
                Value<int> titleId = const Value.absent(),
                Value<ReadingStatus?> status = const Value.absent(),
                Value<bool> bookmarked = const Value.absent(),
                Value<int?> preferredSourceEntryId = const Value.absent(),
                Value<bool> lockSource = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<DateTime?> statusChangedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<DateTime?> newChapterAt = const Value.absent(),
                Value<bool?> waitsForChapter = const Value.absent(),
              }) => LibraryEntriesCompanion.insert(
                titleId: titleId,
                status: status,
                bookmarked: bookmarked,
                preferredSourceEntryId: preferredSourceEntryId,
                lockSource: lockSource,
                addedAt: addedAt,
                statusChangedAt: statusChangedAt,
                completedAt: completedAt,
                newChapterAt: newChapterAt,
                waitsForChapter: waitsForChapter,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibraryEntriesTable, LibraryEntryRow>(table),
                  $$LibraryEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({titleId = false, preferredSourceEntryId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (titleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.titleId,
                            referencedTable: $$LibraryEntriesTableReferences
                                ._titleIdTable(db),
                            referencedColumn: $$LibraryEntriesTableReferences
                                ._titleIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (preferredSourceEntryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.preferredSourceEntryId,
                            referencedTable: $$LibraryEntriesTableReferences
                                ._preferredSourceEntryIdTable(db),
                            referencedColumn: $$LibraryEntriesTableReferences
                                ._preferredSourceEntryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$LibraryEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LibraryEntriesTable,
      LibraryEntryRow,
      $$LibraryEntriesTableFilterComposer,
      $$LibraryEntriesTableOrderingComposer,
      $$LibraryEntriesTableAnnotationComposer,
      $$LibraryEntriesTableCreateCompanionBuilder,
      $$LibraryEntriesTableUpdateCompanionBuilder,
      (LibraryEntryRow, $$LibraryEntriesTableReferences),
      LibraryEntryRow,
      PrefetchHooks Function({bool titleId, bool preferredSourceEntryId})
    >;
typedef $$ProgressTableCreateCompanionBuilder = ProgressCompanion Function({
  Value<int> titleId,
  required int sourceEntryId,
  required int chapterId,
  Value<double?> chapterNumber,
  Value<int> pageIndex,
  Value<double> pageOffset,
  Value<double> chapterFraction,
  Value<DateTime> updatedAt,
});
typedef $$ProgressTableUpdateCompanionBuilder = ProgressCompanion Function({
  Value<int> titleId,
  Value<int> sourceEntryId,
  Value<int> chapterId,
  Value<double?> chapterNumber,
  Value<int> pageIndex,
  Value<double> pageOffset,
  Value<double> chapterFraction,
  Value<DateTime> updatedAt,
});

final class $$ProgressTableReferences
    extends BaseReferences<_$AppDatabase, $ProgressTable, ProgressRow> {
  $$ProgressTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TitlesTable _titleIdTable(_$AppDatabase db) =>
      db.titles.createAlias('progress__title_id__titles__id');

  $$TitlesTableProcessedTableManager get titleId {
    final $_column = $_itemColumn<int>('title_id')!;

    final manager = $$TitlesTableTableManager(
      $_db,
      $_db.titles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_titleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourceEntriesTable _sourceEntryIdTable(_$AppDatabase db) => db
      .sourceEntries
      .createAlias('progress__source_entry_id__source_entries__id');

  $$SourceEntriesTableProcessedTableManager get sourceEntryId {
    final $_column = $_itemColumn<int>('source_entry_id')!;

    final manager = $$SourceEntriesTableTableManager(
      $_db,
      $_db.sourceEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ChaptersTable _chapterIdTable(_$AppDatabase db) =>
      db.chapters.createAlias('progress__chapter_id__chapters__id');

  $$ChaptersTableProcessedTableManager get chapterId {
    final $_column = $_itemColumn<int>('chapter_id')!;

    final manager = $$ChaptersTableTableManager(
      $_db,
      $_db.chapters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_chapterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ProgressTableFilterComposer
    extends Composer<_$AppDatabase, $ProgressTable> {
  $$ProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<double> get chapterNumber => $composableBuilder(
    column: $table.chapterNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pageOffset => $composableBuilder(
    column: $table.pageOffset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get chapterFraction => $composableBuilder(
    column: $table.chapterFraction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TitlesTableFilterComposer get titleId {
    final $$TitlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableFilterComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceEntriesTableFilterComposer get sourceEntryId {
    final $$SourceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableFilterComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChaptersTableFilterComposer get chapterId {
    final $$ChaptersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableFilterComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgressTable> {
  $$ProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<double> get chapterNumber => $composableBuilder(
    column: $table.chapterNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pageOffset => $composableBuilder(
    column: $table.pageOffset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get chapterFraction => $composableBuilder(
    column: $table.chapterFraction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TitlesTableOrderingComposer get titleId {
    final $$TitlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableOrderingComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceEntriesTableOrderingComposer get sourceEntryId {
    final $$SourceEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChaptersTableOrderingComposer get chapterId {
    final $$ChaptersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableOrderingComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgressTable> {
  $$ProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<double> get chapterNumber => $composableBuilder(
    column: $table.chapterNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pageIndex =>
      $composableBuilder(column: $table.pageIndex, builder: (column) => column);

  GeneratedColumn<double> get pageOffset => $composableBuilder(
    column: $table.pageOffset,
    builder: (column) => column,
  );

  GeneratedColumn<double> get chapterFraction => $composableBuilder(
    column: $table.chapterFraction,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$TitlesTableAnnotationComposer get titleId {
    final $$TitlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableAnnotationComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceEntriesTableAnnotationComposer get sourceEntryId {
    final $$SourceEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ChaptersTableAnnotationComposer get chapterId {
    final $$ChaptersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.chapterId,
      referencedTable: $db.chapters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChaptersTableAnnotationComposer(
            $db: $db,
            $table: $db.chapters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgressTable,
          ProgressRow,
          $$ProgressTableFilterComposer,
          $$ProgressTableOrderingComposer,
          $$ProgressTableAnnotationComposer,
          $$ProgressTableCreateCompanionBuilder,
          $$ProgressTableUpdateCompanionBuilder,
          (ProgressRow, $$ProgressTableReferences),
          ProgressRow,
          PrefetchHooks Function({
            bool titleId,
            bool sourceEntryId,
            bool chapterId,
          })
        > {
  $$ProgressTableTableManager(_$AppDatabase db, $ProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> titleId = const Value.absent(),
                Value<int> sourceEntryId = const Value.absent(),
                Value<int> chapterId = const Value.absent(),
                Value<double?> chapterNumber = const Value.absent(),
                Value<int> pageIndex = const Value.absent(),
                Value<double> pageOffset = const Value.absent(),
                Value<double> chapterFraction = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ProgressCompanion(
                titleId: titleId,
                sourceEntryId: sourceEntryId,
                chapterId: chapterId,
                chapterNumber: chapterNumber,
                pageIndex: pageIndex,
                pageOffset: pageOffset,
                chapterFraction: chapterFraction,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> titleId = const Value.absent(),
                required int sourceEntryId,
                required int chapterId,
                Value<double?> chapterNumber = const Value.absent(),
                Value<int> pageIndex = const Value.absent(),
                Value<double> pageOffset = const Value.absent(),
                Value<double> chapterFraction = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ProgressCompanion.insert(
                titleId: titleId,
                sourceEntryId: sourceEntryId,
                chapterId: chapterId,
                chapterNumber: chapterNumber,
                pageIndex: pageIndex,
                pageOffset: pageOffset,
                chapterFraction: chapterFraction,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgressTable, ProgressRow>(table),
                  $$ProgressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({titleId = false, sourceEntryId = false, chapterId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (titleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.titleId,
                            referencedTable: $$ProgressTableReferences
                                ._titleIdTable(db),
                            referencedColumn: $$ProgressTableReferences
                                ._titleIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sourceEntryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceEntryId,
                            referencedTable: $$ProgressTableReferences
                                ._sourceEntryIdTable(db),
                            referencedColumn: $$ProgressTableReferences
                                ._sourceEntryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (chapterId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.chapterId,
                            referencedTable: $$ProgressTableReferences
                                ._chapterIdTable(db),
                            referencedColumn: $$ProgressTableReferences
                                ._chapterIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$ProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgressTable,
      ProgressRow,
      $$ProgressTableFilterComposer,
      $$ProgressTableOrderingComposer,
      $$ProgressTableAnnotationComposer,
      $$ProgressTableCreateCompanionBuilder,
      $$ProgressTableUpdateCompanionBuilder,
      (ProgressRow, $$ProgressTableReferences),
      ProgressRow,
      PrefetchHooks Function({bool titleId, bool sourceEntryId, bool chapterId})
    >;
typedef $$ChapterReadsTableCreateCompanionBuilder =
    ChapterReadsCompanion Function({
      required int titleId,
      required String readKey,
      Value<int?> chapterId,
      Value<int?> sourceEntryId,
      Value<bool> completed,
      Value<double> lastFraction,
      Value<DateTime> firstReadAt,
      Value<DateTime> lastReadAt,
      Value<int> rowid,
    });
typedef $$ChapterReadsTableUpdateCompanionBuilder =
    ChapterReadsCompanion Function({
      Value<int> titleId,
      Value<String> readKey,
      Value<int?> chapterId,
      Value<int?> sourceEntryId,
      Value<bool> completed,
      Value<double> lastFraction,
      Value<DateTime> firstReadAt,
      Value<DateTime> lastReadAt,
      Value<int> rowid,
    });

final class $$ChapterReadsTableReferences
    extends BaseReferences<_$AppDatabase, $ChapterReadsTable, ChapterReadRow> {
  $$ChapterReadsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TitlesTable _titleIdTable(_$AppDatabase db) =>
      db.titles.createAlias('chapter_reads__title_id__titles__id');

  $$TitlesTableProcessedTableManager get titleId {
    final $_column = $_itemColumn<int>('title_id')!;

    final manager = $$TitlesTableTableManager(
      $_db,
      $_db.titles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_titleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChapterReadsTableFilterComposer
    extends Composer<_$AppDatabase, $ChapterReadsTable> {
  $$ChapterReadsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get readKey => $composableBuilder(
    column: $table.readKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sourceEntryId => $composableBuilder(
    column: $table.sourceEntryId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get lastFraction => $composableBuilder(
    column: $table.lastFraction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstReadAt => $composableBuilder(
    column: $table.firstReadAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TitlesTableFilterComposer get titleId {
    final $$TitlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableFilterComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChapterReadsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChapterReadsTable> {
  $$ChapterReadsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get readKey => $composableBuilder(
    column: $table.readKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get chapterId => $composableBuilder(
    column: $table.chapterId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sourceEntryId => $composableBuilder(
    column: $table.sourceEntryId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get lastFraction => $composableBuilder(
    column: $table.lastFraction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstReadAt => $composableBuilder(
    column: $table.firstReadAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TitlesTableOrderingComposer get titleId {
    final $$TitlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableOrderingComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChapterReadsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChapterReadsTable> {
  $$ChapterReadsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get readKey =>
      $composableBuilder(column: $table.readKey, builder: (column) => column);

  GeneratedColumn<int> get chapterId =>
      $composableBuilder(column: $table.chapterId, builder: (column) => column);

  GeneratedColumn<int> get sourceEntryId => $composableBuilder(
    column: $table.sourceEntryId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<double> get lastFraction => $composableBuilder(
    column: $table.lastFraction,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get firstReadAt => $composableBuilder(
    column: $table.firstReadAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastReadAt => $composableBuilder(
    column: $table.lastReadAt,
    builder: (column) => column,
  );

  $$TitlesTableAnnotationComposer get titleId {
    final $$TitlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableAnnotationComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChapterReadsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChapterReadsTable,
          ChapterReadRow,
          $$ChapterReadsTableFilterComposer,
          $$ChapterReadsTableOrderingComposer,
          $$ChapterReadsTableAnnotationComposer,
          $$ChapterReadsTableCreateCompanionBuilder,
          $$ChapterReadsTableUpdateCompanionBuilder,
          (ChapterReadRow, $$ChapterReadsTableReferences),
          ChapterReadRow,
          PrefetchHooks Function({bool titleId})
        > {
  $$ChapterReadsTableTableManager(_$AppDatabase db, $ChapterReadsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChapterReadsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChapterReadsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChapterReadsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> titleId = const Value.absent(),
                Value<String> readKey = const Value.absent(),
                Value<int?> chapterId = const Value.absent(),
                Value<int?> sourceEntryId = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<double> lastFraction = const Value.absent(),
                Value<DateTime> firstReadAt = const Value.absent(),
                Value<DateTime> lastReadAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChapterReadsCompanion(
                titleId: titleId,
                readKey: readKey,
                chapterId: chapterId,
                sourceEntryId: sourceEntryId,
                completed: completed,
                lastFraction: lastFraction,
                firstReadAt: firstReadAt,
                lastReadAt: lastReadAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int titleId,
                required String readKey,
                Value<int?> chapterId = const Value.absent(),
                Value<int?> sourceEntryId = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<double> lastFraction = const Value.absent(),
                Value<DateTime> firstReadAt = const Value.absent(),
                Value<DateTime> lastReadAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChapterReadsCompanion.insert(
                titleId: titleId,
                readKey: readKey,
                chapterId: chapterId,
                sourceEntryId: sourceEntryId,
                completed: completed,
                lastFraction: lastFraction,
                firstReadAt: firstReadAt,
                lastReadAt: lastReadAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChapterReadsTable, ChapterReadRow>(table),
                  $$ChapterReadsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({titleId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (titleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.titleId,
                        referencedTable: $$ChapterReadsTableReferences
                            ._titleIdTable(db),
                        referencedColumn: $$ChapterReadsTableReferences
                            ._titleIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ChapterReadsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChapterReadsTable,
      ChapterReadRow,
      $$ChapterReadsTableFilterComposer,
      $$ChapterReadsTableOrderingComposer,
      $$ChapterReadsTableAnnotationComposer,
      $$ChapterReadsTableCreateCompanionBuilder,
      $$ChapterReadsTableUpdateCompanionBuilder,
      (ChapterReadRow, $$ChapterReadsTableReferences),
      ChapterReadRow,
      PrefetchHooks Function({bool titleId})
    >;
typedef $$LinkRejectionsTableCreateCompanionBuilder =
    LinkRejectionsCompanion Function({
      required int titleId,
      required int sourceEntryId,
      Value<DateTime> rejectedAt,
      Value<int> rowid,
    });
typedef $$LinkRejectionsTableUpdateCompanionBuilder =
    LinkRejectionsCompanion Function({
      Value<int> titleId,
      Value<int> sourceEntryId,
      Value<DateTime> rejectedAt,
      Value<int> rowid,
    });

final class $$LinkRejectionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $LinkRejectionsTable, LinkRejectionRow> {
  $$LinkRejectionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $TitlesTable _titleIdTable(_$AppDatabase db) =>
      db.titles.createAlias('link_rejections__title_id__titles__id');

  $$TitlesTableProcessedTableManager get titleId {
    final $_column = $_itemColumn<int>('title_id')!;

    final manager = $$TitlesTableTableManager(
      $_db,
      $_db.titles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_titleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SourceEntriesTable _sourceEntryIdTable(_$AppDatabase db) => db
      .sourceEntries
      .createAlias('link_rejections__source_entry_id__source_entries__id');

  $$SourceEntriesTableProcessedTableManager get sourceEntryId {
    final $_column = $_itemColumn<int>('source_entry_id')!;

    final manager = $$SourceEntriesTableTableManager(
      $_db,
      $_db.sourceEntries,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceEntryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LinkRejectionsTableFilterComposer
    extends Composer<_$AppDatabase, $LinkRejectionsTable> {
  $$LinkRejectionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get rejectedAt => $composableBuilder(
    column: $table.rejectedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$TitlesTableFilterComposer get titleId {
    final $$TitlesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableFilterComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceEntriesTableFilterComposer get sourceEntryId {
    final $$SourceEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableFilterComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LinkRejectionsTableOrderingComposer
    extends Composer<_$AppDatabase, $LinkRejectionsTable> {
  $$LinkRejectionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get rejectedAt => $composableBuilder(
    column: $table.rejectedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$TitlesTableOrderingComposer get titleId {
    final $$TitlesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableOrderingComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceEntriesTableOrderingComposer get sourceEntryId {
    final $$SourceEntriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableOrderingComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LinkRejectionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LinkRejectionsTable> {
  $$LinkRejectionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get rejectedAt => $composableBuilder(
    column: $table.rejectedAt,
    builder: (column) => column,
  );

  $$TitlesTableAnnotationComposer get titleId {
    final $$TitlesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.titleId,
      referencedTable: $db.titles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TitlesTableAnnotationComposer(
            $db: $db,
            $table: $db.titles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SourceEntriesTableAnnotationComposer get sourceEntryId {
    final $$SourceEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceEntryId,
      referencedTable: $db.sourceEntries,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SourceEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.sourceEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LinkRejectionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LinkRejectionsTable,
          LinkRejectionRow,
          $$LinkRejectionsTableFilterComposer,
          $$LinkRejectionsTableOrderingComposer,
          $$LinkRejectionsTableAnnotationComposer,
          $$LinkRejectionsTableCreateCompanionBuilder,
          $$LinkRejectionsTableUpdateCompanionBuilder,
          (LinkRejectionRow, $$LinkRejectionsTableReferences),
          LinkRejectionRow,
          PrefetchHooks Function({bool titleId, bool sourceEntryId})
        > {
  $$LinkRejectionsTableTableManager(
    _$AppDatabase db,
    $LinkRejectionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LinkRejectionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LinkRejectionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LinkRejectionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> titleId = const Value.absent(),
                Value<int> sourceEntryId = const Value.absent(),
                Value<DateTime> rejectedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LinkRejectionsCompanion(
                titleId: titleId,
                sourceEntryId: sourceEntryId,
                rejectedAt: rejectedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int titleId,
                required int sourceEntryId,
                Value<DateTime> rejectedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LinkRejectionsCompanion.insert(
                titleId: titleId,
                sourceEntryId: sourceEntryId,
                rejectedAt: rejectedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LinkRejectionsTable, LinkRejectionRow>(table),
                  $$LinkRejectionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({titleId = false, sourceEntryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (titleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.titleId,
                        referencedTable: $$LinkRejectionsTableReferences
                            ._titleIdTable(db),
                        referencedColumn: $$LinkRejectionsTableReferences
                            ._titleIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sourceEntryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceEntryId,
                        referencedTable: $$LinkRejectionsTableReferences
                            ._sourceEntryIdTable(db),
                        referencedColumn: $$LinkRejectionsTableReferences
                            ._sourceEntryIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$LinkRejectionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LinkRejectionsTable,
      LinkRejectionRow,
      $$LinkRejectionsTableFilterComposer,
      $$LinkRejectionsTableOrderingComposer,
      $$LinkRejectionsTableAnnotationComposer,
      $$LinkRejectionsTableCreateCompanionBuilder,
      $$LinkRejectionsTableUpdateCompanionBuilder,
      (LinkRejectionRow, $$LinkRejectionsTableReferences),
      LinkRejectionRow,
      PrefetchHooks Function({bool titleId, bool sourceEntryId})
    >;
typedef $$CatalogCacheTableCreateCompanionBuilder =
    CatalogCacheCompanion Function({
      required String sourceId,
      required String section,
      required int page,
      required String payload,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });
typedef $$CatalogCacheTableUpdateCompanionBuilder =
    CatalogCacheCompanion Function({
      Value<String> sourceId,
      Value<String> section,
      Value<int> page,
      Value<String> payload,
      Value<DateTime> fetchedAt,
      Value<int> rowid,
    });

class $$CatalogCacheTableFilterComposer
    extends Composer<_$AppDatabase, $CatalogCacheTable> {
  $$CatalogCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CatalogCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $CatalogCacheTable> {
  $$CatalogCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get sourceId => $composableBuilder(
    column: $table.sourceId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get page => $composableBuilder(
    column: $table.page,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CatalogCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $CatalogCacheTable> {
  $$CatalogCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get sourceId =>
      $composableBuilder(column: $table.sourceId, builder: (column) => column);

  GeneratedColumn<String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<int> get page =>
      $composableBuilder(column: $table.page, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$CatalogCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CatalogCacheTable,
          CatalogCacheRow,
          $$CatalogCacheTableFilterComposer,
          $$CatalogCacheTableOrderingComposer,
          $$CatalogCacheTableAnnotationComposer,
          $$CatalogCacheTableCreateCompanionBuilder,
          $$CatalogCacheTableUpdateCompanionBuilder,
          (
            CatalogCacheRow,
            BaseReferences<_$AppDatabase, $CatalogCacheTable, CatalogCacheRow>,
          ),
          CatalogCacheRow,
          PrefetchHooks Function()
        > {
  $$CatalogCacheTableTableManager(_$AppDatabase db, $CatalogCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CatalogCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CatalogCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CatalogCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> sourceId = const Value.absent(),
                Value<String> section = const Value.absent(),
                Value<int> page = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogCacheCompanion(
                sourceId: sourceId,
                section: section,
                page: page,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String sourceId,
                required String section,
                required int page,
                required String payload,
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CatalogCacheCompanion.insert(
                sourceId: sourceId,
                section: section,
                page: page,
                payload: payload,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CatalogCacheTable, CatalogCacheRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CatalogCacheTable,
                    CatalogCacheRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CatalogCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CatalogCacheTable,
      CatalogCacheRow,
      $$CatalogCacheTableFilterComposer,
      $$CatalogCacheTableOrderingComposer,
      $$CatalogCacheTableAnnotationComposer,
      $$CatalogCacheTableCreateCompanionBuilder,
      $$CatalogCacheTableUpdateCompanionBuilder,
      (
        CatalogCacheRow,
        BaseReferences<_$AppDatabase, $CatalogCacheTable, CatalogCacheRow>,
      ),
      CatalogCacheRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SourcesTableTableManager get sources =>
      $$SourcesTableTableManager(_db, _db.sources);
  $$TitlesTableTableManager get titles =>
      $$TitlesTableTableManager(_db, _db.titles);
  $$TitleAliasesTableTableManager get titleAliases =>
      $$TitleAliasesTableTableManager(_db, _db.titleAliases);
  $$SourceEntriesTableTableManager get sourceEntries =>
      $$SourceEntriesTableTableManager(_db, _db.sourceEntries);
  $$ChaptersTableTableManager get chapters =>
      $$ChaptersTableTableManager(_db, _db.chapters);
  $$LibraryEntriesTableTableManager get libraryEntries =>
      $$LibraryEntriesTableTableManager(_db, _db.libraryEntries);
  $$ProgressTableTableManager get progress =>
      $$ProgressTableTableManager(_db, _db.progress);
  $$ChapterReadsTableTableManager get chapterReads =>
      $$ChapterReadsTableTableManager(_db, _db.chapterReads);
  $$LinkRejectionsTableTableManager get linkRejections =>
      $$LinkRejectionsTableTableManager(_db, _db.linkRejections);
  $$CatalogCacheTableTableManager get catalogCache =>
      $$CatalogCacheTableTableManager(_db, _db.catalogCache);
}
