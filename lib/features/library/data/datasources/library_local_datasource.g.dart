// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_local_datasource.dart';

// ignore_for_file: type=lint
class $ProfilesTable extends Profiles
    with TableInfo<$ProfilesTable, DbProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<int> colorHex = GeneratedColumn<int>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0xFFE50914),
  );
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    colorHex,
    isDefault,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbProfile> instance, {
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
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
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
  DbProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_hex'],
      )!,
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class DbProfile extends DataClass implements Insertable<DbProfile> {
  final int id;
  final String name;
  final int colorHex;
  final bool isDefault;
  final DateTime createdAt;
  const DbProfile({
    required this.id,
    required this.name,
    required this.colorHex,
    required this.isDefault,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['color_hex'] = Variable<int>(colorHex);
    map['is_default'] = Variable<bool>(isDefault);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      name: Value(name),
      colorHex: Value(colorHex),
      isDefault: Value(isDefault),
      createdAt: Value(createdAt),
    );
  }

  factory DbProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbProfile(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorHex: serializer.fromJson<int>(json['colorHex']),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'colorHex': serializer.toJson<int>(colorHex),
      'isDefault': serializer.toJson<bool>(isDefault),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbProfile copyWith({
    int? id,
    String? name,
    int? colorHex,
    bool? isDefault,
    DateTime? createdAt,
  }) => DbProfile(
    id: id ?? this.id,
    name: name ?? this.name,
    colorHex: colorHex ?? this.colorHex,
    isDefault: isDefault ?? this.isDefault,
    createdAt: createdAt ?? this.createdAt,
  );
  DbProfile copyWithCompanion(ProfilesCompanion data) {
    return DbProfile(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbProfile(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, colorHex, isDefault, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbProfile &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorHex == this.colorHex &&
          other.isDefault == this.isDefault &&
          other.createdAt == this.createdAt);
}

class ProfilesCompanion extends UpdateCompanion<DbProfile> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> colorHex;
  final Value<bool> isDefault;
  final Value<DateTime> createdAt;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ProfilesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    this.colorHex = const Value.absent(),
    this.isDefault = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name);
  static Insertable<DbProfile> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? colorHex,
    Expression<bool>? isDefault,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorHex != null) 'color_hex': colorHex,
      if (isDefault != null) 'is_default': isDefault,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ProfilesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? colorHex,
    Value<bool>? isDefault,
    Value<DateTime>? createdAt,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorHex: colorHex ?? this.colorHex,
      isDefault: isDefault ?? this.isDefault,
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
    if (colorHex.present) {
      map['color_hex'] = Variable<int>(colorHex.value);
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorHex: $colorHex, ')
          ..write('isDefault: $isDefault, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $MediaSourcesTable extends MediaSources
    with TableInfo<$MediaSourcesTable, DbMediaSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaSourcesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _rootUriMeta = const VerificationMeta(
    'rootUri',
  );
  @override
  late final GeneratedColumn<String> rootUri = GeneratedColumn<String>(
    'root_uri',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _platformKindMeta = const VerificationMeta(
    'platformKind',
  );
  @override
  late final GeneratedColumn<String> platformKind = GeneratedColumn<String>(
    'platform_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bookmarkDataMeta = const VerificationMeta(
    'bookmarkData',
  );
  @override
  late final GeneratedColumn<String> bookmarkData = GeneratedColumn<String>(
    'bookmark_data',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('accessible'),
  );
  static const VerificationMeta _lastScannedAtMeta = const VerificationMeta(
    'lastScannedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastScannedAt =
      GeneratedColumn<DateTime>(
        'last_scanned_at',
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
  static const VerificationMeta _fileCountMeta = const VerificationMeta(
    'fileCount',
  );
  @override
  late final GeneratedColumn<int> fileCount = GeneratedColumn<int>(
    'file_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    rootUri,
    platformKind,
    bookmarkData,
    status,
    lastScannedAt,
    lastError,
    fileCount,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMediaSource> instance, {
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
    if (data.containsKey('root_uri')) {
      context.handle(
        _rootUriMeta,
        rootUri.isAcceptableOrUnknown(data['root_uri']!, _rootUriMeta),
      );
    } else if (isInserting) {
      context.missing(_rootUriMeta);
    }
    if (data.containsKey('platform_kind')) {
      context.handle(
        _platformKindMeta,
        platformKind.isAcceptableOrUnknown(
          data['platform_kind']!,
          _platformKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_platformKindMeta);
    }
    if (data.containsKey('bookmark_data')) {
      context.handle(
        _bookmarkDataMeta,
        bookmarkData.isAcceptableOrUnknown(
          data['bookmark_data']!,
          _bookmarkDataMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('last_scanned_at')) {
      context.handle(
        _lastScannedAtMeta,
        lastScannedAt.isAcceptableOrUnknown(
          data['last_scanned_at']!,
          _lastScannedAtMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('file_count')) {
      context.handle(
        _fileCountMeta,
        fileCount.isAcceptableOrUnknown(data['file_count']!, _fileCountMeta),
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
  DbMediaSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMediaSource(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      rootUri: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}root_uri'],
      )!,
      platformKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform_kind'],
      )!,
      bookmarkData: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bookmark_data'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      lastScannedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_scanned_at'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      fileCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_count'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MediaSourcesTable createAlias(String alias) {
    return $MediaSourcesTable(attachedDatabase, alias);
  }
}

class DbMediaSource extends DataClass implements Insertable<DbMediaSource> {
  final int id;
  final String name;
  final String rootUri;
  final String platformKind;
  final String? bookmarkData;
  final String status;
  final DateTime? lastScannedAt;
  final String? lastError;
  final int fileCount;
  final DateTime createdAt;
  const DbMediaSource({
    required this.id,
    required this.name,
    required this.rootUri,
    required this.platformKind,
    this.bookmarkData,
    required this.status,
    this.lastScannedAt,
    this.lastError,
    required this.fileCount,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['root_uri'] = Variable<String>(rootUri);
    map['platform_kind'] = Variable<String>(platformKind);
    if (!nullToAbsent || bookmarkData != null) {
      map['bookmark_data'] = Variable<String>(bookmarkData);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || lastScannedAt != null) {
      map['last_scanned_at'] = Variable<DateTime>(lastScannedAt);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['file_count'] = Variable<int>(fileCount);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MediaSourcesCompanion toCompanion(bool nullToAbsent) {
    return MediaSourcesCompanion(
      id: Value(id),
      name: Value(name),
      rootUri: Value(rootUri),
      platformKind: Value(platformKind),
      bookmarkData: bookmarkData == null && nullToAbsent
          ? const Value.absent()
          : Value(bookmarkData),
      status: Value(status),
      lastScannedAt: lastScannedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastScannedAt),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      fileCount: Value(fileCount),
      createdAt: Value(createdAt),
    );
  }

  factory DbMediaSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMediaSource(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      rootUri: serializer.fromJson<String>(json['rootUri']),
      platformKind: serializer.fromJson<String>(json['platformKind']),
      bookmarkData: serializer.fromJson<String?>(json['bookmarkData']),
      status: serializer.fromJson<String>(json['status']),
      lastScannedAt: serializer.fromJson<DateTime?>(json['lastScannedAt']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      fileCount: serializer.fromJson<int>(json['fileCount']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'rootUri': serializer.toJson<String>(rootUri),
      'platformKind': serializer.toJson<String>(platformKind),
      'bookmarkData': serializer.toJson<String?>(bookmarkData),
      'status': serializer.toJson<String>(status),
      'lastScannedAt': serializer.toJson<DateTime?>(lastScannedAt),
      'lastError': serializer.toJson<String?>(lastError),
      'fileCount': serializer.toJson<int>(fileCount),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbMediaSource copyWith({
    int? id,
    String? name,
    String? rootUri,
    String? platformKind,
    Value<String?> bookmarkData = const Value.absent(),
    String? status,
    Value<DateTime?> lastScannedAt = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
    int? fileCount,
    DateTime? createdAt,
  }) => DbMediaSource(
    id: id ?? this.id,
    name: name ?? this.name,
    rootUri: rootUri ?? this.rootUri,
    platformKind: platformKind ?? this.platformKind,
    bookmarkData: bookmarkData.present ? bookmarkData.value : this.bookmarkData,
    status: status ?? this.status,
    lastScannedAt: lastScannedAt.present
        ? lastScannedAt.value
        : this.lastScannedAt,
    lastError: lastError.present ? lastError.value : this.lastError,
    fileCount: fileCount ?? this.fileCount,
    createdAt: createdAt ?? this.createdAt,
  );
  DbMediaSource copyWithCompanion(MediaSourcesCompanion data) {
    return DbMediaSource(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      rootUri: data.rootUri.present ? data.rootUri.value : this.rootUri,
      platformKind: data.platformKind.present
          ? data.platformKind.value
          : this.platformKind,
      bookmarkData: data.bookmarkData.present
          ? data.bookmarkData.value
          : this.bookmarkData,
      status: data.status.present ? data.status.value : this.status,
      lastScannedAt: data.lastScannedAt.present
          ? data.lastScannedAt.value
          : this.lastScannedAt,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      fileCount: data.fileCount.present ? data.fileCount.value : this.fileCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMediaSource(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rootUri: $rootUri, ')
          ..write('platformKind: $platformKind, ')
          ..write('bookmarkData: $bookmarkData, ')
          ..write('status: $status, ')
          ..write('lastScannedAt: $lastScannedAt, ')
          ..write('lastError: $lastError, ')
          ..write('fileCount: $fileCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    rootUri,
    platformKind,
    bookmarkData,
    status,
    lastScannedAt,
    lastError,
    fileCount,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMediaSource &&
          other.id == this.id &&
          other.name == this.name &&
          other.rootUri == this.rootUri &&
          other.platformKind == this.platformKind &&
          other.bookmarkData == this.bookmarkData &&
          other.status == this.status &&
          other.lastScannedAt == this.lastScannedAt &&
          other.lastError == this.lastError &&
          other.fileCount == this.fileCount &&
          other.createdAt == this.createdAt);
}

class MediaSourcesCompanion extends UpdateCompanion<DbMediaSource> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> rootUri;
  final Value<String> platformKind;
  final Value<String?> bookmarkData;
  final Value<String> status;
  final Value<DateTime?> lastScannedAt;
  final Value<String?> lastError;
  final Value<int> fileCount;
  final Value<DateTime> createdAt;
  const MediaSourcesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.rootUri = const Value.absent(),
    this.platformKind = const Value.absent(),
    this.bookmarkData = const Value.absent(),
    this.status = const Value.absent(),
    this.lastScannedAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.fileCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MediaSourcesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String rootUri,
    required String platformKind,
    this.bookmarkData = const Value.absent(),
    this.status = const Value.absent(),
    this.lastScannedAt = const Value.absent(),
    this.lastError = const Value.absent(),
    this.fileCount = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       rootUri = Value(rootUri),
       platformKind = Value(platformKind);
  static Insertable<DbMediaSource> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? rootUri,
    Expression<String>? platformKind,
    Expression<String>? bookmarkData,
    Expression<String>? status,
    Expression<DateTime>? lastScannedAt,
    Expression<String>? lastError,
    Expression<int>? fileCount,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (rootUri != null) 'root_uri': rootUri,
      if (platformKind != null) 'platform_kind': platformKind,
      if (bookmarkData != null) 'bookmark_data': bookmarkData,
      if (status != null) 'status': status,
      if (lastScannedAt != null) 'last_scanned_at': lastScannedAt,
      if (lastError != null) 'last_error': lastError,
      if (fileCount != null) 'file_count': fileCount,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MediaSourcesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? rootUri,
    Value<String>? platformKind,
    Value<String?>? bookmarkData,
    Value<String>? status,
    Value<DateTime?>? lastScannedAt,
    Value<String?>? lastError,
    Value<int>? fileCount,
    Value<DateTime>? createdAt,
  }) {
    return MediaSourcesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      rootUri: rootUri ?? this.rootUri,
      platformKind: platformKind ?? this.platformKind,
      bookmarkData: bookmarkData ?? this.bookmarkData,
      status: status ?? this.status,
      lastScannedAt: lastScannedAt ?? this.lastScannedAt,
      lastError: lastError ?? this.lastError,
      fileCount: fileCount ?? this.fileCount,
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
    if (rootUri.present) {
      map['root_uri'] = Variable<String>(rootUri.value);
    }
    if (platformKind.present) {
      map['platform_kind'] = Variable<String>(platformKind.value);
    }
    if (bookmarkData.present) {
      map['bookmark_data'] = Variable<String>(bookmarkData.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (lastScannedAt.present) {
      map['last_scanned_at'] = Variable<DateTime>(lastScannedAt.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (fileCount.present) {
      map['file_count'] = Variable<int>(fileCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaSourcesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('rootUri: $rootUri, ')
          ..write('platformKind: $platformKind, ')
          ..write('bookmarkData: $bookmarkData, ')
          ..write('status: $status, ')
          ..write('lastScannedAt: $lastScannedAt, ')
          ..write('lastError: $lastError, ')
          ..write('fileCount: $fileCount, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TitlesTable extends Titles with TableInfo<$TitlesTable, Title> {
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
  static const VerificationMeta _tmdbIdMeta = const VerificationMeta('tmdbId');
  @override
  late final GeneratedColumn<int> tmdbId = GeneratedColumn<int>(
    'tmdb_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _overviewMeta = const VerificationMeta(
    'overview',
  );
  @override
  late final GeneratedColumn<String> overview = GeneratedColumn<String>(
    'overview',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _posterUrlMeta = const VerificationMeta(
    'posterUrl',
  );
  @override
  late final GeneratedColumn<String> posterUrl = GeneratedColumn<String>(
    'poster_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backdropUrlMeta = const VerificationMeta(
    'backdropUrl',
  );
  @override
  late final GeneratedColumn<String> backdropUrl = GeneratedColumn<String>(
    'backdrop_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _releaseDateMeta = const VerificationMeta(
    'releaseDate',
  );
  @override
  late final GeneratedColumn<String> releaseDate = GeneratedColumn<String>(
    'release_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voteAverageMeta = const VerificationMeta(
    'voteAverage',
  );
  @override
  late final GeneratedColumn<double> voteAverage = GeneratedColumn<double>(
    'vote_average',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _genresMeta = const VerificationMeta('genres');
  @override
  late final GeneratedColumn<String> genres = GeneratedColumn<String>(
    'genres',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _voteCountMeta = const VerificationMeta(
    'voteCount',
  );
  @override
  late final GeneratedColumn<int> voteCount = GeneratedColumn<int>(
    'vote_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _runtimeMinutesMeta = const VerificationMeta(
    'runtimeMinutes',
  );
  @override
  late final GeneratedColumn<int> runtimeMinutes = GeneratedColumn<int>(
    'runtime_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seasonCountMeta = const VerificationMeta(
    'seasonCount',
  );
  @override
  late final GeneratedColumn<int> seasonCount = GeneratedColumn<int>(
    'season_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _castJsonMeta = const VerificationMeta(
    'castJson',
  );
  @override
  late final GeneratedColumn<String> castJson = GeneratedColumn<String>(
    'cast_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _metadataUpdatedAtMeta = const VerificationMeta(
    'metadataUpdatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> metadataUpdatedAt =
      GeneratedColumn<DateTime>(
        'metadata_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tmdbId,
    mediaType,
    title,
    overview,
    posterUrl,
    backdropUrl,
    releaseDate,
    voteAverage,
    genres,
    voteCount,
    runtimeMinutes,
    seasonCount,
    castJson,
    status,
    metadataUpdatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'titles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Title> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tmdb_id')) {
      context.handle(
        _tmdbIdMeta,
        tmdbId.isAcceptableOrUnknown(data['tmdb_id']!, _tmdbIdMeta),
      );
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('overview')) {
      context.handle(
        _overviewMeta,
        overview.isAcceptableOrUnknown(data['overview']!, _overviewMeta),
      );
    }
    if (data.containsKey('poster_url')) {
      context.handle(
        _posterUrlMeta,
        posterUrl.isAcceptableOrUnknown(data['poster_url']!, _posterUrlMeta),
      );
    }
    if (data.containsKey('backdrop_url')) {
      context.handle(
        _backdropUrlMeta,
        backdropUrl.isAcceptableOrUnknown(
          data['backdrop_url']!,
          _backdropUrlMeta,
        ),
      );
    }
    if (data.containsKey('release_date')) {
      context.handle(
        _releaseDateMeta,
        releaseDate.isAcceptableOrUnknown(
          data['release_date']!,
          _releaseDateMeta,
        ),
      );
    }
    if (data.containsKey('vote_average')) {
      context.handle(
        _voteAverageMeta,
        voteAverage.isAcceptableOrUnknown(
          data['vote_average']!,
          _voteAverageMeta,
        ),
      );
    }
    if (data.containsKey('genres')) {
      context.handle(
        _genresMeta,
        genres.isAcceptableOrUnknown(data['genres']!, _genresMeta),
      );
    }
    if (data.containsKey('vote_count')) {
      context.handle(
        _voteCountMeta,
        voteCount.isAcceptableOrUnknown(data['vote_count']!, _voteCountMeta),
      );
    }
    if (data.containsKey('runtime_minutes')) {
      context.handle(
        _runtimeMinutesMeta,
        runtimeMinutes.isAcceptableOrUnknown(
          data['runtime_minutes']!,
          _runtimeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('season_count')) {
      context.handle(
        _seasonCountMeta,
        seasonCount.isAcceptableOrUnknown(
          data['season_count']!,
          _seasonCountMeta,
        ),
      );
    }
    if (data.containsKey('cast_json')) {
      context.handle(
        _castJsonMeta,
        castJson.isAcceptableOrUnknown(data['cast_json']!, _castJsonMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('metadata_updated_at')) {
      context.handle(
        _metadataUpdatedAtMeta,
        metadataUpdatedAt.isAcceptableOrUnknown(
          data['metadata_updated_at']!,
          _metadataUpdatedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Title map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Title(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tmdbId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tmdb_id'],
      ),
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      overview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overview'],
      ),
      posterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster_url'],
      ),
      backdropUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backdrop_url'],
      ),
      releaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}release_date'],
      ),
      voteAverage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vote_average'],
      )!,
      genres: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genres'],
      )!,
      voteCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}vote_count'],
      )!,
      runtimeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}runtime_minutes'],
      ),
      seasonCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_count'],
      ),
      castJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cast_json'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      metadataUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}metadata_updated_at'],
      ),
    );
  }

  @override
  $TitlesTable createAlias(String alias) {
    return $TitlesTable(attachedDatabase, alias);
  }
}

class Title extends DataClass implements Insertable<Title> {
  final int id;
  final int? tmdbId;
  final String mediaType;
  final String title;
  final String? overview;
  final String? posterUrl;
  final String? backdropUrl;
  final String? releaseDate;
  final double voteAverage;
  final String genres;
  final int voteCount;
  final int? runtimeMinutes;
  final int? seasonCount;
  final String castJson;
  final String? status;
  final DateTime? metadataUpdatedAt;
  const Title({
    required this.id,
    this.tmdbId,
    required this.mediaType,
    required this.title,
    this.overview,
    this.posterUrl,
    this.backdropUrl,
    this.releaseDate,
    required this.voteAverage,
    required this.genres,
    required this.voteCount,
    this.runtimeMinutes,
    this.seasonCount,
    required this.castJson,
    this.status,
    this.metadataUpdatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || tmdbId != null) {
      map['tmdb_id'] = Variable<int>(tmdbId);
    }
    map['media_type'] = Variable<String>(mediaType);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || overview != null) {
      map['overview'] = Variable<String>(overview);
    }
    if (!nullToAbsent || posterUrl != null) {
      map['poster_url'] = Variable<String>(posterUrl);
    }
    if (!nullToAbsent || backdropUrl != null) {
      map['backdrop_url'] = Variable<String>(backdropUrl);
    }
    if (!nullToAbsent || releaseDate != null) {
      map['release_date'] = Variable<String>(releaseDate);
    }
    map['vote_average'] = Variable<double>(voteAverage);
    map['genres'] = Variable<String>(genres);
    map['vote_count'] = Variable<int>(voteCount);
    if (!nullToAbsent || runtimeMinutes != null) {
      map['runtime_minutes'] = Variable<int>(runtimeMinutes);
    }
    if (!nullToAbsent || seasonCount != null) {
      map['season_count'] = Variable<int>(seasonCount);
    }
    map['cast_json'] = Variable<String>(castJson);
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || metadataUpdatedAt != null) {
      map['metadata_updated_at'] = Variable<DateTime>(metadataUpdatedAt);
    }
    return map;
  }

  TitlesCompanion toCompanion(bool nullToAbsent) {
    return TitlesCompanion(
      id: Value(id),
      tmdbId: tmdbId == null && nullToAbsent
          ? const Value.absent()
          : Value(tmdbId),
      mediaType: Value(mediaType),
      title: Value(title),
      overview: overview == null && nullToAbsent
          ? const Value.absent()
          : Value(overview),
      posterUrl: posterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(posterUrl),
      backdropUrl: backdropUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(backdropUrl),
      releaseDate: releaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(releaseDate),
      voteAverage: Value(voteAverage),
      genres: Value(genres),
      voteCount: Value(voteCount),
      runtimeMinutes: runtimeMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(runtimeMinutes),
      seasonCount: seasonCount == null && nullToAbsent
          ? const Value.absent()
          : Value(seasonCount),
      castJson: Value(castJson),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      metadataUpdatedAt: metadataUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(metadataUpdatedAt),
    );
  }

  factory Title.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Title(
      id: serializer.fromJson<int>(json['id']),
      tmdbId: serializer.fromJson<int?>(json['tmdbId']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      title: serializer.fromJson<String>(json['title']),
      overview: serializer.fromJson<String?>(json['overview']),
      posterUrl: serializer.fromJson<String?>(json['posterUrl']),
      backdropUrl: serializer.fromJson<String?>(json['backdropUrl']),
      releaseDate: serializer.fromJson<String?>(json['releaseDate']),
      voteAverage: serializer.fromJson<double>(json['voteAverage']),
      genres: serializer.fromJson<String>(json['genres']),
      voteCount: serializer.fromJson<int>(json['voteCount']),
      runtimeMinutes: serializer.fromJson<int?>(json['runtimeMinutes']),
      seasonCount: serializer.fromJson<int?>(json['seasonCount']),
      castJson: serializer.fromJson<String>(json['castJson']),
      status: serializer.fromJson<String?>(json['status']),
      metadataUpdatedAt: serializer.fromJson<DateTime?>(
        json['metadataUpdatedAt'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tmdbId': serializer.toJson<int?>(tmdbId),
      'mediaType': serializer.toJson<String>(mediaType),
      'title': serializer.toJson<String>(title),
      'overview': serializer.toJson<String?>(overview),
      'posterUrl': serializer.toJson<String?>(posterUrl),
      'backdropUrl': serializer.toJson<String?>(backdropUrl),
      'releaseDate': serializer.toJson<String?>(releaseDate),
      'voteAverage': serializer.toJson<double>(voteAverage),
      'genres': serializer.toJson<String>(genres),
      'voteCount': serializer.toJson<int>(voteCount),
      'runtimeMinutes': serializer.toJson<int?>(runtimeMinutes),
      'seasonCount': serializer.toJson<int?>(seasonCount),
      'castJson': serializer.toJson<String>(castJson),
      'status': serializer.toJson<String?>(status),
      'metadataUpdatedAt': serializer.toJson<DateTime?>(metadataUpdatedAt),
    };
  }

  Title copyWith({
    int? id,
    Value<int?> tmdbId = const Value.absent(),
    String? mediaType,
    String? title,
    Value<String?> overview = const Value.absent(),
    Value<String?> posterUrl = const Value.absent(),
    Value<String?> backdropUrl = const Value.absent(),
    Value<String?> releaseDate = const Value.absent(),
    double? voteAverage,
    String? genres,
    int? voteCount,
    Value<int?> runtimeMinutes = const Value.absent(),
    Value<int?> seasonCount = const Value.absent(),
    String? castJson,
    Value<String?> status = const Value.absent(),
    Value<DateTime?> metadataUpdatedAt = const Value.absent(),
  }) => Title(
    id: id ?? this.id,
    tmdbId: tmdbId.present ? tmdbId.value : this.tmdbId,
    mediaType: mediaType ?? this.mediaType,
    title: title ?? this.title,
    overview: overview.present ? overview.value : this.overview,
    posterUrl: posterUrl.present ? posterUrl.value : this.posterUrl,
    backdropUrl: backdropUrl.present ? backdropUrl.value : this.backdropUrl,
    releaseDate: releaseDate.present ? releaseDate.value : this.releaseDate,
    voteAverage: voteAverage ?? this.voteAverage,
    genres: genres ?? this.genres,
    voteCount: voteCount ?? this.voteCount,
    runtimeMinutes: runtimeMinutes.present
        ? runtimeMinutes.value
        : this.runtimeMinutes,
    seasonCount: seasonCount.present ? seasonCount.value : this.seasonCount,
    castJson: castJson ?? this.castJson,
    status: status.present ? status.value : this.status,
    metadataUpdatedAt: metadataUpdatedAt.present
        ? metadataUpdatedAt.value
        : this.metadataUpdatedAt,
  );
  Title copyWithCompanion(TitlesCompanion data) {
    return Title(
      id: data.id.present ? data.id.value : this.id,
      tmdbId: data.tmdbId.present ? data.tmdbId.value : this.tmdbId,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      title: data.title.present ? data.title.value : this.title,
      overview: data.overview.present ? data.overview.value : this.overview,
      posterUrl: data.posterUrl.present ? data.posterUrl.value : this.posterUrl,
      backdropUrl: data.backdropUrl.present
          ? data.backdropUrl.value
          : this.backdropUrl,
      releaseDate: data.releaseDate.present
          ? data.releaseDate.value
          : this.releaseDate,
      voteAverage: data.voteAverage.present
          ? data.voteAverage.value
          : this.voteAverage,
      genres: data.genres.present ? data.genres.value : this.genres,
      voteCount: data.voteCount.present ? data.voteCount.value : this.voteCount,
      runtimeMinutes: data.runtimeMinutes.present
          ? data.runtimeMinutes.value
          : this.runtimeMinutes,
      seasonCount: data.seasonCount.present
          ? data.seasonCount.value
          : this.seasonCount,
      castJson: data.castJson.present ? data.castJson.value : this.castJson,
      status: data.status.present ? data.status.value : this.status,
      metadataUpdatedAt: data.metadataUpdatedAt.present
          ? data.metadataUpdatedAt.value
          : this.metadataUpdatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Title(')
          ..write('id: $id, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('mediaType: $mediaType, ')
          ..write('title: $title, ')
          ..write('overview: $overview, ')
          ..write('posterUrl: $posterUrl, ')
          ..write('backdropUrl: $backdropUrl, ')
          ..write('releaseDate: $releaseDate, ')
          ..write('voteAverage: $voteAverage, ')
          ..write('genres: $genres, ')
          ..write('voteCount: $voteCount, ')
          ..write('runtimeMinutes: $runtimeMinutes, ')
          ..write('seasonCount: $seasonCount, ')
          ..write('castJson: $castJson, ')
          ..write('status: $status, ')
          ..write('metadataUpdatedAt: $metadataUpdatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tmdbId,
    mediaType,
    title,
    overview,
    posterUrl,
    backdropUrl,
    releaseDate,
    voteAverage,
    genres,
    voteCount,
    runtimeMinutes,
    seasonCount,
    castJson,
    status,
    metadataUpdatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Title &&
          other.id == this.id &&
          other.tmdbId == this.tmdbId &&
          other.mediaType == this.mediaType &&
          other.title == this.title &&
          other.overview == this.overview &&
          other.posterUrl == this.posterUrl &&
          other.backdropUrl == this.backdropUrl &&
          other.releaseDate == this.releaseDate &&
          other.voteAverage == this.voteAverage &&
          other.genres == this.genres &&
          other.voteCount == this.voteCount &&
          other.runtimeMinutes == this.runtimeMinutes &&
          other.seasonCount == this.seasonCount &&
          other.castJson == this.castJson &&
          other.status == this.status &&
          other.metadataUpdatedAt == this.metadataUpdatedAt);
}

class TitlesCompanion extends UpdateCompanion<Title> {
  final Value<int> id;
  final Value<int?> tmdbId;
  final Value<String> mediaType;
  final Value<String> title;
  final Value<String?> overview;
  final Value<String?> posterUrl;
  final Value<String?> backdropUrl;
  final Value<String?> releaseDate;
  final Value<double> voteAverage;
  final Value<String> genres;
  final Value<int> voteCount;
  final Value<int?> runtimeMinutes;
  final Value<int?> seasonCount;
  final Value<String> castJson;
  final Value<String?> status;
  final Value<DateTime?> metadataUpdatedAt;
  const TitlesCompanion({
    this.id = const Value.absent(),
    this.tmdbId = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.title = const Value.absent(),
    this.overview = const Value.absent(),
    this.posterUrl = const Value.absent(),
    this.backdropUrl = const Value.absent(),
    this.releaseDate = const Value.absent(),
    this.voteAverage = const Value.absent(),
    this.genres = const Value.absent(),
    this.voteCount = const Value.absent(),
    this.runtimeMinutes = const Value.absent(),
    this.seasonCount = const Value.absent(),
    this.castJson = const Value.absent(),
    this.status = const Value.absent(),
    this.metadataUpdatedAt = const Value.absent(),
  });
  TitlesCompanion.insert({
    this.id = const Value.absent(),
    this.tmdbId = const Value.absent(),
    required String mediaType,
    required String title,
    this.overview = const Value.absent(),
    this.posterUrl = const Value.absent(),
    this.backdropUrl = const Value.absent(),
    this.releaseDate = const Value.absent(),
    this.voteAverage = const Value.absent(),
    this.genres = const Value.absent(),
    this.voteCount = const Value.absent(),
    this.runtimeMinutes = const Value.absent(),
    this.seasonCount = const Value.absent(),
    this.castJson = const Value.absent(),
    this.status = const Value.absent(),
    this.metadataUpdatedAt = const Value.absent(),
  }) : mediaType = Value(mediaType),
       title = Value(title);
  static Insertable<Title> custom({
    Expression<int>? id,
    Expression<int>? tmdbId,
    Expression<String>? mediaType,
    Expression<String>? title,
    Expression<String>? overview,
    Expression<String>? posterUrl,
    Expression<String>? backdropUrl,
    Expression<String>? releaseDate,
    Expression<double>? voteAverage,
    Expression<String>? genres,
    Expression<int>? voteCount,
    Expression<int>? runtimeMinutes,
    Expression<int>? seasonCount,
    Expression<String>? castJson,
    Expression<String>? status,
    Expression<DateTime>? metadataUpdatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tmdbId != null) 'tmdb_id': tmdbId,
      if (mediaType != null) 'media_type': mediaType,
      if (title != null) 'title': title,
      if (overview != null) 'overview': overview,
      if (posterUrl != null) 'poster_url': posterUrl,
      if (backdropUrl != null) 'backdrop_url': backdropUrl,
      if (releaseDate != null) 'release_date': releaseDate,
      if (voteAverage != null) 'vote_average': voteAverage,
      if (genres != null) 'genres': genres,
      if (voteCount != null) 'vote_count': voteCount,
      if (runtimeMinutes != null) 'runtime_minutes': runtimeMinutes,
      if (seasonCount != null) 'season_count': seasonCount,
      if (castJson != null) 'cast_json': castJson,
      if (status != null) 'status': status,
      if (metadataUpdatedAt != null) 'metadata_updated_at': metadataUpdatedAt,
    });
  }

  TitlesCompanion copyWith({
    Value<int>? id,
    Value<int?>? tmdbId,
    Value<String>? mediaType,
    Value<String>? title,
    Value<String?>? overview,
    Value<String?>? posterUrl,
    Value<String?>? backdropUrl,
    Value<String?>? releaseDate,
    Value<double>? voteAverage,
    Value<String>? genres,
    Value<int>? voteCount,
    Value<int?>? runtimeMinutes,
    Value<int?>? seasonCount,
    Value<String>? castJson,
    Value<String?>? status,
    Value<DateTime?>? metadataUpdatedAt,
  }) {
    return TitlesCompanion(
      id: id ?? this.id,
      tmdbId: tmdbId ?? this.tmdbId,
      mediaType: mediaType ?? this.mediaType,
      title: title ?? this.title,
      overview: overview ?? this.overview,
      posterUrl: posterUrl ?? this.posterUrl,
      backdropUrl: backdropUrl ?? this.backdropUrl,
      releaseDate: releaseDate ?? this.releaseDate,
      voteAverage: voteAverage ?? this.voteAverage,
      genres: genres ?? this.genres,
      voteCount: voteCount ?? this.voteCount,
      runtimeMinutes: runtimeMinutes ?? this.runtimeMinutes,
      seasonCount: seasonCount ?? this.seasonCount,
      castJson: castJson ?? this.castJson,
      status: status ?? this.status,
      metadataUpdatedAt: metadataUpdatedAt ?? this.metadataUpdatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tmdbId.present) {
      map['tmdb_id'] = Variable<int>(tmdbId.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (overview.present) {
      map['overview'] = Variable<String>(overview.value);
    }
    if (posterUrl.present) {
      map['poster_url'] = Variable<String>(posterUrl.value);
    }
    if (backdropUrl.present) {
      map['backdrop_url'] = Variable<String>(backdropUrl.value);
    }
    if (releaseDate.present) {
      map['release_date'] = Variable<String>(releaseDate.value);
    }
    if (voteAverage.present) {
      map['vote_average'] = Variable<double>(voteAverage.value);
    }
    if (genres.present) {
      map['genres'] = Variable<String>(genres.value);
    }
    if (voteCount.present) {
      map['vote_count'] = Variable<int>(voteCount.value);
    }
    if (runtimeMinutes.present) {
      map['runtime_minutes'] = Variable<int>(runtimeMinutes.value);
    }
    if (seasonCount.present) {
      map['season_count'] = Variable<int>(seasonCount.value);
    }
    if (castJson.present) {
      map['cast_json'] = Variable<String>(castJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (metadataUpdatedAt.present) {
      map['metadata_updated_at'] = Variable<DateTime>(metadataUpdatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TitlesCompanion(')
          ..write('id: $id, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('mediaType: $mediaType, ')
          ..write('title: $title, ')
          ..write('overview: $overview, ')
          ..write('posterUrl: $posterUrl, ')
          ..write('backdropUrl: $backdropUrl, ')
          ..write('releaseDate: $releaseDate, ')
          ..write('voteAverage: $voteAverage, ')
          ..write('genres: $genres, ')
          ..write('voteCount: $voteCount, ')
          ..write('runtimeMinutes: $runtimeMinutes, ')
          ..write('seasonCount: $seasonCount, ')
          ..write('castJson: $castJson, ')
          ..write('status: $status, ')
          ..write('metadataUpdatedAt: $metadataUpdatedAt')
          ..write(')'))
        .toString();
  }
}

class $TvSeasonsTable extends TvSeasons
    with TableInfo<$TvSeasonsTable, DbTvSeason> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TvSeasonsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _seasonNumberMeta = const VerificationMeta(
    'seasonNumber',
  );
  @override
  late final GeneratedColumn<int> seasonNumber = GeneratedColumn<int>(
    'season_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _episodeCountMeta = const VerificationMeta(
    'episodeCount',
  );
  @override
  late final GeneratedColumn<int> episodeCount = GeneratedColumn<int>(
    'episode_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _overviewMeta = const VerificationMeta(
    'overview',
  );
  @override
  late final GeneratedColumn<String> overview = GeneratedColumn<String>(
    'overview',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _posterUrlMeta = const VerificationMeta(
    'posterUrl',
  );
  @override
  late final GeneratedColumn<String> posterUrl = GeneratedColumn<String>(
    'poster_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _airDateMeta = const VerificationMeta(
    'airDate',
  );
  @override
  late final GeneratedColumn<String> airDate = GeneratedColumn<String>(
    'air_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    id,
    titleId,
    seasonNumber,
    name,
    episodeCount,
    overview,
    posterUrl,
    airDate,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tv_seasons';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbTvSeason> instance, {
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
    if (data.containsKey('season_number')) {
      context.handle(
        _seasonNumberMeta,
        seasonNumber.isAcceptableOrUnknown(
          data['season_number']!,
          _seasonNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seasonNumberMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('episode_count')) {
      context.handle(
        _episodeCountMeta,
        episodeCount.isAcceptableOrUnknown(
          data['episode_count']!,
          _episodeCountMeta,
        ),
      );
    }
    if (data.containsKey('overview')) {
      context.handle(
        _overviewMeta,
        overview.isAcceptableOrUnknown(data['overview']!, _overviewMeta),
      );
    }
    if (data.containsKey('poster_url')) {
      context.handle(
        _posterUrlMeta,
        posterUrl.isAcceptableOrUnknown(data['poster_url']!, _posterUrlMeta),
      );
    }
    if (data.containsKey('air_date')) {
      context.handle(
        _airDateMeta,
        airDate.isAcceptableOrUnknown(data['air_date']!, _airDateMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbTvSeason map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbTvSeason(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      )!,
      seasonNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_number'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      episodeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode_count'],
      )!,
      overview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overview'],
      )!,
      posterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster_url'],
      ),
      airDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}air_date'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TvSeasonsTable createAlias(String alias) {
    return $TvSeasonsTable(attachedDatabase, alias);
  }
}

class DbTvSeason extends DataClass implements Insertable<DbTvSeason> {
  final int id;
  final int titleId;
  final int seasonNumber;
  final String name;
  final int episodeCount;
  final String overview;
  final String? posterUrl;
  final String? airDate;
  final DateTime updatedAt;
  const DbTvSeason({
    required this.id,
    required this.titleId,
    required this.seasonNumber,
    required this.name,
    required this.episodeCount,
    required this.overview,
    this.posterUrl,
    this.airDate,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title_id'] = Variable<int>(titleId);
    map['season_number'] = Variable<int>(seasonNumber);
    map['name'] = Variable<String>(name);
    map['episode_count'] = Variable<int>(episodeCount);
    map['overview'] = Variable<String>(overview);
    if (!nullToAbsent || posterUrl != null) {
      map['poster_url'] = Variable<String>(posterUrl);
    }
    if (!nullToAbsent || airDate != null) {
      map['air_date'] = Variable<String>(airDate);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TvSeasonsCompanion toCompanion(bool nullToAbsent) {
    return TvSeasonsCompanion(
      id: Value(id),
      titleId: Value(titleId),
      seasonNumber: Value(seasonNumber),
      name: Value(name),
      episodeCount: Value(episodeCount),
      overview: Value(overview),
      posterUrl: posterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(posterUrl),
      airDate: airDate == null && nullToAbsent
          ? const Value.absent()
          : Value(airDate),
      updatedAt: Value(updatedAt),
    );
  }

  factory DbTvSeason.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbTvSeason(
      id: serializer.fromJson<int>(json['id']),
      titleId: serializer.fromJson<int>(json['titleId']),
      seasonNumber: serializer.fromJson<int>(json['seasonNumber']),
      name: serializer.fromJson<String>(json['name']),
      episodeCount: serializer.fromJson<int>(json['episodeCount']),
      overview: serializer.fromJson<String>(json['overview']),
      posterUrl: serializer.fromJson<String?>(json['posterUrl']),
      airDate: serializer.fromJson<String?>(json['airDate']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titleId': serializer.toJson<int>(titleId),
      'seasonNumber': serializer.toJson<int>(seasonNumber),
      'name': serializer.toJson<String>(name),
      'episodeCount': serializer.toJson<int>(episodeCount),
      'overview': serializer.toJson<String>(overview),
      'posterUrl': serializer.toJson<String?>(posterUrl),
      'airDate': serializer.toJson<String?>(airDate),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DbTvSeason copyWith({
    int? id,
    int? titleId,
    int? seasonNumber,
    String? name,
    int? episodeCount,
    String? overview,
    Value<String?> posterUrl = const Value.absent(),
    Value<String?> airDate = const Value.absent(),
    DateTime? updatedAt,
  }) => DbTvSeason(
    id: id ?? this.id,
    titleId: titleId ?? this.titleId,
    seasonNumber: seasonNumber ?? this.seasonNumber,
    name: name ?? this.name,
    episodeCount: episodeCount ?? this.episodeCount,
    overview: overview ?? this.overview,
    posterUrl: posterUrl.present ? posterUrl.value : this.posterUrl,
    airDate: airDate.present ? airDate.value : this.airDate,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DbTvSeason copyWithCompanion(TvSeasonsCompanion data) {
    return DbTvSeason(
      id: data.id.present ? data.id.value : this.id,
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      seasonNumber: data.seasonNumber.present
          ? data.seasonNumber.value
          : this.seasonNumber,
      name: data.name.present ? data.name.value : this.name,
      episodeCount: data.episodeCount.present
          ? data.episodeCount.value
          : this.episodeCount,
      overview: data.overview.present ? data.overview.value : this.overview,
      posterUrl: data.posterUrl.present ? data.posterUrl.value : this.posterUrl,
      airDate: data.airDate.present ? data.airDate.value : this.airDate,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbTvSeason(')
          ..write('id: $id, ')
          ..write('titleId: $titleId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('name: $name, ')
          ..write('episodeCount: $episodeCount, ')
          ..write('overview: $overview, ')
          ..write('posterUrl: $posterUrl, ')
          ..write('airDate: $airDate, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    titleId,
    seasonNumber,
    name,
    episodeCount,
    overview,
    posterUrl,
    airDate,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbTvSeason &&
          other.id == this.id &&
          other.titleId == this.titleId &&
          other.seasonNumber == this.seasonNumber &&
          other.name == this.name &&
          other.episodeCount == this.episodeCount &&
          other.overview == this.overview &&
          other.posterUrl == this.posterUrl &&
          other.airDate == this.airDate &&
          other.updatedAt == this.updatedAt);
}

class TvSeasonsCompanion extends UpdateCompanion<DbTvSeason> {
  final Value<int> id;
  final Value<int> titleId;
  final Value<int> seasonNumber;
  final Value<String> name;
  final Value<int> episodeCount;
  final Value<String> overview;
  final Value<String?> posterUrl;
  final Value<String?> airDate;
  final Value<DateTime> updatedAt;
  const TvSeasonsCompanion({
    this.id = const Value.absent(),
    this.titleId = const Value.absent(),
    this.seasonNumber = const Value.absent(),
    this.name = const Value.absent(),
    this.episodeCount = const Value.absent(),
    this.overview = const Value.absent(),
    this.posterUrl = const Value.absent(),
    this.airDate = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TvSeasonsCompanion.insert({
    this.id = const Value.absent(),
    required int titleId,
    required int seasonNumber,
    required String name,
    this.episodeCount = const Value.absent(),
    this.overview = const Value.absent(),
    this.posterUrl = const Value.absent(),
    this.airDate = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : titleId = Value(titleId),
       seasonNumber = Value(seasonNumber),
       name = Value(name);
  static Insertable<DbTvSeason> custom({
    Expression<int>? id,
    Expression<int>? titleId,
    Expression<int>? seasonNumber,
    Expression<String>? name,
    Expression<int>? episodeCount,
    Expression<String>? overview,
    Expression<String>? posterUrl,
    Expression<String>? airDate,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titleId != null) 'title_id': titleId,
      if (seasonNumber != null) 'season_number': seasonNumber,
      if (name != null) 'name': name,
      if (episodeCount != null) 'episode_count': episodeCount,
      if (overview != null) 'overview': overview,
      if (posterUrl != null) 'poster_url': posterUrl,
      if (airDate != null) 'air_date': airDate,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TvSeasonsCompanion copyWith({
    Value<int>? id,
    Value<int>? titleId,
    Value<int>? seasonNumber,
    Value<String>? name,
    Value<int>? episodeCount,
    Value<String>? overview,
    Value<String?>? posterUrl,
    Value<String?>? airDate,
    Value<DateTime>? updatedAt,
  }) {
    return TvSeasonsCompanion(
      id: id ?? this.id,
      titleId: titleId ?? this.titleId,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      name: name ?? this.name,
      episodeCount: episodeCount ?? this.episodeCount,
      overview: overview ?? this.overview,
      posterUrl: posterUrl ?? this.posterUrl,
      airDate: airDate ?? this.airDate,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (seasonNumber.present) {
      map['season_number'] = Variable<int>(seasonNumber.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (episodeCount.present) {
      map['episode_count'] = Variable<int>(episodeCount.value);
    }
    if (overview.present) {
      map['overview'] = Variable<String>(overview.value);
    }
    if (posterUrl.present) {
      map['poster_url'] = Variable<String>(posterUrl.value);
    }
    if (airDate.present) {
      map['air_date'] = Variable<String>(airDate.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TvSeasonsCompanion(')
          ..write('id: $id, ')
          ..write('titleId: $titleId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('name: $name, ')
          ..write('episodeCount: $episodeCount, ')
          ..write('overview: $overview, ')
          ..write('posterUrl: $posterUrl, ')
          ..write('airDate: $airDate, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $TvEpisodesTable extends TvEpisodes
    with TableInfo<$TvEpisodesTable, DbTvEpisode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TvEpisodesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _seasonNumberMeta = const VerificationMeta(
    'seasonNumber',
  );
  @override
  late final GeneratedColumn<int> seasonNumber = GeneratedColumn<int>(
    'season_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _episodeNumberMeta = const VerificationMeta(
    'episodeNumber',
  );
  @override
  late final GeneratedColumn<int> episodeNumber = GeneratedColumn<int>(
    'episode_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _overviewMeta = const VerificationMeta(
    'overview',
  );
  @override
  late final GeneratedColumn<String> overview = GeneratedColumn<String>(
    'overview',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _runtimeMinutesMeta = const VerificationMeta(
    'runtimeMinutes',
  );
  @override
  late final GeneratedColumn<int> runtimeMinutes = GeneratedColumn<int>(
    'runtime_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _airDateMeta = const VerificationMeta(
    'airDate',
  );
  @override
  late final GeneratedColumn<String> airDate = GeneratedColumn<String>(
    'air_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stillUrlMeta = const VerificationMeta(
    'stillUrl',
  );
  @override
  late final GeneratedColumn<String> stillUrl = GeneratedColumn<String>(
    'still_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _voteAverageMeta = const VerificationMeta(
    'voteAverage',
  );
  @override
  late final GeneratedColumn<double> voteAverage = GeneratedColumn<double>(
    'vote_average',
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
    id,
    titleId,
    seasonNumber,
    episodeNumber,
    name,
    overview,
    runtimeMinutes,
    airDate,
    stillUrl,
    voteAverage,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tv_episodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbTvEpisode> instance, {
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
    if (data.containsKey('season_number')) {
      context.handle(
        _seasonNumberMeta,
        seasonNumber.isAcceptableOrUnknown(
          data['season_number']!,
          _seasonNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_seasonNumberMeta);
    }
    if (data.containsKey('episode_number')) {
      context.handle(
        _episodeNumberMeta,
        episodeNumber.isAcceptableOrUnknown(
          data['episode_number']!,
          _episodeNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_episodeNumberMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('overview')) {
      context.handle(
        _overviewMeta,
        overview.isAcceptableOrUnknown(data['overview']!, _overviewMeta),
      );
    }
    if (data.containsKey('runtime_minutes')) {
      context.handle(
        _runtimeMinutesMeta,
        runtimeMinutes.isAcceptableOrUnknown(
          data['runtime_minutes']!,
          _runtimeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('air_date')) {
      context.handle(
        _airDateMeta,
        airDate.isAcceptableOrUnknown(data['air_date']!, _airDateMeta),
      );
    }
    if (data.containsKey('still_url')) {
      context.handle(
        _stillUrlMeta,
        stillUrl.isAcceptableOrUnknown(data['still_url']!, _stillUrlMeta),
      );
    }
    if (data.containsKey('vote_average')) {
      context.handle(
        _voteAverageMeta,
        voteAverage.isAcceptableOrUnknown(
          data['vote_average']!,
          _voteAverageMeta,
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbTvEpisode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbTvEpisode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      )!,
      seasonNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_number'],
      )!,
      episodeNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode_number'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      overview: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}overview'],
      )!,
      runtimeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}runtime_minutes'],
      ),
      airDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}air_date'],
      ),
      stillUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}still_url'],
      ),
      voteAverage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vote_average'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $TvEpisodesTable createAlias(String alias) {
    return $TvEpisodesTable(attachedDatabase, alias);
  }
}

class DbTvEpisode extends DataClass implements Insertable<DbTvEpisode> {
  final int id;
  final int titleId;
  final int seasonNumber;
  final int episodeNumber;
  final String name;
  final String overview;
  final int? runtimeMinutes;
  final String? airDate;
  final String? stillUrl;
  final double voteAverage;
  final DateTime updatedAt;
  const DbTvEpisode({
    required this.id,
    required this.titleId,
    required this.seasonNumber,
    required this.episodeNumber,
    required this.name,
    required this.overview,
    this.runtimeMinutes,
    this.airDate,
    this.stillUrl,
    required this.voteAverage,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title_id'] = Variable<int>(titleId);
    map['season_number'] = Variable<int>(seasonNumber);
    map['episode_number'] = Variable<int>(episodeNumber);
    map['name'] = Variable<String>(name);
    map['overview'] = Variable<String>(overview);
    if (!nullToAbsent || runtimeMinutes != null) {
      map['runtime_minutes'] = Variable<int>(runtimeMinutes);
    }
    if (!nullToAbsent || airDate != null) {
      map['air_date'] = Variable<String>(airDate);
    }
    if (!nullToAbsent || stillUrl != null) {
      map['still_url'] = Variable<String>(stillUrl);
    }
    map['vote_average'] = Variable<double>(voteAverage);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  TvEpisodesCompanion toCompanion(bool nullToAbsent) {
    return TvEpisodesCompanion(
      id: Value(id),
      titleId: Value(titleId),
      seasonNumber: Value(seasonNumber),
      episodeNumber: Value(episodeNumber),
      name: Value(name),
      overview: Value(overview),
      runtimeMinutes: runtimeMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(runtimeMinutes),
      airDate: airDate == null && nullToAbsent
          ? const Value.absent()
          : Value(airDate),
      stillUrl: stillUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(stillUrl),
      voteAverage: Value(voteAverage),
      updatedAt: Value(updatedAt),
    );
  }

  factory DbTvEpisode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbTvEpisode(
      id: serializer.fromJson<int>(json['id']),
      titleId: serializer.fromJson<int>(json['titleId']),
      seasonNumber: serializer.fromJson<int>(json['seasonNumber']),
      episodeNumber: serializer.fromJson<int>(json['episodeNumber']),
      name: serializer.fromJson<String>(json['name']),
      overview: serializer.fromJson<String>(json['overview']),
      runtimeMinutes: serializer.fromJson<int?>(json['runtimeMinutes']),
      airDate: serializer.fromJson<String?>(json['airDate']),
      stillUrl: serializer.fromJson<String?>(json['stillUrl']),
      voteAverage: serializer.fromJson<double>(json['voteAverage']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titleId': serializer.toJson<int>(titleId),
      'seasonNumber': serializer.toJson<int>(seasonNumber),
      'episodeNumber': serializer.toJson<int>(episodeNumber),
      'name': serializer.toJson<String>(name),
      'overview': serializer.toJson<String>(overview),
      'runtimeMinutes': serializer.toJson<int?>(runtimeMinutes),
      'airDate': serializer.toJson<String?>(airDate),
      'stillUrl': serializer.toJson<String?>(stillUrl),
      'voteAverage': serializer.toJson<double>(voteAverage),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DbTvEpisode copyWith({
    int? id,
    int? titleId,
    int? seasonNumber,
    int? episodeNumber,
    String? name,
    String? overview,
    Value<int?> runtimeMinutes = const Value.absent(),
    Value<String?> airDate = const Value.absent(),
    Value<String?> stillUrl = const Value.absent(),
    double? voteAverage,
    DateTime? updatedAt,
  }) => DbTvEpisode(
    id: id ?? this.id,
    titleId: titleId ?? this.titleId,
    seasonNumber: seasonNumber ?? this.seasonNumber,
    episodeNumber: episodeNumber ?? this.episodeNumber,
    name: name ?? this.name,
    overview: overview ?? this.overview,
    runtimeMinutes: runtimeMinutes.present
        ? runtimeMinutes.value
        : this.runtimeMinutes,
    airDate: airDate.present ? airDate.value : this.airDate,
    stillUrl: stillUrl.present ? stillUrl.value : this.stillUrl,
    voteAverage: voteAverage ?? this.voteAverage,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DbTvEpisode copyWithCompanion(TvEpisodesCompanion data) {
    return DbTvEpisode(
      id: data.id.present ? data.id.value : this.id,
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      seasonNumber: data.seasonNumber.present
          ? data.seasonNumber.value
          : this.seasonNumber,
      episodeNumber: data.episodeNumber.present
          ? data.episodeNumber.value
          : this.episodeNumber,
      name: data.name.present ? data.name.value : this.name,
      overview: data.overview.present ? data.overview.value : this.overview,
      runtimeMinutes: data.runtimeMinutes.present
          ? data.runtimeMinutes.value
          : this.runtimeMinutes,
      airDate: data.airDate.present ? data.airDate.value : this.airDate,
      stillUrl: data.stillUrl.present ? data.stillUrl.value : this.stillUrl,
      voteAverage: data.voteAverage.present
          ? data.voteAverage.value
          : this.voteAverage,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbTvEpisode(')
          ..write('id: $id, ')
          ..write('titleId: $titleId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('episodeNumber: $episodeNumber, ')
          ..write('name: $name, ')
          ..write('overview: $overview, ')
          ..write('runtimeMinutes: $runtimeMinutes, ')
          ..write('airDate: $airDate, ')
          ..write('stillUrl: $stillUrl, ')
          ..write('voteAverage: $voteAverage, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    titleId,
    seasonNumber,
    episodeNumber,
    name,
    overview,
    runtimeMinutes,
    airDate,
    stillUrl,
    voteAverage,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbTvEpisode &&
          other.id == this.id &&
          other.titleId == this.titleId &&
          other.seasonNumber == this.seasonNumber &&
          other.episodeNumber == this.episodeNumber &&
          other.name == this.name &&
          other.overview == this.overview &&
          other.runtimeMinutes == this.runtimeMinutes &&
          other.airDate == this.airDate &&
          other.stillUrl == this.stillUrl &&
          other.voteAverage == this.voteAverage &&
          other.updatedAt == this.updatedAt);
}

class TvEpisodesCompanion extends UpdateCompanion<DbTvEpisode> {
  final Value<int> id;
  final Value<int> titleId;
  final Value<int> seasonNumber;
  final Value<int> episodeNumber;
  final Value<String> name;
  final Value<String> overview;
  final Value<int?> runtimeMinutes;
  final Value<String?> airDate;
  final Value<String?> stillUrl;
  final Value<double> voteAverage;
  final Value<DateTime> updatedAt;
  const TvEpisodesCompanion({
    this.id = const Value.absent(),
    this.titleId = const Value.absent(),
    this.seasonNumber = const Value.absent(),
    this.episodeNumber = const Value.absent(),
    this.name = const Value.absent(),
    this.overview = const Value.absent(),
    this.runtimeMinutes = const Value.absent(),
    this.airDate = const Value.absent(),
    this.stillUrl = const Value.absent(),
    this.voteAverage = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  TvEpisodesCompanion.insert({
    this.id = const Value.absent(),
    required int titleId,
    required int seasonNumber,
    required int episodeNumber,
    required String name,
    this.overview = const Value.absent(),
    this.runtimeMinutes = const Value.absent(),
    this.airDate = const Value.absent(),
    this.stillUrl = const Value.absent(),
    this.voteAverage = const Value.absent(),
    this.updatedAt = const Value.absent(),
  }) : titleId = Value(titleId),
       seasonNumber = Value(seasonNumber),
       episodeNumber = Value(episodeNumber),
       name = Value(name);
  static Insertable<DbTvEpisode> custom({
    Expression<int>? id,
    Expression<int>? titleId,
    Expression<int>? seasonNumber,
    Expression<int>? episodeNumber,
    Expression<String>? name,
    Expression<String>? overview,
    Expression<int>? runtimeMinutes,
    Expression<String>? airDate,
    Expression<String>? stillUrl,
    Expression<double>? voteAverage,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titleId != null) 'title_id': titleId,
      if (seasonNumber != null) 'season_number': seasonNumber,
      if (episodeNumber != null) 'episode_number': episodeNumber,
      if (name != null) 'name': name,
      if (overview != null) 'overview': overview,
      if (runtimeMinutes != null) 'runtime_minutes': runtimeMinutes,
      if (airDate != null) 'air_date': airDate,
      if (stillUrl != null) 'still_url': stillUrl,
      if (voteAverage != null) 'vote_average': voteAverage,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  TvEpisodesCompanion copyWith({
    Value<int>? id,
    Value<int>? titleId,
    Value<int>? seasonNumber,
    Value<int>? episodeNumber,
    Value<String>? name,
    Value<String>? overview,
    Value<int?>? runtimeMinutes,
    Value<String?>? airDate,
    Value<String?>? stillUrl,
    Value<double>? voteAverage,
    Value<DateTime>? updatedAt,
  }) {
    return TvEpisodesCompanion(
      id: id ?? this.id,
      titleId: titleId ?? this.titleId,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      episodeNumber: episodeNumber ?? this.episodeNumber,
      name: name ?? this.name,
      overview: overview ?? this.overview,
      runtimeMinutes: runtimeMinutes ?? this.runtimeMinutes,
      airDate: airDate ?? this.airDate,
      stillUrl: stillUrl ?? this.stillUrl,
      voteAverage: voteAverage ?? this.voteAverage,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (seasonNumber.present) {
      map['season_number'] = Variable<int>(seasonNumber.value);
    }
    if (episodeNumber.present) {
      map['episode_number'] = Variable<int>(episodeNumber.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (overview.present) {
      map['overview'] = Variable<String>(overview.value);
    }
    if (runtimeMinutes.present) {
      map['runtime_minutes'] = Variable<int>(runtimeMinutes.value);
    }
    if (airDate.present) {
      map['air_date'] = Variable<String>(airDate.value);
    }
    if (stillUrl.present) {
      map['still_url'] = Variable<String>(stillUrl.value);
    }
    if (voteAverage.present) {
      map['vote_average'] = Variable<double>(voteAverage.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TvEpisodesCompanion(')
          ..write('id: $id, ')
          ..write('titleId: $titleId, ')
          ..write('seasonNumber: $seasonNumber, ')
          ..write('episodeNumber: $episodeNumber, ')
          ..write('name: $name, ')
          ..write('overview: $overview, ')
          ..write('runtimeMinutes: $runtimeMinutes, ')
          ..write('airDate: $airDate, ')
          ..write('stillUrl: $stillUrl, ')
          ..write('voteAverage: $voteAverage, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $MediaFilesTable extends MediaFiles
    with TableInfo<$MediaFilesTable, DbMediaFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaFilesTable(this.attachedDatabase, [this._alias]);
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
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES titles (id)',
    ),
  );
  static const VerificationMeta _sourceIdMeta = const VerificationMeta(
    'sourceId',
  );
  @override
  late final GeneratedColumn<int> sourceId = GeneratedColumn<int>(
    'source_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_sources (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extensionMeta = const VerificationMeta(
    'extension',
  );
  @override
  late final GeneratedColumn<String> extension = GeneratedColumn<String>(
    'extension',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<DateTime> modifiedAt = GeneratedColumn<DateTime>(
    'modified_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _resolutionMeta = const VerificationMeta(
    'resolution',
  );
  @override
  late final GeneratedColumn<String> resolution = GeneratedColumn<String>(
    'resolution',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<String> quality = GeneratedColumn<String>(
    'quality',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seasonMeta = const VerificationMeta('season');
  @override
  late final GeneratedColumn<int> season = GeneratedColumn<int>(
    'season',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeMeta = const VerificationMeta(
    'episode',
  );
  @override
  late final GeneratedColumn<int> episode = GeneratedColumn<int>(
    'episode',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fileStatusMeta = const VerificationMeta(
    'fileStatus',
  );
  @override
  late final GeneratedColumn<String> fileStatus = GeneratedColumn<String>(
    'file_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('available'),
  );
  static const VerificationMeta _matchStatusMeta = const VerificationMeta(
    'matchStatus',
  );
  @override
  late final GeneratedColumn<String> matchStatus = GeneratedColumn<String>(
    'match_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unmatched'),
  );
  static const VerificationMeta _matchConfidenceMeta = const VerificationMeta(
    'matchConfidence',
  );
  @override
  late final GeneratedColumn<double> matchConfidence = GeneratedColumn<double>(
    'match_confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _isManualMatchMeta = const VerificationMeta(
    'isManualMatch',
  );
  @override
  late final GeneratedColumn<bool> isManualMatch = GeneratedColumn<bool>(
    'is_manual_match',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_manual_match" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _normalizedTitleMeta = const VerificationMeta(
    'normalizedTitle',
  );
  @override
  late final GeneratedColumn<String> normalizedTitle = GeneratedColumn<String>(
    'normalized_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _parsedYearMeta = const VerificationMeta(
    'parsedYear',
  );
  @override
  late final GeneratedColumn<int> parsedYear = GeneratedColumn<int>(
    'parsed_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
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
    titleId,
    sourceId,
    filePath,
    fileName,
    relativePath,
    extension,
    sizeBytes,
    modifiedAt,
    durationMs,
    resolution,
    quality,
    season,
    episode,
    fileStatus,
    matchStatus,
    matchConfidence,
    isManualMatch,
    normalizedTitle,
    parsedYear,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbMediaFile> instance, {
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
    }
    if (data.containsKey('source_id')) {
      context.handle(
        _sourceIdMeta,
        sourceId.isAcceptableOrUnknown(data['source_id']!, _sourceIdMeta),
      );
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    }
    if (data.containsKey('extension')) {
      context.handle(
        _extensionMeta,
        extension.isAcceptableOrUnknown(data['extension']!, _extensionMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('resolution')) {
      context.handle(
        _resolutionMeta,
        resolution.isAcceptableOrUnknown(data['resolution']!, _resolutionMeta),
      );
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    }
    if (data.containsKey('season')) {
      context.handle(
        _seasonMeta,
        season.isAcceptableOrUnknown(data['season']!, _seasonMeta),
      );
    }
    if (data.containsKey('episode')) {
      context.handle(
        _episodeMeta,
        episode.isAcceptableOrUnknown(data['episode']!, _episodeMeta),
      );
    }
    if (data.containsKey('file_status')) {
      context.handle(
        _fileStatusMeta,
        fileStatus.isAcceptableOrUnknown(data['file_status']!, _fileStatusMeta),
      );
    }
    if (data.containsKey('match_status')) {
      context.handle(
        _matchStatusMeta,
        matchStatus.isAcceptableOrUnknown(
          data['match_status']!,
          _matchStatusMeta,
        ),
      );
    }
    if (data.containsKey('match_confidence')) {
      context.handle(
        _matchConfidenceMeta,
        matchConfidence.isAcceptableOrUnknown(
          data['match_confidence']!,
          _matchConfidenceMeta,
        ),
      );
    }
    if (data.containsKey('is_manual_match')) {
      context.handle(
        _isManualMatchMeta,
        isManualMatch.isAcceptableOrUnknown(
          data['is_manual_match']!,
          _isManualMatchMeta,
        ),
      );
    }
    if (data.containsKey('normalized_title')) {
      context.handle(
        _normalizedTitleMeta,
        normalizedTitle.isAcceptableOrUnknown(
          data['normalized_title']!,
          _normalizedTitleMeta,
        ),
      );
    }
    if (data.containsKey('parsed_year')) {
      context.handle(
        _parsedYearMeta,
        parsedYear.isAcceptableOrUnknown(data['parsed_year']!, _parsedYearMeta),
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
  DbMediaFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbMediaFile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      ),
      sourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}source_id'],
      ),
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      ),
      extension: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extension'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}modified_at'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      resolution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}resolution'],
      ),
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality'],
      ),
      season: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season'],
      ),
      episode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode'],
      ),
      fileStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_status'],
      )!,
      matchStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_status'],
      )!,
      matchConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}match_confidence'],
      )!,
      isManualMatch: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_manual_match'],
      )!,
      normalizedTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_title'],
      ),
      parsedYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}parsed_year'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $MediaFilesTable createAlias(String alias) {
    return $MediaFilesTable(attachedDatabase, alias);
  }
}

class DbMediaFile extends DataClass implements Insertable<DbMediaFile> {
  final int id;
  final int? titleId;
  final int? sourceId;
  final String filePath;
  final String fileName;
  final String? relativePath;
  final String? extension;
  final int sizeBytes;
  final DateTime? modifiedAt;
  final int? durationMs;
  final String? resolution;
  final String? quality;
  final int? season;
  final int? episode;
  final String fileStatus;
  final String matchStatus;
  final double matchConfidence;
  final bool isManualMatch;
  final String? normalizedTitle;
  final int? parsedYear;
  final DateTime createdAt;
  const DbMediaFile({
    required this.id,
    this.titleId,
    this.sourceId,
    required this.filePath,
    required this.fileName,
    this.relativePath,
    this.extension,
    required this.sizeBytes,
    this.modifiedAt,
    this.durationMs,
    this.resolution,
    this.quality,
    this.season,
    this.episode,
    required this.fileStatus,
    required this.matchStatus,
    required this.matchConfidence,
    required this.isManualMatch,
    this.normalizedTitle,
    this.parsedYear,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || titleId != null) {
      map['title_id'] = Variable<int>(titleId);
    }
    if (!nullToAbsent || sourceId != null) {
      map['source_id'] = Variable<int>(sourceId);
    }
    map['file_path'] = Variable<String>(filePath);
    map['file_name'] = Variable<String>(fileName);
    if (!nullToAbsent || relativePath != null) {
      map['relative_path'] = Variable<String>(relativePath);
    }
    if (!nullToAbsent || extension != null) {
      map['extension'] = Variable<String>(extension);
    }
    map['size_bytes'] = Variable<int>(sizeBytes);
    if (!nullToAbsent || modifiedAt != null) {
      map['modified_at'] = Variable<DateTime>(modifiedAt);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || resolution != null) {
      map['resolution'] = Variable<String>(resolution);
    }
    if (!nullToAbsent || quality != null) {
      map['quality'] = Variable<String>(quality);
    }
    if (!nullToAbsent || season != null) {
      map['season'] = Variable<int>(season);
    }
    if (!nullToAbsent || episode != null) {
      map['episode'] = Variable<int>(episode);
    }
    map['file_status'] = Variable<String>(fileStatus);
    map['match_status'] = Variable<String>(matchStatus);
    map['match_confidence'] = Variable<double>(matchConfidence);
    map['is_manual_match'] = Variable<bool>(isManualMatch);
    if (!nullToAbsent || normalizedTitle != null) {
      map['normalized_title'] = Variable<String>(normalizedTitle);
    }
    if (!nullToAbsent || parsedYear != null) {
      map['parsed_year'] = Variable<int>(parsedYear);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  MediaFilesCompanion toCompanion(bool nullToAbsent) {
    return MediaFilesCompanion(
      id: Value(id),
      titleId: titleId == null && nullToAbsent
          ? const Value.absent()
          : Value(titleId),
      sourceId: sourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceId),
      filePath: Value(filePath),
      fileName: Value(fileName),
      relativePath: relativePath == null && nullToAbsent
          ? const Value.absent()
          : Value(relativePath),
      extension: extension == null && nullToAbsent
          ? const Value.absent()
          : Value(extension),
      sizeBytes: Value(sizeBytes),
      modifiedAt: modifiedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedAt),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      resolution: resolution == null && nullToAbsent
          ? const Value.absent()
          : Value(resolution),
      quality: quality == null && nullToAbsent
          ? const Value.absent()
          : Value(quality),
      season: season == null && nullToAbsent
          ? const Value.absent()
          : Value(season),
      episode: episode == null && nullToAbsent
          ? const Value.absent()
          : Value(episode),
      fileStatus: Value(fileStatus),
      matchStatus: Value(matchStatus),
      matchConfidence: Value(matchConfidence),
      isManualMatch: Value(isManualMatch),
      normalizedTitle: normalizedTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(normalizedTitle),
      parsedYear: parsedYear == null && nullToAbsent
          ? const Value.absent()
          : Value(parsedYear),
      createdAt: Value(createdAt),
    );
  }

  factory DbMediaFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbMediaFile(
      id: serializer.fromJson<int>(json['id']),
      titleId: serializer.fromJson<int?>(json['titleId']),
      sourceId: serializer.fromJson<int?>(json['sourceId']),
      filePath: serializer.fromJson<String>(json['filePath']),
      fileName: serializer.fromJson<String>(json['fileName']),
      relativePath: serializer.fromJson<String?>(json['relativePath']),
      extension: serializer.fromJson<String?>(json['extension']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      modifiedAt: serializer.fromJson<DateTime?>(json['modifiedAt']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      resolution: serializer.fromJson<String?>(json['resolution']),
      quality: serializer.fromJson<String?>(json['quality']),
      season: serializer.fromJson<int?>(json['season']),
      episode: serializer.fromJson<int?>(json['episode']),
      fileStatus: serializer.fromJson<String>(json['fileStatus']),
      matchStatus: serializer.fromJson<String>(json['matchStatus']),
      matchConfidence: serializer.fromJson<double>(json['matchConfidence']),
      isManualMatch: serializer.fromJson<bool>(json['isManualMatch']),
      normalizedTitle: serializer.fromJson<String?>(json['normalizedTitle']),
      parsedYear: serializer.fromJson<int?>(json['parsedYear']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'titleId': serializer.toJson<int?>(titleId),
      'sourceId': serializer.toJson<int?>(sourceId),
      'filePath': serializer.toJson<String>(filePath),
      'fileName': serializer.toJson<String>(fileName),
      'relativePath': serializer.toJson<String?>(relativePath),
      'extension': serializer.toJson<String?>(extension),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'modifiedAt': serializer.toJson<DateTime?>(modifiedAt),
      'durationMs': serializer.toJson<int?>(durationMs),
      'resolution': serializer.toJson<String?>(resolution),
      'quality': serializer.toJson<String?>(quality),
      'season': serializer.toJson<int?>(season),
      'episode': serializer.toJson<int?>(episode),
      'fileStatus': serializer.toJson<String>(fileStatus),
      'matchStatus': serializer.toJson<String>(matchStatus),
      'matchConfidence': serializer.toJson<double>(matchConfidence),
      'isManualMatch': serializer.toJson<bool>(isManualMatch),
      'normalizedTitle': serializer.toJson<String?>(normalizedTitle),
      'parsedYear': serializer.toJson<int?>(parsedYear),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbMediaFile copyWith({
    int? id,
    Value<int?> titleId = const Value.absent(),
    Value<int?> sourceId = const Value.absent(),
    String? filePath,
    String? fileName,
    Value<String?> relativePath = const Value.absent(),
    Value<String?> extension = const Value.absent(),
    int? sizeBytes,
    Value<DateTime?> modifiedAt = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<String?> resolution = const Value.absent(),
    Value<String?> quality = const Value.absent(),
    Value<int?> season = const Value.absent(),
    Value<int?> episode = const Value.absent(),
    String? fileStatus,
    String? matchStatus,
    double? matchConfidence,
    bool? isManualMatch,
    Value<String?> normalizedTitle = const Value.absent(),
    Value<int?> parsedYear = const Value.absent(),
    DateTime? createdAt,
  }) => DbMediaFile(
    id: id ?? this.id,
    titleId: titleId.present ? titleId.value : this.titleId,
    sourceId: sourceId.present ? sourceId.value : this.sourceId,
    filePath: filePath ?? this.filePath,
    fileName: fileName ?? this.fileName,
    relativePath: relativePath.present ? relativePath.value : this.relativePath,
    extension: extension.present ? extension.value : this.extension,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    modifiedAt: modifiedAt.present ? modifiedAt.value : this.modifiedAt,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    resolution: resolution.present ? resolution.value : this.resolution,
    quality: quality.present ? quality.value : this.quality,
    season: season.present ? season.value : this.season,
    episode: episode.present ? episode.value : this.episode,
    fileStatus: fileStatus ?? this.fileStatus,
    matchStatus: matchStatus ?? this.matchStatus,
    matchConfidence: matchConfidence ?? this.matchConfidence,
    isManualMatch: isManualMatch ?? this.isManualMatch,
    normalizedTitle: normalizedTitle.present
        ? normalizedTitle.value
        : this.normalizedTitle,
    parsedYear: parsedYear.present ? parsedYear.value : this.parsedYear,
    createdAt: createdAt ?? this.createdAt,
  );
  DbMediaFile copyWithCompanion(MediaFilesCompanion data) {
    return DbMediaFile(
      id: data.id.present ? data.id.value : this.id,
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      sourceId: data.sourceId.present ? data.sourceId.value : this.sourceId,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      extension: data.extension.present ? data.extension.value : this.extension,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      resolution: data.resolution.present
          ? data.resolution.value
          : this.resolution,
      quality: data.quality.present ? data.quality.value : this.quality,
      season: data.season.present ? data.season.value : this.season,
      episode: data.episode.present ? data.episode.value : this.episode,
      fileStatus: data.fileStatus.present
          ? data.fileStatus.value
          : this.fileStatus,
      matchStatus: data.matchStatus.present
          ? data.matchStatus.value
          : this.matchStatus,
      matchConfidence: data.matchConfidence.present
          ? data.matchConfidence.value
          : this.matchConfidence,
      isManualMatch: data.isManualMatch.present
          ? data.isManualMatch.value
          : this.isManualMatch,
      normalizedTitle: data.normalizedTitle.present
          ? data.normalizedTitle.value
          : this.normalizedTitle,
      parsedYear: data.parsedYear.present
          ? data.parsedYear.value
          : this.parsedYear,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbMediaFile(')
          ..write('id: $id, ')
          ..write('titleId: $titleId, ')
          ..write('sourceId: $sourceId, ')
          ..write('filePath: $filePath, ')
          ..write('fileName: $fileName, ')
          ..write('relativePath: $relativePath, ')
          ..write('extension: $extension, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('resolution: $resolution, ')
          ..write('quality: $quality, ')
          ..write('season: $season, ')
          ..write('episode: $episode, ')
          ..write('fileStatus: $fileStatus, ')
          ..write('matchStatus: $matchStatus, ')
          ..write('matchConfidence: $matchConfidence, ')
          ..write('isManualMatch: $isManualMatch, ')
          ..write('normalizedTitle: $normalizedTitle, ')
          ..write('parsedYear: $parsedYear, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    titleId,
    sourceId,
    filePath,
    fileName,
    relativePath,
    extension,
    sizeBytes,
    modifiedAt,
    durationMs,
    resolution,
    quality,
    season,
    episode,
    fileStatus,
    matchStatus,
    matchConfidence,
    isManualMatch,
    normalizedTitle,
    parsedYear,
    createdAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbMediaFile &&
          other.id == this.id &&
          other.titleId == this.titleId &&
          other.sourceId == this.sourceId &&
          other.filePath == this.filePath &&
          other.fileName == this.fileName &&
          other.relativePath == this.relativePath &&
          other.extension == this.extension &&
          other.sizeBytes == this.sizeBytes &&
          other.modifiedAt == this.modifiedAt &&
          other.durationMs == this.durationMs &&
          other.resolution == this.resolution &&
          other.quality == this.quality &&
          other.season == this.season &&
          other.episode == this.episode &&
          other.fileStatus == this.fileStatus &&
          other.matchStatus == this.matchStatus &&
          other.matchConfidence == this.matchConfidence &&
          other.isManualMatch == this.isManualMatch &&
          other.normalizedTitle == this.normalizedTitle &&
          other.parsedYear == this.parsedYear &&
          other.createdAt == this.createdAt);
}

class MediaFilesCompanion extends UpdateCompanion<DbMediaFile> {
  final Value<int> id;
  final Value<int?> titleId;
  final Value<int?> sourceId;
  final Value<String> filePath;
  final Value<String> fileName;
  final Value<String?> relativePath;
  final Value<String?> extension;
  final Value<int> sizeBytes;
  final Value<DateTime?> modifiedAt;
  final Value<int?> durationMs;
  final Value<String?> resolution;
  final Value<String?> quality;
  final Value<int?> season;
  final Value<int?> episode;
  final Value<String> fileStatus;
  final Value<String> matchStatus;
  final Value<double> matchConfidence;
  final Value<bool> isManualMatch;
  final Value<String?> normalizedTitle;
  final Value<int?> parsedYear;
  final Value<DateTime> createdAt;
  const MediaFilesCompanion({
    this.id = const Value.absent(),
    this.titleId = const Value.absent(),
    this.sourceId = const Value.absent(),
    this.filePath = const Value.absent(),
    this.fileName = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.extension = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.resolution = const Value.absent(),
    this.quality = const Value.absent(),
    this.season = const Value.absent(),
    this.episode = const Value.absent(),
    this.fileStatus = const Value.absent(),
    this.matchStatus = const Value.absent(),
    this.matchConfidence = const Value.absent(),
    this.isManualMatch = const Value.absent(),
    this.normalizedTitle = const Value.absent(),
    this.parsedYear = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  MediaFilesCompanion.insert({
    this.id = const Value.absent(),
    this.titleId = const Value.absent(),
    this.sourceId = const Value.absent(),
    required String filePath,
    required String fileName,
    this.relativePath = const Value.absent(),
    this.extension = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.resolution = const Value.absent(),
    this.quality = const Value.absent(),
    this.season = const Value.absent(),
    this.episode = const Value.absent(),
    this.fileStatus = const Value.absent(),
    this.matchStatus = const Value.absent(),
    this.matchConfidence = const Value.absent(),
    this.isManualMatch = const Value.absent(),
    this.normalizedTitle = const Value.absent(),
    this.parsedYear = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : filePath = Value(filePath),
       fileName = Value(fileName);
  static Insertable<DbMediaFile> custom({
    Expression<int>? id,
    Expression<int>? titleId,
    Expression<int>? sourceId,
    Expression<String>? filePath,
    Expression<String>? fileName,
    Expression<String>? relativePath,
    Expression<String>? extension,
    Expression<int>? sizeBytes,
    Expression<DateTime>? modifiedAt,
    Expression<int>? durationMs,
    Expression<String>? resolution,
    Expression<String>? quality,
    Expression<int>? season,
    Expression<int>? episode,
    Expression<String>? fileStatus,
    Expression<String>? matchStatus,
    Expression<double>? matchConfidence,
    Expression<bool>? isManualMatch,
    Expression<String>? normalizedTitle,
    Expression<int>? parsedYear,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (titleId != null) 'title_id': titleId,
      if (sourceId != null) 'source_id': sourceId,
      if (filePath != null) 'file_path': filePath,
      if (fileName != null) 'file_name': fileName,
      if (relativePath != null) 'relative_path': relativePath,
      if (extension != null) 'extension': extension,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (durationMs != null) 'duration_ms': durationMs,
      if (resolution != null) 'resolution': resolution,
      if (quality != null) 'quality': quality,
      if (season != null) 'season': season,
      if (episode != null) 'episode': episode,
      if (fileStatus != null) 'file_status': fileStatus,
      if (matchStatus != null) 'match_status': matchStatus,
      if (matchConfidence != null) 'match_confidence': matchConfidence,
      if (isManualMatch != null) 'is_manual_match': isManualMatch,
      if (normalizedTitle != null) 'normalized_title': normalizedTitle,
      if (parsedYear != null) 'parsed_year': parsedYear,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  MediaFilesCompanion copyWith({
    Value<int>? id,
    Value<int?>? titleId,
    Value<int?>? sourceId,
    Value<String>? filePath,
    Value<String>? fileName,
    Value<String?>? relativePath,
    Value<String?>? extension,
    Value<int>? sizeBytes,
    Value<DateTime?>? modifiedAt,
    Value<int?>? durationMs,
    Value<String?>? resolution,
    Value<String?>? quality,
    Value<int?>? season,
    Value<int?>? episode,
    Value<String>? fileStatus,
    Value<String>? matchStatus,
    Value<double>? matchConfidence,
    Value<bool>? isManualMatch,
    Value<String?>? normalizedTitle,
    Value<int?>? parsedYear,
    Value<DateTime>? createdAt,
  }) {
    return MediaFilesCompanion(
      id: id ?? this.id,
      titleId: titleId ?? this.titleId,
      sourceId: sourceId ?? this.sourceId,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      relativePath: relativePath ?? this.relativePath,
      extension: extension ?? this.extension,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      durationMs: durationMs ?? this.durationMs,
      resolution: resolution ?? this.resolution,
      quality: quality ?? this.quality,
      season: season ?? this.season,
      episode: episode ?? this.episode,
      fileStatus: fileStatus ?? this.fileStatus,
      matchStatus: matchStatus ?? this.matchStatus,
      matchConfidence: matchConfidence ?? this.matchConfidence,
      isManualMatch: isManualMatch ?? this.isManualMatch,
      normalizedTitle: normalizedTitle ?? this.normalizedTitle,
      parsedYear: parsedYear ?? this.parsedYear,
      createdAt: createdAt ?? this.createdAt,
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
      map['source_id'] = Variable<int>(sourceId.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (extension.present) {
      map['extension'] = Variable<String>(extension.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<DateTime>(modifiedAt.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (resolution.present) {
      map['resolution'] = Variable<String>(resolution.value);
    }
    if (quality.present) {
      map['quality'] = Variable<String>(quality.value);
    }
    if (season.present) {
      map['season'] = Variable<int>(season.value);
    }
    if (episode.present) {
      map['episode'] = Variable<int>(episode.value);
    }
    if (fileStatus.present) {
      map['file_status'] = Variable<String>(fileStatus.value);
    }
    if (matchStatus.present) {
      map['match_status'] = Variable<String>(matchStatus.value);
    }
    if (matchConfidence.present) {
      map['match_confidence'] = Variable<double>(matchConfidence.value);
    }
    if (isManualMatch.present) {
      map['is_manual_match'] = Variable<bool>(isManualMatch.value);
    }
    if (normalizedTitle.present) {
      map['normalized_title'] = Variable<String>(normalizedTitle.value);
    }
    if (parsedYear.present) {
      map['parsed_year'] = Variable<int>(parsedYear.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaFilesCompanion(')
          ..write('id: $id, ')
          ..write('titleId: $titleId, ')
          ..write('sourceId: $sourceId, ')
          ..write('filePath: $filePath, ')
          ..write('fileName: $fileName, ')
          ..write('relativePath: $relativePath, ')
          ..write('extension: $extension, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('durationMs: $durationMs, ')
          ..write('resolution: $resolution, ')
          ..write('quality: $quality, ')
          ..write('season: $season, ')
          ..write('episode: $episode, ')
          ..write('fileStatus: $fileStatus, ')
          ..write('matchStatus: $matchStatus, ')
          ..write('matchConfidence: $matchConfidence, ')
          ..write('isManualMatch: $isManualMatch, ')
          ..write('normalizedTitle: $normalizedTitle, ')
          ..write('parsedYear: $parsedYear, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $PlaybackProgressRowsTable extends PlaybackProgressRows
    with TableInfo<$PlaybackProgressRowsTable, DbPlaybackProgress> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlaybackProgressRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _mediaFileIdMeta = const VerificationMeta(
    'mediaFileId',
  );
  @override
  late final GeneratedColumn<int> mediaFileId = GeneratedColumn<int>(
    'media_file_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _positionMsMeta = const VerificationMeta(
    'positionMs',
  );
  @override
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>(
    'position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    profileId,
    mediaFileId,
    positionMs,
    durationMs,
    completed,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'playback_progress_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbPlaybackProgress> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    }
    if (data.containsKey('media_file_id')) {
      context.handle(
        _mediaFileIdMeta,
        mediaFileId.isAcceptableOrUnknown(
          data['media_file_id']!,
          _mediaFileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mediaFileIdMeta);
    }
    if (data.containsKey('position_ms')) {
      context.handle(
        _positionMsMeta,
        positionMs.isAcceptableOrUnknown(data['position_ms']!, _positionMsMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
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
  Set<GeneratedColumn> get $primaryKey => {profileId, mediaFileId};
  @override
  DbPlaybackProgress map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbPlaybackProgress(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      mediaFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_file_id'],
      )!,
      positionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PlaybackProgressRowsTable createAlias(String alias) {
    return $PlaybackProgressRowsTable(attachedDatabase, alias);
  }
}

class DbPlaybackProgress extends DataClass
    implements Insertable<DbPlaybackProgress> {
  final int profileId;
  final int mediaFileId;
  final int positionMs;
  final int durationMs;
  final bool completed;
  final DateTime updatedAt;
  const DbPlaybackProgress({
    required this.profileId,
    required this.mediaFileId,
    required this.positionMs,
    required this.durationMs,
    required this.completed,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['media_file_id'] = Variable<int>(mediaFileId);
    map['position_ms'] = Variable<int>(positionMs);
    map['duration_ms'] = Variable<int>(durationMs);
    map['completed'] = Variable<bool>(completed);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PlaybackProgressRowsCompanion toCompanion(bool nullToAbsent) {
    return PlaybackProgressRowsCompanion(
      profileId: Value(profileId),
      mediaFileId: Value(mediaFileId),
      positionMs: Value(positionMs),
      durationMs: Value(durationMs),
      completed: Value(completed),
      updatedAt: Value(updatedAt),
    );
  }

  factory DbPlaybackProgress.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbPlaybackProgress(
      profileId: serializer.fromJson<int>(json['profileId']),
      mediaFileId: serializer.fromJson<int>(json['mediaFileId']),
      positionMs: serializer.fromJson<int>(json['positionMs']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      completed: serializer.fromJson<bool>(json['completed']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'mediaFileId': serializer.toJson<int>(mediaFileId),
      'positionMs': serializer.toJson<int>(positionMs),
      'durationMs': serializer.toJson<int>(durationMs),
      'completed': serializer.toJson<bool>(completed),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DbPlaybackProgress copyWith({
    int? profileId,
    int? mediaFileId,
    int? positionMs,
    int? durationMs,
    bool? completed,
    DateTime? updatedAt,
  }) => DbPlaybackProgress(
    profileId: profileId ?? this.profileId,
    mediaFileId: mediaFileId ?? this.mediaFileId,
    positionMs: positionMs ?? this.positionMs,
    durationMs: durationMs ?? this.durationMs,
    completed: completed ?? this.completed,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DbPlaybackProgress copyWithCompanion(PlaybackProgressRowsCompanion data) {
    return DbPlaybackProgress(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      mediaFileId: data.mediaFileId.present
          ? data.mediaFileId.value
          : this.mediaFileId,
      positionMs: data.positionMs.present
          ? data.positionMs.value
          : this.positionMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      completed: data.completed.present ? data.completed.value : this.completed,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbPlaybackProgress(')
          ..write('profileId: $profileId, ')
          ..write('mediaFileId: $mediaFileId, ')
          ..write('positionMs: $positionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('completed: $completed, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    profileId,
    mediaFileId,
    positionMs,
    durationMs,
    completed,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbPlaybackProgress &&
          other.profileId == this.profileId &&
          other.mediaFileId == this.mediaFileId &&
          other.positionMs == this.positionMs &&
          other.durationMs == this.durationMs &&
          other.completed == this.completed &&
          other.updatedAt == this.updatedAt);
}

class PlaybackProgressRowsCompanion
    extends UpdateCompanion<DbPlaybackProgress> {
  final Value<int> profileId;
  final Value<int> mediaFileId;
  final Value<int> positionMs;
  final Value<int> durationMs;
  final Value<bool> completed;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const PlaybackProgressRowsCompanion({
    this.profileId = const Value.absent(),
    this.mediaFileId = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.completed = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlaybackProgressRowsCompanion.insert({
    this.profileId = const Value.absent(),
    required int mediaFileId,
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.completed = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mediaFileId = Value(mediaFileId);
  static Insertable<DbPlaybackProgress> custom({
    Expression<int>? profileId,
    Expression<int>? mediaFileId,
    Expression<int>? positionMs,
    Expression<int>? durationMs,
    Expression<bool>? completed,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (mediaFileId != null) 'media_file_id': mediaFileId,
      if (positionMs != null) 'position_ms': positionMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (completed != null) 'completed': completed,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlaybackProgressRowsCompanion copyWith({
    Value<int>? profileId,
    Value<int>? mediaFileId,
    Value<int>? positionMs,
    Value<int>? durationMs,
    Value<bool>? completed,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return PlaybackProgressRowsCompanion(
      profileId: profileId ?? this.profileId,
      mediaFileId: mediaFileId ?? this.mediaFileId,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      completed: completed ?? this.completed,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (mediaFileId.present) {
      map['media_file_id'] = Variable<int>(mediaFileId.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlaybackProgressRowsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('mediaFileId: $mediaFileId, ')
          ..write('positionMs: $positionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('completed: $completed, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WatchHistoryRowsTable extends WatchHistoryRows
    with TableInfo<$WatchHistoryRowsTable, DbWatchHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchHistoryRowsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _mediaFileIdMeta = const VerificationMeta(
    'mediaFileId',
  );
  @override
  late final GeneratedColumn<int> mediaFileId = GeneratedColumn<int>(
    'media_file_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleIdMeta = const VerificationMeta(
    'titleId',
  );
  @override
  late final GeneratedColumn<int> titleId = GeneratedColumn<int>(
    'title_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tmdbIdMeta = const VerificationMeta('tmdbId');
  @override
  late final GeneratedColumn<int> tmdbId = GeneratedColumn<int>(
    'tmdb_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _displayTitleMeta = const VerificationMeta(
    'displayTitle',
  );
  @override
  late final GeneratedColumn<String> displayTitle = GeneratedColumn<String>(
    'display_title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seasonMeta = const VerificationMeta('season');
  @override
  late final GeneratedColumn<int> season = GeneratedColumn<int>(
    'season',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeMeta = const VerificationMeta(
    'episode',
  );
  @override
  late final GeneratedColumn<int> episode = GeneratedColumn<int>(
    'episode',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMsMeta = const VerificationMeta(
    'positionMs',
  );
  @override
  late final GeneratedColumn<int> positionMs = GeneratedColumn<int>(
    'position_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _watchedAtMeta = const VerificationMeta(
    'watchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> watchedAt = GeneratedColumn<DateTime>(
    'watched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    mediaFileId,
    titleId,
    tmdbId,
    mediaType,
    displayTitle,
    season,
    episode,
    positionMs,
    durationMs,
    completed,
    watchedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watch_history_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbWatchHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    }
    if (data.containsKey('media_file_id')) {
      context.handle(
        _mediaFileIdMeta,
        mediaFileId.isAcceptableOrUnknown(
          data['media_file_id']!,
          _mediaFileIdMeta,
        ),
      );
    }
    if (data.containsKey('title_id')) {
      context.handle(
        _titleIdMeta,
        titleId.isAcceptableOrUnknown(data['title_id']!, _titleIdMeta),
      );
    }
    if (data.containsKey('tmdb_id')) {
      context.handle(
        _tmdbIdMeta,
        tmdbId.isAcceptableOrUnknown(data['tmdb_id']!, _tmdbIdMeta),
      );
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    }
    if (data.containsKey('display_title')) {
      context.handle(
        _displayTitleMeta,
        displayTitle.isAcceptableOrUnknown(
          data['display_title']!,
          _displayTitleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayTitleMeta);
    }
    if (data.containsKey('season')) {
      context.handle(
        _seasonMeta,
        season.isAcceptableOrUnknown(data['season']!, _seasonMeta),
      );
    }
    if (data.containsKey('episode')) {
      context.handle(
        _episodeMeta,
        episode.isAcceptableOrUnknown(data['episode']!, _episodeMeta),
      );
    }
    if (data.containsKey('position_ms')) {
      context.handle(
        _positionMsMeta,
        positionMs.isAcceptableOrUnknown(data['position_ms']!, _positionMsMeta),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('completed')) {
      context.handle(
        _completedMeta,
        completed.isAcceptableOrUnknown(data['completed']!, _completedMeta),
      );
    }
    if (data.containsKey('watched_at')) {
      context.handle(
        _watchedAtMeta,
        watchedAt.isAcceptableOrUnknown(data['watched_at']!, _watchedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbWatchHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbWatchHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      mediaFileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}media_file_id'],
      ),
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      ),
      tmdbId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tmdb_id'],
      ),
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      ),
      displayTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_title'],
      )!,
      season: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season'],
      ),
      episode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode'],
      ),
      positionMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position_ms'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      completed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}completed'],
      )!,
      watchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}watched_at'],
      )!,
    );
  }

  @override
  $WatchHistoryRowsTable createAlias(String alias) {
    return $WatchHistoryRowsTable(attachedDatabase, alias);
  }
}

class DbWatchHistoryRow extends DataClass
    implements Insertable<DbWatchHistoryRow> {
  final int id;
  final int profileId;
  final int? mediaFileId;
  final int? titleId;
  final int? tmdbId;
  final String? mediaType;
  final String displayTitle;
  final int? season;
  final int? episode;
  final int positionMs;
  final int durationMs;
  final bool completed;
  final DateTime watchedAt;
  const DbWatchHistoryRow({
    required this.id,
    required this.profileId,
    this.mediaFileId,
    this.titleId,
    this.tmdbId,
    this.mediaType,
    required this.displayTitle,
    this.season,
    this.episode,
    required this.positionMs,
    required this.durationMs,
    required this.completed,
    required this.watchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    if (!nullToAbsent || mediaFileId != null) {
      map['media_file_id'] = Variable<int>(mediaFileId);
    }
    if (!nullToAbsent || titleId != null) {
      map['title_id'] = Variable<int>(titleId);
    }
    if (!nullToAbsent || tmdbId != null) {
      map['tmdb_id'] = Variable<int>(tmdbId);
    }
    if (!nullToAbsent || mediaType != null) {
      map['media_type'] = Variable<String>(mediaType);
    }
    map['display_title'] = Variable<String>(displayTitle);
    if (!nullToAbsent || season != null) {
      map['season'] = Variable<int>(season);
    }
    if (!nullToAbsent || episode != null) {
      map['episode'] = Variable<int>(episode);
    }
    map['position_ms'] = Variable<int>(positionMs);
    map['duration_ms'] = Variable<int>(durationMs);
    map['completed'] = Variable<bool>(completed);
    map['watched_at'] = Variable<DateTime>(watchedAt);
    return map;
  }

  WatchHistoryRowsCompanion toCompanion(bool nullToAbsent) {
    return WatchHistoryRowsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      mediaFileId: mediaFileId == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaFileId),
      titleId: titleId == null && nullToAbsent
          ? const Value.absent()
          : Value(titleId),
      tmdbId: tmdbId == null && nullToAbsent
          ? const Value.absent()
          : Value(tmdbId),
      mediaType: mediaType == null && nullToAbsent
          ? const Value.absent()
          : Value(mediaType),
      displayTitle: Value(displayTitle),
      season: season == null && nullToAbsent
          ? const Value.absent()
          : Value(season),
      episode: episode == null && nullToAbsent
          ? const Value.absent()
          : Value(episode),
      positionMs: Value(positionMs),
      durationMs: Value(durationMs),
      completed: Value(completed),
      watchedAt: Value(watchedAt),
    );
  }

  factory DbWatchHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbWatchHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      mediaFileId: serializer.fromJson<int?>(json['mediaFileId']),
      titleId: serializer.fromJson<int?>(json['titleId']),
      tmdbId: serializer.fromJson<int?>(json['tmdbId']),
      mediaType: serializer.fromJson<String?>(json['mediaType']),
      displayTitle: serializer.fromJson<String>(json['displayTitle']),
      season: serializer.fromJson<int?>(json['season']),
      episode: serializer.fromJson<int?>(json['episode']),
      positionMs: serializer.fromJson<int>(json['positionMs']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      completed: serializer.fromJson<bool>(json['completed']),
      watchedAt: serializer.fromJson<DateTime>(json['watchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'mediaFileId': serializer.toJson<int?>(mediaFileId),
      'titleId': serializer.toJson<int?>(titleId),
      'tmdbId': serializer.toJson<int?>(tmdbId),
      'mediaType': serializer.toJson<String?>(mediaType),
      'displayTitle': serializer.toJson<String>(displayTitle),
      'season': serializer.toJson<int?>(season),
      'episode': serializer.toJson<int?>(episode),
      'positionMs': serializer.toJson<int>(positionMs),
      'durationMs': serializer.toJson<int>(durationMs),
      'completed': serializer.toJson<bool>(completed),
      'watchedAt': serializer.toJson<DateTime>(watchedAt),
    };
  }

  DbWatchHistoryRow copyWith({
    int? id,
    int? profileId,
    Value<int?> mediaFileId = const Value.absent(),
    Value<int?> titleId = const Value.absent(),
    Value<int?> tmdbId = const Value.absent(),
    Value<String?> mediaType = const Value.absent(),
    String? displayTitle,
    Value<int?> season = const Value.absent(),
    Value<int?> episode = const Value.absent(),
    int? positionMs,
    int? durationMs,
    bool? completed,
    DateTime? watchedAt,
  }) => DbWatchHistoryRow(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    mediaFileId: mediaFileId.present ? mediaFileId.value : this.mediaFileId,
    titleId: titleId.present ? titleId.value : this.titleId,
    tmdbId: tmdbId.present ? tmdbId.value : this.tmdbId,
    mediaType: mediaType.present ? mediaType.value : this.mediaType,
    displayTitle: displayTitle ?? this.displayTitle,
    season: season.present ? season.value : this.season,
    episode: episode.present ? episode.value : this.episode,
    positionMs: positionMs ?? this.positionMs,
    durationMs: durationMs ?? this.durationMs,
    completed: completed ?? this.completed,
    watchedAt: watchedAt ?? this.watchedAt,
  );
  DbWatchHistoryRow copyWithCompanion(WatchHistoryRowsCompanion data) {
    return DbWatchHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      mediaFileId: data.mediaFileId.present
          ? data.mediaFileId.value
          : this.mediaFileId,
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      tmdbId: data.tmdbId.present ? data.tmdbId.value : this.tmdbId,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      displayTitle: data.displayTitle.present
          ? data.displayTitle.value
          : this.displayTitle,
      season: data.season.present ? data.season.value : this.season,
      episode: data.episode.present ? data.episode.value : this.episode,
      positionMs: data.positionMs.present
          ? data.positionMs.value
          : this.positionMs,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      completed: data.completed.present ? data.completed.value : this.completed,
      watchedAt: data.watchedAt.present ? data.watchedAt.value : this.watchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbWatchHistoryRow(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('mediaFileId: $mediaFileId, ')
          ..write('titleId: $titleId, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('mediaType: $mediaType, ')
          ..write('displayTitle: $displayTitle, ')
          ..write('season: $season, ')
          ..write('episode: $episode, ')
          ..write('positionMs: $positionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('completed: $completed, ')
          ..write('watchedAt: $watchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    mediaFileId,
    titleId,
    tmdbId,
    mediaType,
    displayTitle,
    season,
    episode,
    positionMs,
    durationMs,
    completed,
    watchedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbWatchHistoryRow &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.mediaFileId == this.mediaFileId &&
          other.titleId == this.titleId &&
          other.tmdbId == this.tmdbId &&
          other.mediaType == this.mediaType &&
          other.displayTitle == this.displayTitle &&
          other.season == this.season &&
          other.episode == this.episode &&
          other.positionMs == this.positionMs &&
          other.durationMs == this.durationMs &&
          other.completed == this.completed &&
          other.watchedAt == this.watchedAt);
}

class WatchHistoryRowsCompanion extends UpdateCompanion<DbWatchHistoryRow> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<int?> mediaFileId;
  final Value<int?> titleId;
  final Value<int?> tmdbId;
  final Value<String?> mediaType;
  final Value<String> displayTitle;
  final Value<int?> season;
  final Value<int?> episode;
  final Value<int> positionMs;
  final Value<int> durationMs;
  final Value<bool> completed;
  final Value<DateTime> watchedAt;
  const WatchHistoryRowsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.mediaFileId = const Value.absent(),
    this.titleId = const Value.absent(),
    this.tmdbId = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.displayTitle = const Value.absent(),
    this.season = const Value.absent(),
    this.episode = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.completed = const Value.absent(),
    this.watchedAt = const Value.absent(),
  });
  WatchHistoryRowsCompanion.insert({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.mediaFileId = const Value.absent(),
    this.titleId = const Value.absent(),
    this.tmdbId = const Value.absent(),
    this.mediaType = const Value.absent(),
    required String displayTitle,
    this.season = const Value.absent(),
    this.episode = const Value.absent(),
    this.positionMs = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.completed = const Value.absent(),
    this.watchedAt = const Value.absent(),
  }) : displayTitle = Value(displayTitle);
  static Insertable<DbWatchHistoryRow> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<int>? mediaFileId,
    Expression<int>? titleId,
    Expression<int>? tmdbId,
    Expression<String>? mediaType,
    Expression<String>? displayTitle,
    Expression<int>? season,
    Expression<int>? episode,
    Expression<int>? positionMs,
    Expression<int>? durationMs,
    Expression<bool>? completed,
    Expression<DateTime>? watchedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (mediaFileId != null) 'media_file_id': mediaFileId,
      if (titleId != null) 'title_id': titleId,
      if (tmdbId != null) 'tmdb_id': tmdbId,
      if (mediaType != null) 'media_type': mediaType,
      if (displayTitle != null) 'display_title': displayTitle,
      if (season != null) 'season': season,
      if (episode != null) 'episode': episode,
      if (positionMs != null) 'position_ms': positionMs,
      if (durationMs != null) 'duration_ms': durationMs,
      if (completed != null) 'completed': completed,
      if (watchedAt != null) 'watched_at': watchedAt,
    });
  }

  WatchHistoryRowsCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<int?>? mediaFileId,
    Value<int?>? titleId,
    Value<int?>? tmdbId,
    Value<String?>? mediaType,
    Value<String>? displayTitle,
    Value<int?>? season,
    Value<int?>? episode,
    Value<int>? positionMs,
    Value<int>? durationMs,
    Value<bool>? completed,
    Value<DateTime>? watchedAt,
  }) {
    return WatchHistoryRowsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      mediaFileId: mediaFileId ?? this.mediaFileId,
      titleId: titleId ?? this.titleId,
      tmdbId: tmdbId ?? this.tmdbId,
      mediaType: mediaType ?? this.mediaType,
      displayTitle: displayTitle ?? this.displayTitle,
      season: season ?? this.season,
      episode: episode ?? this.episode,
      positionMs: positionMs ?? this.positionMs,
      durationMs: durationMs ?? this.durationMs,
      completed: completed ?? this.completed,
      watchedAt: watchedAt ?? this.watchedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (mediaFileId.present) {
      map['media_file_id'] = Variable<int>(mediaFileId.value);
    }
    if (titleId.present) {
      map['title_id'] = Variable<int>(titleId.value);
    }
    if (tmdbId.present) {
      map['tmdb_id'] = Variable<int>(tmdbId.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (displayTitle.present) {
      map['display_title'] = Variable<String>(displayTitle.value);
    }
    if (season.present) {
      map['season'] = Variable<int>(season.value);
    }
    if (episode.present) {
      map['episode'] = Variable<int>(episode.value);
    }
    if (positionMs.present) {
      map['position_ms'] = Variable<int>(positionMs.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (watchedAt.present) {
      map['watched_at'] = Variable<DateTime>(watchedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchHistoryRowsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('mediaFileId: $mediaFileId, ')
          ..write('titleId: $titleId, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('mediaType: $mediaType, ')
          ..write('displayTitle: $displayTitle, ')
          ..write('season: $season, ')
          ..write('episode: $episode, ')
          ..write('positionMs: $positionMs, ')
          ..write('durationMs: $durationMs, ')
          ..write('completed: $completed, ')
          ..write('watchedAt: $watchedAt')
          ..write(')'))
        .toString();
  }
}

class $PersonalRatingsTable extends PersonalRatings
    with TableInfo<$PersonalRatingsTable, DbPersonalRating> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonalRatingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _titleIdMeta = const VerificationMeta(
    'titleId',
  );
  @override
  late final GeneratedColumn<int> titleId = GeneratedColumn<int>(
    'title_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tmdbIdMeta = const VerificationMeta('tmdbId');
  @override
  late final GeneratedColumn<int> tmdbId = GeneratedColumn<int>(
    'tmdb_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratingMeta = const VerificationMeta('rating');
  @override
  late final GeneratedColumn<double> rating = GeneratedColumn<double>(
    'rating',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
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
    id,
    profileId,
    titleId,
    tmdbId,
    mediaType,
    rating,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'personal_ratings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbPersonalRating> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    }
    if (data.containsKey('title_id')) {
      context.handle(
        _titleIdMeta,
        titleId.isAcceptableOrUnknown(data['title_id']!, _titleIdMeta),
      );
    }
    if (data.containsKey('tmdb_id')) {
      context.handle(
        _tmdbIdMeta,
        tmdbId.isAcceptableOrUnknown(data['tmdb_id']!, _tmdbIdMeta),
      );
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('rating')) {
      context.handle(
        _ratingMeta,
        rating.isAcceptableOrUnknown(data['rating']!, _ratingMeta),
      );
    } else if (isInserting) {
      context.missing(_ratingMeta);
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbPersonalRating map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbPersonalRating(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      titleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}title_id'],
      ),
      tmdbId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tmdb_id'],
      ),
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      rating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rating'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PersonalRatingsTable createAlias(String alias) {
    return $PersonalRatingsTable(attachedDatabase, alias);
  }
}

class DbPersonalRating extends DataClass
    implements Insertable<DbPersonalRating> {
  final int id;
  final int profileId;
  final int? titleId;
  final int? tmdbId;
  final String mediaType;
  final double rating;
  final DateTime updatedAt;
  const DbPersonalRating({
    required this.id,
    required this.profileId,
    this.titleId,
    this.tmdbId,
    required this.mediaType,
    required this.rating,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['profile_id'] = Variable<int>(profileId);
    if (!nullToAbsent || titleId != null) {
      map['title_id'] = Variable<int>(titleId);
    }
    if (!nullToAbsent || tmdbId != null) {
      map['tmdb_id'] = Variable<int>(tmdbId);
    }
    map['media_type'] = Variable<String>(mediaType);
    map['rating'] = Variable<double>(rating);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PersonalRatingsCompanion toCompanion(bool nullToAbsent) {
    return PersonalRatingsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      titleId: titleId == null && nullToAbsent
          ? const Value.absent()
          : Value(titleId),
      tmdbId: tmdbId == null && nullToAbsent
          ? const Value.absent()
          : Value(tmdbId),
      mediaType: Value(mediaType),
      rating: Value(rating),
      updatedAt: Value(updatedAt),
    );
  }

  factory DbPersonalRating.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbPersonalRating(
      id: serializer.fromJson<int>(json['id']),
      profileId: serializer.fromJson<int>(json['profileId']),
      titleId: serializer.fromJson<int?>(json['titleId']),
      tmdbId: serializer.fromJson<int?>(json['tmdbId']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      rating: serializer.fromJson<double>(json['rating']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'profileId': serializer.toJson<int>(profileId),
      'titleId': serializer.toJson<int?>(titleId),
      'tmdbId': serializer.toJson<int?>(tmdbId),
      'mediaType': serializer.toJson<String>(mediaType),
      'rating': serializer.toJson<double>(rating),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DbPersonalRating copyWith({
    int? id,
    int? profileId,
    Value<int?> titleId = const Value.absent(),
    Value<int?> tmdbId = const Value.absent(),
    String? mediaType,
    double? rating,
    DateTime? updatedAt,
  }) => DbPersonalRating(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    titleId: titleId.present ? titleId.value : this.titleId,
    tmdbId: tmdbId.present ? tmdbId.value : this.tmdbId,
    mediaType: mediaType ?? this.mediaType,
    rating: rating ?? this.rating,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DbPersonalRating copyWithCompanion(PersonalRatingsCompanion data) {
    return DbPersonalRating(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      titleId: data.titleId.present ? data.titleId.value : this.titleId,
      tmdbId: data.tmdbId.present ? data.tmdbId.value : this.tmdbId,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      rating: data.rating.present ? data.rating.value : this.rating,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbPersonalRating(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('titleId: $titleId, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('mediaType: $mediaType, ')
          ..write('rating: $rating, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, profileId, titleId, tmdbId, mediaType, rating, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbPersonalRating &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.titleId == this.titleId &&
          other.tmdbId == this.tmdbId &&
          other.mediaType == this.mediaType &&
          other.rating == this.rating &&
          other.updatedAt == this.updatedAt);
}

class PersonalRatingsCompanion extends UpdateCompanion<DbPersonalRating> {
  final Value<int> id;
  final Value<int> profileId;
  final Value<int?> titleId;
  final Value<int?> tmdbId;
  final Value<String> mediaType;
  final Value<double> rating;
  final Value<DateTime> updatedAt;
  const PersonalRatingsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.titleId = const Value.absent(),
    this.tmdbId = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.rating = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PersonalRatingsCompanion.insert({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.titleId = const Value.absent(),
    this.tmdbId = const Value.absent(),
    required String mediaType,
    required double rating,
    this.updatedAt = const Value.absent(),
  }) : mediaType = Value(mediaType),
       rating = Value(rating);
  static Insertable<DbPersonalRating> custom({
    Expression<int>? id,
    Expression<int>? profileId,
    Expression<int>? titleId,
    Expression<int>? tmdbId,
    Expression<String>? mediaType,
    Expression<double>? rating,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (titleId != null) 'title_id': titleId,
      if (tmdbId != null) 'tmdb_id': tmdbId,
      if (mediaType != null) 'media_type': mediaType,
      if (rating != null) 'rating': rating,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PersonalRatingsCompanion copyWith({
    Value<int>? id,
    Value<int>? profileId,
    Value<int?>? titleId,
    Value<int?>? tmdbId,
    Value<String>? mediaType,
    Value<double>? rating,
    Value<DateTime>? updatedAt,
  }) {
    return PersonalRatingsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      titleId: titleId ?? this.titleId,
      tmdbId: tmdbId ?? this.tmdbId,
      mediaType: mediaType ?? this.mediaType,
      rating: rating ?? this.rating,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (titleId.present) {
      map['title_id'] = Variable<int>(titleId.value);
    }
    if (tmdbId.present) {
      map['tmdb_id'] = Variable<int>(tmdbId.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (rating.present) {
      map['rating'] = Variable<double>(rating.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonalRatingsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('titleId: $titleId, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('mediaType: $mediaType, ')
          ..write('rating: $rating, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $WatchlistRowsTable extends WatchlistRows
    with TableInfo<$WatchlistRowsTable, DbWatchlistEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchlistRowsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<int> profileId = GeneratedColumn<int>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _tmdbIdMeta = const VerificationMeta('tmdbId');
  @override
  late final GeneratedColumn<int> tmdbId = GeneratedColumn<int>(
    'tmdb_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _posterUrlMeta = const VerificationMeta(
    'posterUrl',
  );
  @override
  late final GeneratedColumn<String> posterUrl = GeneratedColumn<String>(
    'poster_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    profileId,
    tmdbId,
    mediaType,
    title,
    posterUrl,
    addedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watchlist_rows';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbWatchlistEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    }
    if (data.containsKey('tmdb_id')) {
      context.handle(
        _tmdbIdMeta,
        tmdbId.isAcceptableOrUnknown(data['tmdb_id']!, _tmdbIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tmdbIdMeta);
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('poster_url')) {
      context.handle(
        _posterUrlMeta,
        posterUrl.isAcceptableOrUnknown(data['poster_url']!, _posterUrlMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {profileId, tmdbId, mediaType};
  @override
  DbWatchlistEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbWatchlistEntry(
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}profile_id'],
      )!,
      tmdbId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tmdb_id'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      posterUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster_url'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}added_at'],
      )!,
    );
  }

  @override
  $WatchlistRowsTable createAlias(String alias) {
    return $WatchlistRowsTable(attachedDatabase, alias);
  }
}

class DbWatchlistEntry extends DataClass
    implements Insertable<DbWatchlistEntry> {
  final int profileId;
  final int tmdbId;
  final String mediaType;
  final String title;
  final String? posterUrl;
  final DateTime addedAt;
  const DbWatchlistEntry({
    required this.profileId,
    required this.tmdbId,
    required this.mediaType,
    required this.title,
    this.posterUrl,
    required this.addedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['profile_id'] = Variable<int>(profileId);
    map['tmdb_id'] = Variable<int>(tmdbId);
    map['media_type'] = Variable<String>(mediaType);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || posterUrl != null) {
      map['poster_url'] = Variable<String>(posterUrl);
    }
    map['added_at'] = Variable<DateTime>(addedAt);
    return map;
  }

  WatchlistRowsCompanion toCompanion(bool nullToAbsent) {
    return WatchlistRowsCompanion(
      profileId: Value(profileId),
      tmdbId: Value(tmdbId),
      mediaType: Value(mediaType),
      title: Value(title),
      posterUrl: posterUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(posterUrl),
      addedAt: Value(addedAt),
    );
  }

  factory DbWatchlistEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbWatchlistEntry(
      profileId: serializer.fromJson<int>(json['profileId']),
      tmdbId: serializer.fromJson<int>(json['tmdbId']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      title: serializer.fromJson<String>(json['title']),
      posterUrl: serializer.fromJson<String?>(json['posterUrl']),
      addedAt: serializer.fromJson<DateTime>(json['addedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'profileId': serializer.toJson<int>(profileId),
      'tmdbId': serializer.toJson<int>(tmdbId),
      'mediaType': serializer.toJson<String>(mediaType),
      'title': serializer.toJson<String>(title),
      'posterUrl': serializer.toJson<String?>(posterUrl),
      'addedAt': serializer.toJson<DateTime>(addedAt),
    };
  }

  DbWatchlistEntry copyWith({
    int? profileId,
    int? tmdbId,
    String? mediaType,
    String? title,
    Value<String?> posterUrl = const Value.absent(),
    DateTime? addedAt,
  }) => DbWatchlistEntry(
    profileId: profileId ?? this.profileId,
    tmdbId: tmdbId ?? this.tmdbId,
    mediaType: mediaType ?? this.mediaType,
    title: title ?? this.title,
    posterUrl: posterUrl.present ? posterUrl.value : this.posterUrl,
    addedAt: addedAt ?? this.addedAt,
  );
  DbWatchlistEntry copyWithCompanion(WatchlistRowsCompanion data) {
    return DbWatchlistEntry(
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      tmdbId: data.tmdbId.present ? data.tmdbId.value : this.tmdbId,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      title: data.title.present ? data.title.value : this.title,
      posterUrl: data.posterUrl.present ? data.posterUrl.value : this.posterUrl,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbWatchlistEntry(')
          ..write('profileId: $profileId, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('mediaType: $mediaType, ')
          ..write('title: $title, ')
          ..write('posterUrl: $posterUrl, ')
          ..write('addedAt: $addedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(profileId, tmdbId, mediaType, title, posterUrl, addedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbWatchlistEntry &&
          other.profileId == this.profileId &&
          other.tmdbId == this.tmdbId &&
          other.mediaType == this.mediaType &&
          other.title == this.title &&
          other.posterUrl == this.posterUrl &&
          other.addedAt == this.addedAt);
}

class WatchlistRowsCompanion extends UpdateCompanion<DbWatchlistEntry> {
  final Value<int> profileId;
  final Value<int> tmdbId;
  final Value<String> mediaType;
  final Value<String> title;
  final Value<String?> posterUrl;
  final Value<DateTime> addedAt;
  final Value<int> rowid;
  const WatchlistRowsCompanion({
    this.profileId = const Value.absent(),
    this.tmdbId = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.title = const Value.absent(),
    this.posterUrl = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchlistRowsCompanion.insert({
    this.profileId = const Value.absent(),
    required int tmdbId,
    required String mediaType,
    required String title,
    this.posterUrl = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tmdbId = Value(tmdbId),
       mediaType = Value(mediaType),
       title = Value(title);
  static Insertable<DbWatchlistEntry> custom({
    Expression<int>? profileId,
    Expression<int>? tmdbId,
    Expression<String>? mediaType,
    Expression<String>? title,
    Expression<String>? posterUrl,
    Expression<DateTime>? addedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (profileId != null) 'profile_id': profileId,
      if (tmdbId != null) 'tmdb_id': tmdbId,
      if (mediaType != null) 'media_type': mediaType,
      if (title != null) 'title': title,
      if (posterUrl != null) 'poster_url': posterUrl,
      if (addedAt != null) 'added_at': addedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchlistRowsCompanion copyWith({
    Value<int>? profileId,
    Value<int>? tmdbId,
    Value<String>? mediaType,
    Value<String>? title,
    Value<String?>? posterUrl,
    Value<DateTime>? addedAt,
    Value<int>? rowid,
  }) {
    return WatchlistRowsCompanion(
      profileId: profileId ?? this.profileId,
      tmdbId: tmdbId ?? this.tmdbId,
      mediaType: mediaType ?? this.mediaType,
      title: title ?? this.title,
      posterUrl: posterUrl ?? this.posterUrl,
      addedAt: addedAt ?? this.addedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (profileId.present) {
      map['profile_id'] = Variable<int>(profileId.value);
    }
    if (tmdbId.present) {
      map['tmdb_id'] = Variable<int>(tmdbId.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (posterUrl.present) {
      map['poster_url'] = Variable<String>(posterUrl.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<DateTime>(addedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchlistRowsCompanion(')
          ..write('profileId: $profileId, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('mediaType: $mediaType, ')
          ..write('title: $title, ')
          ..write('posterUrl: $posterUrl, ')
          ..write('addedAt: $addedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PendingSyncOpsTable extends PendingSyncOps
    with TableInfo<$PendingSyncOpsTable, DbSyncOp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PendingSyncOpsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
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
  List<GeneratedColumn> get $columns => [key, kind, payload, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pending_sync_ops';
  @override
  VerificationContext validateIntegrity(
    Insertable<DbSyncOp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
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
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  DbSyncOp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbSyncOp(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PendingSyncOpsTable createAlias(String alias) {
    return $PendingSyncOpsTable(attachedDatabase, alias);
  }
}

class DbSyncOp extends DataClass implements Insertable<DbSyncOp> {
  final String key;
  final String kind;
  final String payload;
  final DateTime createdAt;
  const DbSyncOp({
    required this.key,
    required this.kind,
    required this.payload,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['kind'] = Variable<String>(kind);
    map['payload'] = Variable<String>(payload);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PendingSyncOpsCompanion toCompanion(bool nullToAbsent) {
    return PendingSyncOpsCompanion(
      key: Value(key),
      kind: Value(kind),
      payload: Value(payload),
      createdAt: Value(createdAt),
    );
  }

  factory DbSyncOp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbSyncOp(
      key: serializer.fromJson<String>(json['key']),
      kind: serializer.fromJson<String>(json['kind']),
      payload: serializer.fromJson<String>(json['payload']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'kind': serializer.toJson<String>(kind),
      'payload': serializer.toJson<String>(payload),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DbSyncOp copyWith({
    String? key,
    String? kind,
    String? payload,
    DateTime? createdAt,
  }) => DbSyncOp(
    key: key ?? this.key,
    kind: kind ?? this.kind,
    payload: payload ?? this.payload,
    createdAt: createdAt ?? this.createdAt,
  );
  DbSyncOp copyWithCompanion(PendingSyncOpsCompanion data) {
    return DbSyncOp(
      key: data.key.present ? data.key.value : this.key,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbSyncOp(')
          ..write('key: $key, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, kind, payload, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbSyncOp &&
          other.key == this.key &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.createdAt == this.createdAt);
}

class PendingSyncOpsCompanion extends UpdateCompanion<DbSyncOp> {
  final Value<String> key;
  final Value<String> kind;
  final Value<String> payload;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PendingSyncOpsCompanion({
    this.key = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PendingSyncOpsCompanion.insert({
    required String key,
    required String kind,
    required String payload,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       kind = Value(kind),
       payload = Value(payload);
  static Insertable<DbSyncOp> custom({
    Expression<String>? key,
    Expression<String>? kind,
    Expression<String>? payload,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PendingSyncOpsCompanion copyWith({
    Value<String>? key,
    Value<String>? kind,
    Value<String>? payload,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PendingSyncOpsCompanion(
      key: key ?? this.key,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PendingSyncOpsCompanion(')
          ..write('key: $key, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LibraryDatabase extends GeneratedDatabase {
  _$LibraryDatabase(QueryExecutor e) : super(e);
  $LibraryDatabaseManager get managers => $LibraryDatabaseManager(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $MediaSourcesTable mediaSources = $MediaSourcesTable(this);
  late final $TitlesTable titles = $TitlesTable(this);
  late final $TvSeasonsTable tvSeasons = $TvSeasonsTable(this);
  late final $TvEpisodesTable tvEpisodes = $TvEpisodesTable(this);
  late final $MediaFilesTable mediaFiles = $MediaFilesTable(this);
  late final $PlaybackProgressRowsTable playbackProgressRows =
      $PlaybackProgressRowsTable(this);
  late final $WatchHistoryRowsTable watchHistoryRows = $WatchHistoryRowsTable(
    this,
  );
  late final $PersonalRatingsTable personalRatings = $PersonalRatingsTable(
    this,
  );
  late final $WatchlistRowsTable watchlistRows = $WatchlistRowsTable(this);
  late final $PendingSyncOpsTable pendingSyncOps = $PendingSyncOpsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    profiles,
    mediaSources,
    titles,
    tvSeasons,
    tvEpisodes,
    mediaFiles,
    playbackProgressRows,
    watchHistoryRows,
    personalRatings,
    watchlistRows,
    pendingSyncOps,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'titles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tv_seasons', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'titles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('tv_episodes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_sources',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('media_files', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  Value<int> id,
  required String name,
  Value<int> colorHex,
  Value<bool> isDefault,
  Value<DateTime> createdAt,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> colorHex,
  Value<bool> isDefault,
  Value<DateTime> createdAt,
});

class $$ProfilesTableFilterComposer
    extends Composer<_$LibraryDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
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

  ColumnFilters<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$LibraryDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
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

  ColumnOrderings<int> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProfilesTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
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

  GeneratedColumn<int> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $ProfilesTable,
          DbProfile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (
            DbProfile,
            BaseReferences<_$LibraryDatabase, $ProfilesTable, DbProfile>,
          ),
          DbProfile,
          PrefetchHooks Function()
        > {
  $$ProfilesTableTableManager(_$LibraryDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> colorHex = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                name: name,
                colorHex: colorHex,
                isDefault: isDefault,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                Value<int> colorHex = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                name: name,
                colorHex: colorHex,
                isDefault: isDefault,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, DbProfile>(table),
                  BaseReferences<_$LibraryDatabase, $ProfilesTable, DbProfile>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $ProfilesTable,
      DbProfile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (DbProfile, BaseReferences<_$LibraryDatabase, $ProfilesTable, DbProfile>),
      DbProfile,
      PrefetchHooks Function()
    >;
typedef $$MediaSourcesTableCreateCompanionBuilder =
    MediaSourcesCompanion Function({
      Value<int> id,
      required String name,
      required String rootUri,
      required String platformKind,
      Value<String?> bookmarkData,
      Value<String> status,
      Value<DateTime?> lastScannedAt,
      Value<String?> lastError,
      Value<int> fileCount,
      Value<DateTime> createdAt,
    });
typedef $$MediaSourcesTableUpdateCompanionBuilder =
    MediaSourcesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<String> rootUri,
      Value<String> platformKind,
      Value<String?> bookmarkData,
      Value<String> status,
      Value<DateTime?> lastScannedAt,
      Value<String?> lastError,
      Value<int> fileCount,
      Value<DateTime> createdAt,
    });

final class $$MediaSourcesTableReferences
    extends
        BaseReferences<_$LibraryDatabase, $MediaSourcesTable, DbMediaSource> {
  $$MediaSourcesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MediaFilesTable, List<DbMediaFile>>
  _mediaFilesRefsTable(_$LibraryDatabase db) => MultiTypedResultKey.fromTable(
    db.mediaFiles,
    aliasName: 'media_sources__id__media_files__source_id',
  );

  $$MediaFilesTableProcessedTableManager get mediaFilesRefs {
    final manager = $$MediaFilesTableTableManager(
      $_db,
      $_db.mediaFiles,
    ).filter((f) => f.sourceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mediaFilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MediaSourcesTableFilterComposer
    extends Composer<_$LibraryDatabase, $MediaSourcesTable> {
  $$MediaSourcesTableFilterComposer({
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

  ColumnFilters<String> get rootUri => $composableBuilder(
    column: $table.rootUri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platformKind => $composableBuilder(
    column: $table.platformKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bookmarkData => $composableBuilder(
    column: $table.bookmarkData,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileCount => $composableBuilder(
    column: $table.fileCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mediaFilesRefs(
    Expression<bool> Function($$MediaFilesTableFilterComposer f) f,
  ) {
    final $$MediaFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableFilterComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaSourcesTableOrderingComposer
    extends Composer<_$LibraryDatabase, $MediaSourcesTable> {
  $$MediaSourcesTableOrderingComposer({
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

  ColumnOrderings<String> get rootUri => $composableBuilder(
    column: $table.rootUri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platformKind => $composableBuilder(
    column: $table.platformKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bookmarkData => $composableBuilder(
    column: $table.bookmarkData,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileCount => $composableBuilder(
    column: $table.fileCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaSourcesTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $MediaSourcesTable> {
  $$MediaSourcesTableAnnotationComposer({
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

  GeneratedColumn<String> get rootUri =>
      $composableBuilder(column: $table.rootUri, builder: (column) => column);

  GeneratedColumn<String> get platformKind => $composableBuilder(
    column: $table.platformKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get bookmarkData => $composableBuilder(
    column: $table.bookmarkData,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get lastScannedAt => $composableBuilder(
    column: $table.lastScannedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<int> get fileCount =>
      $composableBuilder(column: $table.fileCount, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> mediaFilesRefs<T extends Object>(
    Expression<T> Function($$MediaFilesTableAnnotationComposer a) f,
  ) {
    final $$MediaFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.sourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaFiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaSourcesTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $MediaSourcesTable,
          DbMediaSource,
          $$MediaSourcesTableFilterComposer,
          $$MediaSourcesTableOrderingComposer,
          $$MediaSourcesTableAnnotationComposer,
          $$MediaSourcesTableCreateCompanionBuilder,
          $$MediaSourcesTableUpdateCompanionBuilder,
          (DbMediaSource, $$MediaSourcesTableReferences),
          DbMediaSource,
          PrefetchHooks Function({bool mediaFilesRefs})
        > {
  $$MediaSourcesTableTableManager(
    _$LibraryDatabase db,
    $MediaSourcesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> rootUri = const Value.absent(),
                Value<String> platformKind = const Value.absent(),
                Value<String?> bookmarkData = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> lastScannedAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> fileCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MediaSourcesCompanion(
                id: id,
                name: name,
                rootUri: rootUri,
                platformKind: platformKind,
                bookmarkData: bookmarkData,
                status: status,
                lastScannedAt: lastScannedAt,
                lastError: lastError,
                fileCount: fileCount,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String rootUri,
                required String platformKind,
                Value<String?> bookmarkData = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime?> lastScannedAt = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<int> fileCount = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MediaSourcesCompanion.insert(
                id: id,
                name: name,
                rootUri: rootUri,
                platformKind: platformKind,
                bookmarkData: bookmarkData,
                status: status,
                lastScannedAt: lastScannedAt,
                lastError: lastError,
                fileCount: fileCount,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaSourcesTable, DbMediaSource>(table),
                  $$MediaSourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mediaFilesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (mediaFilesRefs) db.mediaFiles],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (mediaFilesRefs)
                    await $_getPrefetchedDataByColumns<
                      DbMediaSource,
                      $MediaSourcesTable,
                      DbMediaFile,
                      $MediaFilesTable
                    >(
                      currentTable: table,
                      referencedTable: $$MediaSourcesTableReferences
                          ._mediaFilesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MediaSourcesTableReferences(
                            db,
                            table,
                            p0,
                          ).mediaFilesRefs,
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

typedef $$MediaSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $MediaSourcesTable,
      DbMediaSource,
      $$MediaSourcesTableFilterComposer,
      $$MediaSourcesTableOrderingComposer,
      $$MediaSourcesTableAnnotationComposer,
      $$MediaSourcesTableCreateCompanionBuilder,
      $$MediaSourcesTableUpdateCompanionBuilder,
      (DbMediaSource, $$MediaSourcesTableReferences),
      DbMediaSource,
      PrefetchHooks Function({bool mediaFilesRefs})
    >;
typedef $$TitlesTableCreateCompanionBuilder = TitlesCompanion Function({
  Value<int> id,
  Value<int?> tmdbId,
  required String mediaType,
  required String title,
  Value<String?> overview,
  Value<String?> posterUrl,
  Value<String?> backdropUrl,
  Value<String?> releaseDate,
  Value<double> voteAverage,
  Value<String> genres,
  Value<int> voteCount,
  Value<int?> runtimeMinutes,
  Value<int?> seasonCount,
  Value<String> castJson,
  Value<String?> status,
  Value<DateTime?> metadataUpdatedAt,
});
typedef $$TitlesTableUpdateCompanionBuilder = TitlesCompanion Function({
  Value<int> id,
  Value<int?> tmdbId,
  Value<String> mediaType,
  Value<String> title,
  Value<String?> overview,
  Value<String?> posterUrl,
  Value<String?> backdropUrl,
  Value<String?> releaseDate,
  Value<double> voteAverage,
  Value<String> genres,
  Value<int> voteCount,
  Value<int?> runtimeMinutes,
  Value<int?> seasonCount,
  Value<String> castJson,
  Value<String?> status,
  Value<DateTime?> metadataUpdatedAt,
});

final class $$TitlesTableReferences
    extends BaseReferences<_$LibraryDatabase, $TitlesTable, Title> {
  $$TitlesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TvSeasonsTable, List<DbTvSeason>>
  _tvSeasonsRefsTable(_$LibraryDatabase db) => MultiTypedResultKey.fromTable(
    db.tvSeasons,
    aliasName: 'titles__id__tv_seasons__title_id',
  );

  $$TvSeasonsTableProcessedTableManager get tvSeasonsRefs {
    final manager = $$TvSeasonsTableTableManager(
      $_db,
      $_db.tvSeasons,
    ).filter((f) => f.titleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tvSeasonsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TvEpisodesTable, List<DbTvEpisode>>
  _tvEpisodesRefsTable(_$LibraryDatabase db) => MultiTypedResultKey.fromTable(
    db.tvEpisodes,
    aliasName: 'titles__id__tv_episodes__title_id',
  );

  $$TvEpisodesTableProcessedTableManager get tvEpisodesRefs {
    final manager = $$TvEpisodesTableTableManager(
      $_db,
      $_db.tvEpisodes,
    ).filter((f) => f.titleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tvEpisodesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MediaFilesTable, List<DbMediaFile>>
  _mediaFilesRefsTable(_$LibraryDatabase db) => MultiTypedResultKey.fromTable(
    db.mediaFiles,
    aliasName: 'titles__id__media_files__title_id',
  );

  $$MediaFilesTableProcessedTableManager get mediaFilesRefs {
    final manager = $$MediaFilesTableTableManager(
      $_db,
      $_db.mediaFiles,
    ).filter((f) => f.titleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_mediaFilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TitlesTableFilterComposer
    extends Composer<_$LibraryDatabase, $TitlesTable> {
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

  ColumnFilters<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posterUrl => $composableBuilder(
    column: $table.posterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backdropUrl => $composableBuilder(
    column: $table.backdropUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get releaseDate => $composableBuilder(
    column: $table.releaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get voteAverage => $composableBuilder(
    column: $table.voteAverage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get voteCount => $composableBuilder(
    column: $table.voteCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get runtimeMinutes => $composableBuilder(
    column: $table.runtimeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seasonCount => $composableBuilder(
    column: $table.seasonCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get castJson => $composableBuilder(
    column: $table.castJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get metadataUpdatedAt => $composableBuilder(
    column: $table.metadataUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tvSeasonsRefs(
    Expression<bool> Function($$TvSeasonsTableFilterComposer f) f,
  ) {
    final $$TvSeasonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tvSeasons,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TvSeasonsTableFilterComposer(
            $db: $db,
            $table: $db.tvSeasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tvEpisodesRefs(
    Expression<bool> Function($$TvEpisodesTableFilterComposer f) f,
  ) {
    final $$TvEpisodesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tvEpisodes,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TvEpisodesTableFilterComposer(
            $db: $db,
            $table: $db.tvEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> mediaFilesRefs(
    Expression<bool> Function($$MediaFilesTableFilterComposer f) f,
  ) {
    final $$MediaFilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableFilterComposer(
            $db: $db,
            $table: $db.mediaFiles,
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
    extends Composer<_$LibraryDatabase, $TitlesTable> {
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

  ColumnOrderings<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posterUrl => $composableBuilder(
    column: $table.posterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backdropUrl => $composableBuilder(
    column: $table.backdropUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get releaseDate => $composableBuilder(
    column: $table.releaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get voteAverage => $composableBuilder(
    column: $table.voteAverage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genres => $composableBuilder(
    column: $table.genres,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get voteCount => $composableBuilder(
    column: $table.voteCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get runtimeMinutes => $composableBuilder(
    column: $table.runtimeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seasonCount => $composableBuilder(
    column: $table.seasonCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get castJson => $composableBuilder(
    column: $table.castJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get metadataUpdatedAt => $composableBuilder(
    column: $table.metadataUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TitlesTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $TitlesTable> {
  $$TitlesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get tmdbId =>
      $composableBuilder(column: $table.tmdbId, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get overview =>
      $composableBuilder(column: $table.overview, builder: (column) => column);

  GeneratedColumn<String> get posterUrl =>
      $composableBuilder(column: $table.posterUrl, builder: (column) => column);

  GeneratedColumn<String> get backdropUrl => $composableBuilder(
    column: $table.backdropUrl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get releaseDate => $composableBuilder(
    column: $table.releaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get voteAverage => $composableBuilder(
    column: $table.voteAverage,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genres =>
      $composableBuilder(column: $table.genres, builder: (column) => column);

  GeneratedColumn<int> get voteCount =>
      $composableBuilder(column: $table.voteCount, builder: (column) => column);

  GeneratedColumn<int> get runtimeMinutes => $composableBuilder(
    column: $table.runtimeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seasonCount => $composableBuilder(
    column: $table.seasonCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get castJson =>
      $composableBuilder(column: $table.castJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get metadataUpdatedAt => $composableBuilder(
    column: $table.metadataUpdatedAt,
    builder: (column) => column,
  );

  Expression<T> tvSeasonsRefs<T extends Object>(
    Expression<T> Function($$TvSeasonsTableAnnotationComposer a) f,
  ) {
    final $$TvSeasonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tvSeasons,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TvSeasonsTableAnnotationComposer(
            $db: $db,
            $table: $db.tvSeasons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tvEpisodesRefs<T extends Object>(
    Expression<T> Function($$TvEpisodesTableAnnotationComposer a) f,
  ) {
    final $$TvEpisodesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tvEpisodes,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TvEpisodesTableAnnotationComposer(
            $db: $db,
            $table: $db.tvEpisodes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> mediaFilesRefs<T extends Object>(
    Expression<T> Function($$MediaFilesTableAnnotationComposer a) f,
  ) {
    final $$MediaFilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mediaFiles,
      getReferencedColumn: (t) => t.titleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaFilesTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaFiles,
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
          _$LibraryDatabase,
          $TitlesTable,
          Title,
          $$TitlesTableFilterComposer,
          $$TitlesTableOrderingComposer,
          $$TitlesTableAnnotationComposer,
          $$TitlesTableCreateCompanionBuilder,
          $$TitlesTableUpdateCompanionBuilder,
          (Title, $$TitlesTableReferences),
          Title,
          PrefetchHooks Function({
            bool tvSeasonsRefs,
            bool tvEpisodesRefs,
            bool mediaFilesRefs,
          })
        > {
  $$TitlesTableTableManager(_$LibraryDatabase db, $TitlesTable table)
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
                Value<int?> tmdbId = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> overview = const Value.absent(),
                Value<String?> posterUrl = const Value.absent(),
                Value<String?> backdropUrl = const Value.absent(),
                Value<String?> releaseDate = const Value.absent(),
                Value<double> voteAverage = const Value.absent(),
                Value<String> genres = const Value.absent(),
                Value<int> voteCount = const Value.absent(),
                Value<int?> runtimeMinutes = const Value.absent(),
                Value<int?> seasonCount = const Value.absent(),
                Value<String> castJson = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<DateTime?> metadataUpdatedAt = const Value.absent(),
              }) => TitlesCompanion(
                id: id,
                tmdbId: tmdbId,
                mediaType: mediaType,
                title: title,
                overview: overview,
                posterUrl: posterUrl,
                backdropUrl: backdropUrl,
                releaseDate: releaseDate,
                voteAverage: voteAverage,
                genres: genres,
                voteCount: voteCount,
                runtimeMinutes: runtimeMinutes,
                seasonCount: seasonCount,
                castJson: castJson,
                status: status,
                metadataUpdatedAt: metadataUpdatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> tmdbId = const Value.absent(),
                required String mediaType,
                required String title,
                Value<String?> overview = const Value.absent(),
                Value<String?> posterUrl = const Value.absent(),
                Value<String?> backdropUrl = const Value.absent(),
                Value<String?> releaseDate = const Value.absent(),
                Value<double> voteAverage = const Value.absent(),
                Value<String> genres = const Value.absent(),
                Value<int> voteCount = const Value.absent(),
                Value<int?> runtimeMinutes = const Value.absent(),
                Value<int?> seasonCount = const Value.absent(),
                Value<String> castJson = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<DateTime?> metadataUpdatedAt = const Value.absent(),
              }) => TitlesCompanion.insert(
                id: id,
                tmdbId: tmdbId,
                mediaType: mediaType,
                title: title,
                overview: overview,
                posterUrl: posterUrl,
                backdropUrl: backdropUrl,
                releaseDate: releaseDate,
                voteAverage: voteAverage,
                genres: genres,
                voteCount: voteCount,
                runtimeMinutes: runtimeMinutes,
                seasonCount: seasonCount,
                castJson: castJson,
                status: status,
                metadataUpdatedAt: metadataUpdatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TitlesTable, Title>(table),
                  $$TitlesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                tvSeasonsRefs = false,
                tvEpisodesRefs = false,
                mediaFilesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (tvSeasonsRefs) db.tvSeasons,
                    if (tvEpisodesRefs) db.tvEpisodes,
                    if (mediaFilesRefs) db.mediaFiles,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (tvSeasonsRefs)
                        await $_getPrefetchedDataByColumns<
                          Title,
                          $TitlesTable,
                          DbTvSeason,
                          $TvSeasonsTable
                        >(
                          currentTable: table,
                          referencedTable: $$TitlesTableReferences
                              ._tvSeasonsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TitlesTableReferences(
                                db,
                                table,
                                p0,
                              ).tvSeasonsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'title_id',
                          typedResults: items,
                        ),
                      if (tvEpisodesRefs)
                        await $_getPrefetchedDataByColumns<
                          Title,
                          $TitlesTable,
                          DbTvEpisode,
                          $TvEpisodesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TitlesTableReferences
                              ._tvEpisodesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TitlesTableReferences(
                                db,
                                table,
                                p0,
                              ).tvEpisodesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'title_id',
                          typedResults: items,
                        ),
                      if (mediaFilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Title,
                          $TitlesTable,
                          DbMediaFile,
                          $MediaFilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$TitlesTableReferences
                              ._mediaFilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$TitlesTableReferences(
                                db,
                                table,
                                p0,
                              ).mediaFilesRefs,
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
      _$LibraryDatabase,
      $TitlesTable,
      Title,
      $$TitlesTableFilterComposer,
      $$TitlesTableOrderingComposer,
      $$TitlesTableAnnotationComposer,
      $$TitlesTableCreateCompanionBuilder,
      $$TitlesTableUpdateCompanionBuilder,
      (Title, $$TitlesTableReferences),
      Title,
      PrefetchHooks Function({
        bool tvSeasonsRefs,
        bool tvEpisodesRefs,
        bool mediaFilesRefs,
      })
    >;
typedef $$TvSeasonsTableCreateCompanionBuilder = TvSeasonsCompanion Function({
  Value<int> id,
  required int titleId,
  required int seasonNumber,
  required String name,
  Value<int> episodeCount,
  Value<String> overview,
  Value<String?> posterUrl,
  Value<String?> airDate,
  Value<DateTime> updatedAt,
});
typedef $$TvSeasonsTableUpdateCompanionBuilder = TvSeasonsCompanion Function({
  Value<int> id,
  Value<int> titleId,
  Value<int> seasonNumber,
  Value<String> name,
  Value<int> episodeCount,
  Value<String> overview,
  Value<String?> posterUrl,
  Value<String?> airDate,
  Value<DateTime> updatedAt,
});

final class $$TvSeasonsTableReferences
    extends BaseReferences<_$LibraryDatabase, $TvSeasonsTable, DbTvSeason> {
  $$TvSeasonsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TitlesTable _titleIdTable(_$LibraryDatabase db) =>
      db.titles.createAlias('tv_seasons__title_id__titles__id');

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

class $$TvSeasonsTableFilterComposer
    extends Composer<_$LibraryDatabase, $TvSeasonsTable> {
  $$TvSeasonsTableFilterComposer({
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

  ColumnFilters<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episodeCount => $composableBuilder(
    column: $table.episodeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posterUrl => $composableBuilder(
    column: $table.posterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get airDate => $composableBuilder(
    column: $table.airDate,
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
}

class $$TvSeasonsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $TvSeasonsTable> {
  $$TvSeasonsTableOrderingComposer({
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

  ColumnOrderings<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episodeCount => $composableBuilder(
    column: $table.episodeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posterUrl => $composableBuilder(
    column: $table.posterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get airDate => $composableBuilder(
    column: $table.airDate,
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
}

class $$TvSeasonsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $TvSeasonsTable> {
  $$TvSeasonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get episodeCount => $composableBuilder(
    column: $table.episodeCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get overview =>
      $composableBuilder(column: $table.overview, builder: (column) => column);

  GeneratedColumn<String> get posterUrl =>
      $composableBuilder(column: $table.posterUrl, builder: (column) => column);

  GeneratedColumn<String> get airDate =>
      $composableBuilder(column: $table.airDate, builder: (column) => column);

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
}

class $$TvSeasonsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $TvSeasonsTable,
          DbTvSeason,
          $$TvSeasonsTableFilterComposer,
          $$TvSeasonsTableOrderingComposer,
          $$TvSeasonsTableAnnotationComposer,
          $$TvSeasonsTableCreateCompanionBuilder,
          $$TvSeasonsTableUpdateCompanionBuilder,
          (DbTvSeason, $$TvSeasonsTableReferences),
          DbTvSeason,
          PrefetchHooks Function({bool titleId})
        > {
  $$TvSeasonsTableTableManager(_$LibraryDatabase db, $TvSeasonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TvSeasonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TvSeasonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TvSeasonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> titleId = const Value.absent(),
                Value<int> seasonNumber = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> episodeCount = const Value.absent(),
                Value<String> overview = const Value.absent(),
                Value<String?> posterUrl = const Value.absent(),
                Value<String?> airDate = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TvSeasonsCompanion(
                id: id,
                titleId: titleId,
                seasonNumber: seasonNumber,
                name: name,
                episodeCount: episodeCount,
                overview: overview,
                posterUrl: posterUrl,
                airDate: airDate,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int titleId,
                required int seasonNumber,
                required String name,
                Value<int> episodeCount = const Value.absent(),
                Value<String> overview = const Value.absent(),
                Value<String?> posterUrl = const Value.absent(),
                Value<String?> airDate = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TvSeasonsCompanion.insert(
                id: id,
                titleId: titleId,
                seasonNumber: seasonNumber,
                name: name,
                episodeCount: episodeCount,
                overview: overview,
                posterUrl: posterUrl,
                airDate: airDate,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TvSeasonsTable, DbTvSeason>(table),
                  $$TvSeasonsTableReferences(db, table, e),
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
                        referencedTable: $$TvSeasonsTableReferences
                            ._titleIdTable(db),
                        referencedColumn: $$TvSeasonsTableReferences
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

typedef $$TvSeasonsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $TvSeasonsTable,
      DbTvSeason,
      $$TvSeasonsTableFilterComposer,
      $$TvSeasonsTableOrderingComposer,
      $$TvSeasonsTableAnnotationComposer,
      $$TvSeasonsTableCreateCompanionBuilder,
      $$TvSeasonsTableUpdateCompanionBuilder,
      (DbTvSeason, $$TvSeasonsTableReferences),
      DbTvSeason,
      PrefetchHooks Function({bool titleId})
    >;
typedef $$TvEpisodesTableCreateCompanionBuilder = TvEpisodesCompanion Function({
  Value<int> id,
  required int titleId,
  required int seasonNumber,
  required int episodeNumber,
  required String name,
  Value<String> overview,
  Value<int?> runtimeMinutes,
  Value<String?> airDate,
  Value<String?> stillUrl,
  Value<double> voteAverage,
  Value<DateTime> updatedAt,
});
typedef $$TvEpisodesTableUpdateCompanionBuilder = TvEpisodesCompanion Function({
  Value<int> id,
  Value<int> titleId,
  Value<int> seasonNumber,
  Value<int> episodeNumber,
  Value<String> name,
  Value<String> overview,
  Value<int?> runtimeMinutes,
  Value<String?> airDate,
  Value<String?> stillUrl,
  Value<double> voteAverage,
  Value<DateTime> updatedAt,
});

final class $$TvEpisodesTableReferences
    extends BaseReferences<_$LibraryDatabase, $TvEpisodesTable, DbTvEpisode> {
  $$TvEpisodesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TitlesTable _titleIdTable(_$LibraryDatabase db) =>
      db.titles.createAlias('tv_episodes__title_id__titles__id');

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

class $$TvEpisodesTableFilterComposer
    extends Composer<_$LibraryDatabase, $TvEpisodesTable> {
  $$TvEpisodesTableFilterComposer({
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

  ColumnFilters<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get runtimeMinutes => $composableBuilder(
    column: $table.runtimeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get airDate => $composableBuilder(
    column: $table.airDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stillUrl => $composableBuilder(
    column: $table.stillUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get voteAverage => $composableBuilder(
    column: $table.voteAverage,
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
}

class $$TvEpisodesTableOrderingComposer
    extends Composer<_$LibraryDatabase, $TvEpisodesTable> {
  $$TvEpisodesTableOrderingComposer({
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

  ColumnOrderings<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get overview => $composableBuilder(
    column: $table.overview,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get runtimeMinutes => $composableBuilder(
    column: $table.runtimeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get airDate => $composableBuilder(
    column: $table.airDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stillUrl => $composableBuilder(
    column: $table.stillUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get voteAverage => $composableBuilder(
    column: $table.voteAverage,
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
}

class $$TvEpisodesTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $TvEpisodesTable> {
  $$TvEpisodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get seasonNumber => $composableBuilder(
    column: $table.seasonNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get episodeNumber => $composableBuilder(
    column: $table.episodeNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get overview =>
      $composableBuilder(column: $table.overview, builder: (column) => column);

  GeneratedColumn<int> get runtimeMinutes => $composableBuilder(
    column: $table.runtimeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get airDate =>
      $composableBuilder(column: $table.airDate, builder: (column) => column);

  GeneratedColumn<String> get stillUrl =>
      $composableBuilder(column: $table.stillUrl, builder: (column) => column);

  GeneratedColumn<double> get voteAverage => $composableBuilder(
    column: $table.voteAverage,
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
}

class $$TvEpisodesTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $TvEpisodesTable,
          DbTvEpisode,
          $$TvEpisodesTableFilterComposer,
          $$TvEpisodesTableOrderingComposer,
          $$TvEpisodesTableAnnotationComposer,
          $$TvEpisodesTableCreateCompanionBuilder,
          $$TvEpisodesTableUpdateCompanionBuilder,
          (DbTvEpisode, $$TvEpisodesTableReferences),
          DbTvEpisode,
          PrefetchHooks Function({bool titleId})
        > {
  $$TvEpisodesTableTableManager(_$LibraryDatabase db, $TvEpisodesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TvEpisodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TvEpisodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TvEpisodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> titleId = const Value.absent(),
                Value<int> seasonNumber = const Value.absent(),
                Value<int> episodeNumber = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> overview = const Value.absent(),
                Value<int?> runtimeMinutes = const Value.absent(),
                Value<String?> airDate = const Value.absent(),
                Value<String?> stillUrl = const Value.absent(),
                Value<double> voteAverage = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TvEpisodesCompanion(
                id: id,
                titleId: titleId,
                seasonNumber: seasonNumber,
                episodeNumber: episodeNumber,
                name: name,
                overview: overview,
                runtimeMinutes: runtimeMinutes,
                airDate: airDate,
                stillUrl: stillUrl,
                voteAverage: voteAverage,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int titleId,
                required int seasonNumber,
                required int episodeNumber,
                required String name,
                Value<String> overview = const Value.absent(),
                Value<int?> runtimeMinutes = const Value.absent(),
                Value<String?> airDate = const Value.absent(),
                Value<String?> stillUrl = const Value.absent(),
                Value<double> voteAverage = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => TvEpisodesCompanion.insert(
                id: id,
                titleId: titleId,
                seasonNumber: seasonNumber,
                episodeNumber: episodeNumber,
                name: name,
                overview: overview,
                runtimeMinutes: runtimeMinutes,
                airDate: airDate,
                stillUrl: stillUrl,
                voteAverage: voteAverage,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TvEpisodesTable, DbTvEpisode>(table),
                  $$TvEpisodesTableReferences(db, table, e),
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
                        referencedTable: $$TvEpisodesTableReferences
                            ._titleIdTable(db),
                        referencedColumn: $$TvEpisodesTableReferences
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

typedef $$TvEpisodesTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $TvEpisodesTable,
      DbTvEpisode,
      $$TvEpisodesTableFilterComposer,
      $$TvEpisodesTableOrderingComposer,
      $$TvEpisodesTableAnnotationComposer,
      $$TvEpisodesTableCreateCompanionBuilder,
      $$TvEpisodesTableUpdateCompanionBuilder,
      (DbTvEpisode, $$TvEpisodesTableReferences),
      DbTvEpisode,
      PrefetchHooks Function({bool titleId})
    >;
typedef $$MediaFilesTableCreateCompanionBuilder = MediaFilesCompanion Function({
  Value<int> id,
  Value<int?> titleId,
  Value<int?> sourceId,
  required String filePath,
  required String fileName,
  Value<String?> relativePath,
  Value<String?> extension,
  Value<int> sizeBytes,
  Value<DateTime?> modifiedAt,
  Value<int?> durationMs,
  Value<String?> resolution,
  Value<String?> quality,
  Value<int?> season,
  Value<int?> episode,
  Value<String> fileStatus,
  Value<String> matchStatus,
  Value<double> matchConfidence,
  Value<bool> isManualMatch,
  Value<String?> normalizedTitle,
  Value<int?> parsedYear,
  Value<DateTime> createdAt,
});
typedef $$MediaFilesTableUpdateCompanionBuilder = MediaFilesCompanion Function({
  Value<int> id,
  Value<int?> titleId,
  Value<int?> sourceId,
  Value<String> filePath,
  Value<String> fileName,
  Value<String?> relativePath,
  Value<String?> extension,
  Value<int> sizeBytes,
  Value<DateTime?> modifiedAt,
  Value<int?> durationMs,
  Value<String?> resolution,
  Value<String?> quality,
  Value<int?> season,
  Value<int?> episode,
  Value<String> fileStatus,
  Value<String> matchStatus,
  Value<double> matchConfidence,
  Value<bool> isManualMatch,
  Value<String?> normalizedTitle,
  Value<int?> parsedYear,
  Value<DateTime> createdAt,
});

final class $$MediaFilesTableReferences
    extends BaseReferences<_$LibraryDatabase, $MediaFilesTable, DbMediaFile> {
  $$MediaFilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $TitlesTable _titleIdTable(_$LibraryDatabase db) =>
      db.titles.createAlias('media_files__title_id__titles__id');

  $$TitlesTableProcessedTableManager? get titleId {
    final $_column = $_itemColumn<int>('title_id');
    if ($_column == null) return null;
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

  static $MediaSourcesTable _sourceIdTable(_$LibraryDatabase db) =>
      db.mediaSources.createAlias('media_files__source_id__media_sources__id');

  $$MediaSourcesTableProcessedTableManager? get sourceId {
    final $_column = $_itemColumn<int>('source_id');
    if ($_column == null) return null;
    final manager = $$MediaSourcesTableTableManager(
      $_db,
      $_db.mediaSources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MediaFilesTableFilterComposer
    extends Composer<_$LibraryDatabase, $MediaFilesTable> {
  $$MediaFilesTableFilterComposer({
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

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extension => $composableBuilder(
    column: $table.extension,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episode => $composableBuilder(
    column: $table.episode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileStatus => $composableBuilder(
    column: $table.fileStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchStatus => $composableBuilder(
    column: $table.matchStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get matchConfidence => $composableBuilder(
    column: $table.matchConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isManualMatch => $composableBuilder(
    column: $table.isManualMatch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get parsedYear => $composableBuilder(
    column: $table.parsedYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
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

  $$MediaSourcesTableFilterComposer get sourceId {
    final $$MediaSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.mediaSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaSourcesTableFilterComposer(
            $db: $db,
            $table: $db.mediaSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaFilesTableOrderingComposer
    extends Composer<_$LibraryDatabase, $MediaFilesTable> {
  $$MediaFilesTableOrderingComposer({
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

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extension => $composableBuilder(
    column: $table.extension,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episode => $composableBuilder(
    column: $table.episode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileStatus => $composableBuilder(
    column: $table.fileStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchStatus => $composableBuilder(
    column: $table.matchStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get matchConfidence => $composableBuilder(
    column: $table.matchConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isManualMatch => $composableBuilder(
    column: $table.isManualMatch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get parsedYear => $composableBuilder(
    column: $table.parsedYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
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

  $$MediaSourcesTableOrderingComposer get sourceId {
    final $$MediaSourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.mediaSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaSourcesTableOrderingComposer(
            $db: $db,
            $table: $db.mediaSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaFilesTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $MediaFilesTable> {
  $$MediaFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extension =>
      $composableBuilder(column: $table.extension, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resolution => $composableBuilder(
    column: $table.resolution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<int> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);

  GeneratedColumn<int> get episode =>
      $composableBuilder(column: $table.episode, builder: (column) => column);

  GeneratedColumn<String> get fileStatus => $composableBuilder(
    column: $table.fileStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get matchStatus => $composableBuilder(
    column: $table.matchStatus,
    builder: (column) => column,
  );

  GeneratedColumn<double> get matchConfidence => $composableBuilder(
    column: $table.matchConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isManualMatch => $composableBuilder(
    column: $table.isManualMatch,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedTitle => $composableBuilder(
    column: $table.normalizedTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get parsedYear => $composableBuilder(
    column: $table.parsedYear,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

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

  $$MediaSourcesTableAnnotationComposer get sourceId {
    final $$MediaSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sourceId,
      referencedTable: $db.mediaSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MediaFilesTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $MediaFilesTable,
          DbMediaFile,
          $$MediaFilesTableFilterComposer,
          $$MediaFilesTableOrderingComposer,
          $$MediaFilesTableAnnotationComposer,
          $$MediaFilesTableCreateCompanionBuilder,
          $$MediaFilesTableUpdateCompanionBuilder,
          (DbMediaFile, $$MediaFilesTableReferences),
          DbMediaFile,
          PrefetchHooks Function({bool titleId, bool sourceId})
        > {
  $$MediaFilesTableTableManager(_$LibraryDatabase db, $MediaFilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaFilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaFilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaFilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> titleId = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<String?> relativePath = const Value.absent(),
                Value<String?> extension = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime?> modifiedAt = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String?> resolution = const Value.absent(),
                Value<String?> quality = const Value.absent(),
                Value<int?> season = const Value.absent(),
                Value<int?> episode = const Value.absent(),
                Value<String> fileStatus = const Value.absent(),
                Value<String> matchStatus = const Value.absent(),
                Value<double> matchConfidence = const Value.absent(),
                Value<bool> isManualMatch = const Value.absent(),
                Value<String?> normalizedTitle = const Value.absent(),
                Value<int?> parsedYear = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MediaFilesCompanion(
                id: id,
                titleId: titleId,
                sourceId: sourceId,
                filePath: filePath,
                fileName: fileName,
                relativePath: relativePath,
                extension: extension,
                sizeBytes: sizeBytes,
                modifiedAt: modifiedAt,
                durationMs: durationMs,
                resolution: resolution,
                quality: quality,
                season: season,
                episode: episode,
                fileStatus: fileStatus,
                matchStatus: matchStatus,
                matchConfidence: matchConfidence,
                isManualMatch: isManualMatch,
                normalizedTitle: normalizedTitle,
                parsedYear: parsedYear,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> titleId = const Value.absent(),
                Value<int?> sourceId = const Value.absent(),
                required String filePath,
                required String fileName,
                Value<String?> relativePath = const Value.absent(),
                Value<String?> extension = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime?> modifiedAt = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<String?> resolution = const Value.absent(),
                Value<String?> quality = const Value.absent(),
                Value<int?> season = const Value.absent(),
                Value<int?> episode = const Value.absent(),
                Value<String> fileStatus = const Value.absent(),
                Value<String> matchStatus = const Value.absent(),
                Value<double> matchConfidence = const Value.absent(),
                Value<bool> isManualMatch = const Value.absent(),
                Value<String?> normalizedTitle = const Value.absent(),
                Value<int?> parsedYear = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => MediaFilesCompanion.insert(
                id: id,
                titleId: titleId,
                sourceId: sourceId,
                filePath: filePath,
                fileName: fileName,
                relativePath: relativePath,
                extension: extension,
                sizeBytes: sizeBytes,
                modifiedAt: modifiedAt,
                durationMs: durationMs,
                resolution: resolution,
                quality: quality,
                season: season,
                episode: episode,
                fileStatus: fileStatus,
                matchStatus: matchStatus,
                matchConfidence: matchConfidence,
                isManualMatch: isManualMatch,
                normalizedTitle: normalizedTitle,
                parsedYear: parsedYear,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaFilesTable, DbMediaFile>(table),
                  $$MediaFilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({titleId = false, sourceId = false}) {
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
                        referencedTable: $$MediaFilesTableReferences
                            ._titleIdTable(db),
                        referencedColumn: $$MediaFilesTableReferences
                            ._titleIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (sourceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.sourceId,
                        referencedTable: $$MediaFilesTableReferences
                            ._sourceIdTable(db),
                        referencedColumn: $$MediaFilesTableReferences
                            ._sourceIdTable(db)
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

typedef $$MediaFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $MediaFilesTable,
      DbMediaFile,
      $$MediaFilesTableFilterComposer,
      $$MediaFilesTableOrderingComposer,
      $$MediaFilesTableAnnotationComposer,
      $$MediaFilesTableCreateCompanionBuilder,
      $$MediaFilesTableUpdateCompanionBuilder,
      (DbMediaFile, $$MediaFilesTableReferences),
      DbMediaFile,
      PrefetchHooks Function({bool titleId, bool sourceId})
    >;
typedef $$PlaybackProgressRowsTableCreateCompanionBuilder =
    PlaybackProgressRowsCompanion Function({
      Value<int> profileId,
      required int mediaFileId,
      Value<int> positionMs,
      Value<int> durationMs,
      Value<bool> completed,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$PlaybackProgressRowsTableUpdateCompanionBuilder =
    PlaybackProgressRowsCompanion Function({
      Value<int> profileId,
      Value<int> mediaFileId,
      Value<int> positionMs,
      Value<int> durationMs,
      Value<bool> completed,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$PlaybackProgressRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $PlaybackProgressRowsTable> {
  $$PlaybackProgressRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mediaFileId => $composableBuilder(
    column: $table.mediaFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlaybackProgressRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $PlaybackProgressRowsTable> {
  $$PlaybackProgressRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mediaFileId => $composableBuilder(
    column: $table.mediaFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlaybackProgressRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $PlaybackProgressRowsTable> {
  $$PlaybackProgressRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get mediaFileId => $composableBuilder(
    column: $table.mediaFileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PlaybackProgressRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $PlaybackProgressRowsTable,
          DbPlaybackProgress,
          $$PlaybackProgressRowsTableFilterComposer,
          $$PlaybackProgressRowsTableOrderingComposer,
          $$PlaybackProgressRowsTableAnnotationComposer,
          $$PlaybackProgressRowsTableCreateCompanionBuilder,
          $$PlaybackProgressRowsTableUpdateCompanionBuilder,
          (
            DbPlaybackProgress,
            BaseReferences<
              _$LibraryDatabase,
              $PlaybackProgressRowsTable,
              DbPlaybackProgress
            >,
          ),
          DbPlaybackProgress,
          PrefetchHooks Function()
        > {
  $$PlaybackProgressRowsTableTableManager(
    _$LibraryDatabase db,
    $PlaybackProgressRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlaybackProgressRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlaybackProgressRowsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PlaybackProgressRowsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<int> mediaFileId = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybackProgressRowsCompanion(
                profileId: profileId,
                mediaFileId: mediaFileId,
                positionMs: positionMs,
                durationMs: durationMs,
                completed: completed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                required int mediaFileId,
                Value<int> positionMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlaybackProgressRowsCompanion.insert(
                profileId: profileId,
                mediaFileId: mediaFileId,
                positionMs: positionMs,
                durationMs: durationMs,
                completed: completed,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlaybackProgressRowsTable, DbPlaybackProgress>(
                    table,
                  ),
                  BaseReferences<
                    _$LibraryDatabase,
                    $PlaybackProgressRowsTable,
                    DbPlaybackProgress
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlaybackProgressRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $PlaybackProgressRowsTable,
      DbPlaybackProgress,
      $$PlaybackProgressRowsTableFilterComposer,
      $$PlaybackProgressRowsTableOrderingComposer,
      $$PlaybackProgressRowsTableAnnotationComposer,
      $$PlaybackProgressRowsTableCreateCompanionBuilder,
      $$PlaybackProgressRowsTableUpdateCompanionBuilder,
      (
        DbPlaybackProgress,
        BaseReferences<
          _$LibraryDatabase,
          $PlaybackProgressRowsTable,
          DbPlaybackProgress
        >,
      ),
      DbPlaybackProgress,
      PrefetchHooks Function()
    >;
typedef $$WatchHistoryRowsTableCreateCompanionBuilder =
    WatchHistoryRowsCompanion Function({
      Value<int> id,
      Value<int> profileId,
      Value<int?> mediaFileId,
      Value<int?> titleId,
      Value<int?> tmdbId,
      Value<String?> mediaType,
      required String displayTitle,
      Value<int?> season,
      Value<int?> episode,
      Value<int> positionMs,
      Value<int> durationMs,
      Value<bool> completed,
      Value<DateTime> watchedAt,
    });
typedef $$WatchHistoryRowsTableUpdateCompanionBuilder =
    WatchHistoryRowsCompanion Function({
      Value<int> id,
      Value<int> profileId,
      Value<int?> mediaFileId,
      Value<int?> titleId,
      Value<int?> tmdbId,
      Value<String?> mediaType,
      Value<String> displayTitle,
      Value<int?> season,
      Value<int?> episode,
      Value<int> positionMs,
      Value<int> durationMs,
      Value<bool> completed,
      Value<DateTime> watchedAt,
    });

class $$WatchHistoryRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $WatchHistoryRowsTable> {
  $$WatchHistoryRowsTableFilterComposer({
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

  ColumnFilters<int> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get mediaFileId => $composableBuilder(
    column: $table.mediaFileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get titleId => $composableBuilder(
    column: $table.titleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayTitle => $composableBuilder(
    column: $table.displayTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episode => $composableBuilder(
    column: $table.episode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get watchedAt => $composableBuilder(
    column: $table.watchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchHistoryRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $WatchHistoryRowsTable> {
  $$WatchHistoryRowsTableOrderingComposer({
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

  ColumnOrderings<int> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get mediaFileId => $composableBuilder(
    column: $table.mediaFileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get titleId => $composableBuilder(
    column: $table.titleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayTitle => $composableBuilder(
    column: $table.displayTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get season => $composableBuilder(
    column: $table.season,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episode => $composableBuilder(
    column: $table.episode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get completed => $composableBuilder(
    column: $table.completed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get watchedAt => $composableBuilder(
    column: $table.watchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchHistoryRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $WatchHistoryRowsTable> {
  $$WatchHistoryRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get mediaFileId => $composableBuilder(
    column: $table.mediaFileId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get titleId =>
      $composableBuilder(column: $table.titleId, builder: (column) => column);

  GeneratedColumn<int> get tmdbId =>
      $composableBuilder(column: $table.tmdbId, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get displayTitle => $composableBuilder(
    column: $table.displayTitle,
    builder: (column) => column,
  );

  GeneratedColumn<int> get season =>
      $composableBuilder(column: $table.season, builder: (column) => column);

  GeneratedColumn<int> get episode =>
      $composableBuilder(column: $table.episode, builder: (column) => column);

  GeneratedColumn<int> get positionMs => $composableBuilder(
    column: $table.positionMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<DateTime> get watchedAt =>
      $composableBuilder(column: $table.watchedAt, builder: (column) => column);
}

class $$WatchHistoryRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $WatchHistoryRowsTable,
          DbWatchHistoryRow,
          $$WatchHistoryRowsTableFilterComposer,
          $$WatchHistoryRowsTableOrderingComposer,
          $$WatchHistoryRowsTableAnnotationComposer,
          $$WatchHistoryRowsTableCreateCompanionBuilder,
          $$WatchHistoryRowsTableUpdateCompanionBuilder,
          (
            DbWatchHistoryRow,
            BaseReferences<
              _$LibraryDatabase,
              $WatchHistoryRowsTable,
              DbWatchHistoryRow
            >,
          ),
          DbWatchHistoryRow,
          PrefetchHooks Function()
        > {
  $$WatchHistoryRowsTableTableManager(
    _$LibraryDatabase db,
    $WatchHistoryRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchHistoryRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchHistoryRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchHistoryRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<int?> mediaFileId = const Value.absent(),
                Value<int?> titleId = const Value.absent(),
                Value<int?> tmdbId = const Value.absent(),
                Value<String?> mediaType = const Value.absent(),
                Value<String> displayTitle = const Value.absent(),
                Value<int?> season = const Value.absent(),
                Value<int?> episode = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<DateTime> watchedAt = const Value.absent(),
              }) => WatchHistoryRowsCompanion(
                id: id,
                profileId: profileId,
                mediaFileId: mediaFileId,
                titleId: titleId,
                tmdbId: tmdbId,
                mediaType: mediaType,
                displayTitle: displayTitle,
                season: season,
                episode: episode,
                positionMs: positionMs,
                durationMs: durationMs,
                completed: completed,
                watchedAt: watchedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<int?> mediaFileId = const Value.absent(),
                Value<int?> titleId = const Value.absent(),
                Value<int?> tmdbId = const Value.absent(),
                Value<String?> mediaType = const Value.absent(),
                required String displayTitle,
                Value<int?> season = const Value.absent(),
                Value<int?> episode = const Value.absent(),
                Value<int> positionMs = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<bool> completed = const Value.absent(),
                Value<DateTime> watchedAt = const Value.absent(),
              }) => WatchHistoryRowsCompanion.insert(
                id: id,
                profileId: profileId,
                mediaFileId: mediaFileId,
                titleId: titleId,
                tmdbId: tmdbId,
                mediaType: mediaType,
                displayTitle: displayTitle,
                season: season,
                episode: episode,
                positionMs: positionMs,
                durationMs: durationMs,
                completed: completed,
                watchedAt: watchedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchHistoryRowsTable, DbWatchHistoryRow>(table),
                  BaseReferences<
                    _$LibraryDatabase,
                    $WatchHistoryRowsTable,
                    DbWatchHistoryRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchHistoryRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $WatchHistoryRowsTable,
      DbWatchHistoryRow,
      $$WatchHistoryRowsTableFilterComposer,
      $$WatchHistoryRowsTableOrderingComposer,
      $$WatchHistoryRowsTableAnnotationComposer,
      $$WatchHistoryRowsTableCreateCompanionBuilder,
      $$WatchHistoryRowsTableUpdateCompanionBuilder,
      (
        DbWatchHistoryRow,
        BaseReferences<
          _$LibraryDatabase,
          $WatchHistoryRowsTable,
          DbWatchHistoryRow
        >,
      ),
      DbWatchHistoryRow,
      PrefetchHooks Function()
    >;
typedef $$PersonalRatingsTableCreateCompanionBuilder =
    PersonalRatingsCompanion Function({
      Value<int> id,
      Value<int> profileId,
      Value<int?> titleId,
      Value<int?> tmdbId,
      required String mediaType,
      required double rating,
      Value<DateTime> updatedAt,
    });
typedef $$PersonalRatingsTableUpdateCompanionBuilder =
    PersonalRatingsCompanion Function({
      Value<int> id,
      Value<int> profileId,
      Value<int?> titleId,
      Value<int?> tmdbId,
      Value<String> mediaType,
      Value<double> rating,
      Value<DateTime> updatedAt,
    });

class $$PersonalRatingsTableFilterComposer
    extends Composer<_$LibraryDatabase, $PersonalRatingsTable> {
  $$PersonalRatingsTableFilterComposer({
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

  ColumnFilters<int> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get titleId => $composableBuilder(
    column: $table.titleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonalRatingsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $PersonalRatingsTable> {
  $$PersonalRatingsTableOrderingComposer({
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

  ColumnOrderings<int> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get titleId => $composableBuilder(
    column: $table.titleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonalRatingsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $PersonalRatingsTable> {
  $$PersonalRatingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get titleId =>
      $composableBuilder(column: $table.titleId, builder: (column) => column);

  GeneratedColumn<int> get tmdbId =>
      $composableBuilder(column: $table.tmdbId, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<double> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$PersonalRatingsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $PersonalRatingsTable,
          DbPersonalRating,
          $$PersonalRatingsTableFilterComposer,
          $$PersonalRatingsTableOrderingComposer,
          $$PersonalRatingsTableAnnotationComposer,
          $$PersonalRatingsTableCreateCompanionBuilder,
          $$PersonalRatingsTableUpdateCompanionBuilder,
          (
            DbPersonalRating,
            BaseReferences<
              _$LibraryDatabase,
              $PersonalRatingsTable,
              DbPersonalRating
            >,
          ),
          DbPersonalRating,
          PrefetchHooks Function()
        > {
  $$PersonalRatingsTableTableManager(
    _$LibraryDatabase db,
    $PersonalRatingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonalRatingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonalRatingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonalRatingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<int?> titleId = const Value.absent(),
                Value<int?> tmdbId = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<double> rating = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PersonalRatingsCompanion(
                id: id,
                profileId: profileId,
                titleId: titleId,
                tmdbId: tmdbId,
                mediaType: mediaType,
                rating: rating,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> profileId = const Value.absent(),
                Value<int?> titleId = const Value.absent(),
                Value<int?> tmdbId = const Value.absent(),
                required String mediaType,
                required double rating,
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PersonalRatingsCompanion.insert(
                id: id,
                profileId: profileId,
                titleId: titleId,
                tmdbId: tmdbId,
                mediaType: mediaType,
                rating: rating,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonalRatingsTable, DbPersonalRating>(table),
                  BaseReferences<
                    _$LibraryDatabase,
                    $PersonalRatingsTable,
                    DbPersonalRating
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonalRatingsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $PersonalRatingsTable,
      DbPersonalRating,
      $$PersonalRatingsTableFilterComposer,
      $$PersonalRatingsTableOrderingComposer,
      $$PersonalRatingsTableAnnotationComposer,
      $$PersonalRatingsTableCreateCompanionBuilder,
      $$PersonalRatingsTableUpdateCompanionBuilder,
      (
        DbPersonalRating,
        BaseReferences<
          _$LibraryDatabase,
          $PersonalRatingsTable,
          DbPersonalRating
        >,
      ),
      DbPersonalRating,
      PrefetchHooks Function()
    >;
typedef $$WatchlistRowsTableCreateCompanionBuilder =
    WatchlistRowsCompanion Function({
      Value<int> profileId,
      required int tmdbId,
      required String mediaType,
      required String title,
      Value<String?> posterUrl,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });
typedef $$WatchlistRowsTableUpdateCompanionBuilder =
    WatchlistRowsCompanion Function({
      Value<int> profileId,
      Value<int> tmdbId,
      Value<String> mediaType,
      Value<String> title,
      Value<String?> posterUrl,
      Value<DateTime> addedAt,
      Value<int> rowid,
    });

class $$WatchlistRowsTableFilterComposer
    extends Composer<_$LibraryDatabase, $WatchlistRowsTable> {
  $$WatchlistRowsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posterUrl => $composableBuilder(
    column: $table.posterUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WatchlistRowsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $WatchlistRowsTable> {
  $$WatchlistRowsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posterUrl => $composableBuilder(
    column: $table.posterUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WatchlistRowsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $WatchlistRowsTable> {
  $$WatchlistRowsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<int> get tmdbId =>
      $composableBuilder(column: $table.tmdbId, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get posterUrl =>
      $composableBuilder(column: $table.posterUrl, builder: (column) => column);

  GeneratedColumn<DateTime> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);
}

class $$WatchlistRowsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $WatchlistRowsTable,
          DbWatchlistEntry,
          $$WatchlistRowsTableFilterComposer,
          $$WatchlistRowsTableOrderingComposer,
          $$WatchlistRowsTableAnnotationComposer,
          $$WatchlistRowsTableCreateCompanionBuilder,
          $$WatchlistRowsTableUpdateCompanionBuilder,
          (
            DbWatchlistEntry,
            BaseReferences<
              _$LibraryDatabase,
              $WatchlistRowsTable,
              DbWatchlistEntry
            >,
          ),
          DbWatchlistEntry,
          PrefetchHooks Function()
        > {
  $$WatchlistRowsTableTableManager(
    _$LibraryDatabase db,
    $WatchlistRowsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchlistRowsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchlistRowsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchlistRowsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                Value<int> tmdbId = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> posterUrl = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchlistRowsCompanion(
                profileId: profileId,
                tmdbId: tmdbId,
                mediaType: mediaType,
                title: title,
                posterUrl: posterUrl,
                addedAt: addedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> profileId = const Value.absent(),
                required int tmdbId,
                required String mediaType,
                required String title,
                Value<String?> posterUrl = const Value.absent(),
                Value<DateTime> addedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchlistRowsCompanion.insert(
                profileId: profileId,
                tmdbId: tmdbId,
                mediaType: mediaType,
                title: title,
                posterUrl: posterUrl,
                addedAt: addedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchlistRowsTable, DbWatchlistEntry>(table),
                  BaseReferences<
                    _$LibraryDatabase,
                    $WatchlistRowsTable,
                    DbWatchlistEntry
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WatchlistRowsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $WatchlistRowsTable,
      DbWatchlistEntry,
      $$WatchlistRowsTableFilterComposer,
      $$WatchlistRowsTableOrderingComposer,
      $$WatchlistRowsTableAnnotationComposer,
      $$WatchlistRowsTableCreateCompanionBuilder,
      $$WatchlistRowsTableUpdateCompanionBuilder,
      (
        DbWatchlistEntry,
        BaseReferences<
          _$LibraryDatabase,
          $WatchlistRowsTable,
          DbWatchlistEntry
        >,
      ),
      DbWatchlistEntry,
      PrefetchHooks Function()
    >;
typedef $$PendingSyncOpsTableCreateCompanionBuilder =
    PendingSyncOpsCompanion Function({
      required String key,
      required String kind,
      required String payload,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$PendingSyncOpsTableUpdateCompanionBuilder =
    PendingSyncOpsCompanion Function({
      Value<String> key,
      Value<String> kind,
      Value<String> payload,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PendingSyncOpsTableFilterComposer
    extends Composer<_$LibraryDatabase, $PendingSyncOpsTable> {
  $$PendingSyncOpsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PendingSyncOpsTableOrderingComposer
    extends Composer<_$LibraryDatabase, $PendingSyncOpsTable> {
  $$PendingSyncOpsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PendingSyncOpsTableAnnotationComposer
    extends Composer<_$LibraryDatabase, $PendingSyncOpsTable> {
  $$PendingSyncOpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PendingSyncOpsTableTableManager
    extends
        RootTableManager<
          _$LibraryDatabase,
          $PendingSyncOpsTable,
          DbSyncOp,
          $$PendingSyncOpsTableFilterComposer,
          $$PendingSyncOpsTableOrderingComposer,
          $$PendingSyncOpsTableAnnotationComposer,
          $$PendingSyncOpsTableCreateCompanionBuilder,
          $$PendingSyncOpsTableUpdateCompanionBuilder,
          (
            DbSyncOp,
            BaseReferences<_$LibraryDatabase, $PendingSyncOpsTable, DbSyncOp>,
          ),
          DbSyncOp,
          PrefetchHooks Function()
        > {
  $$PendingSyncOpsTableTableManager(
    _$LibraryDatabase db,
    $PendingSyncOpsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PendingSyncOpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PendingSyncOpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PendingSyncOpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingSyncOpsCompanion(
                key: key,
                kind: kind,
                payload: payload,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String kind,
                required String payload,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PendingSyncOpsCompanion.insert(
                key: key,
                kind: kind,
                payload: payload,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PendingSyncOpsTable, DbSyncOp>(table),
                  BaseReferences<
                    _$LibraryDatabase,
                    $PendingSyncOpsTable,
                    DbSyncOp
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PendingSyncOpsTableProcessedTableManager =
    ProcessedTableManager<
      _$LibraryDatabase,
      $PendingSyncOpsTable,
      DbSyncOp,
      $$PendingSyncOpsTableFilterComposer,
      $$PendingSyncOpsTableOrderingComposer,
      $$PendingSyncOpsTableAnnotationComposer,
      $$PendingSyncOpsTableCreateCompanionBuilder,
      $$PendingSyncOpsTableUpdateCompanionBuilder,
      (
        DbSyncOp,
        BaseReferences<_$LibraryDatabase, $PendingSyncOpsTable, DbSyncOp>,
      ),
      DbSyncOp,
      PrefetchHooks Function()
    >;

class $LibraryDatabaseManager {
  final _$LibraryDatabase _db;
  $LibraryDatabaseManager(this._db);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$MediaSourcesTableTableManager get mediaSources =>
      $$MediaSourcesTableTableManager(_db, _db.mediaSources);
  $$TitlesTableTableManager get titles =>
      $$TitlesTableTableManager(_db, _db.titles);
  $$TvSeasonsTableTableManager get tvSeasons =>
      $$TvSeasonsTableTableManager(_db, _db.tvSeasons);
  $$TvEpisodesTableTableManager get tvEpisodes =>
      $$TvEpisodesTableTableManager(_db, _db.tvEpisodes);
  $$MediaFilesTableTableManager get mediaFiles =>
      $$MediaFilesTableTableManager(_db, _db.mediaFiles);
  $$PlaybackProgressRowsTableTableManager get playbackProgressRows =>
      $$PlaybackProgressRowsTableTableManager(_db, _db.playbackProgressRows);
  $$WatchHistoryRowsTableTableManager get watchHistoryRows =>
      $$WatchHistoryRowsTableTableManager(_db, _db.watchHistoryRows);
  $$PersonalRatingsTableTableManager get personalRatings =>
      $$PersonalRatingsTableTableManager(_db, _db.personalRatings);
  $$WatchlistRowsTableTableManager get watchlistRows =>
      $$WatchlistRowsTableTableManager(_db, _db.watchlistRows);
  $$PendingSyncOpsTableTableManager get pendingSyncOps =>
      $$PendingSyncOpsTableTableManager(_db, _db.pendingSyncOps);
}
