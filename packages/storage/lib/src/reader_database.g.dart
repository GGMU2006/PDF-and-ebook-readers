// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reader_database.dart';

// ignore_for_file: type=lint
class $DocumentsTable extends Documents
    with TableInfo<$DocumentsTable, Document> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    format,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Document> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Document map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Document(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DocumentsTable createAlias(String alias) {
    return $DocumentsTable(attachedDatabase, alias);
  }
}

class Document extends DataClass implements Insertable<Document> {
  final String id;
  final String title;
  final String format;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Document({
    required this.id,
    required this.title,
    required this.format,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['format'] = Variable<String>(format);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DocumentsCompanion toCompanion(bool nullToAbsent) {
    return DocumentsCompanion(
      id: Value(id),
      title: Value(title),
      format: Value(format),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Document.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Document(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      format: serializer.fromJson<String>(json['format']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'format': serializer.toJson<String>(format),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Document copyWith({
    String? id,
    String? title,
    String? format,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Document(
    id: id ?? this.id,
    title: title ?? this.title,
    format: format ?? this.format,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Document copyWithCompanion(DocumentsCompanion data) {
    return Document(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      format: data.format.present ? data.format.value : this.format,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Document(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('format: $format, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, format, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Document &&
          other.id == this.id &&
          other.title == this.title &&
          other.format == this.format &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DocumentsCompanion extends UpdateCompanion<Document> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> format;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DocumentsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.format = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentsCompanion.insert({
    required String id,
    required String title,
    required String format,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       format = Value(format),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Document> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? format,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (format != null) 'format': format,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? format,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DocumentsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      format: format ?? this.format,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('DocumentsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('format: $format, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentVersionsTable extends DocumentVersions
    with TableInfo<$DocumentVersionsTable, DocumentVersion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentVersionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentIdMeta = const VerificationMeta(
    'documentId',
  );
  @override
  late final GeneratedColumn<String> documentId = GeneratedColumn<String>(
    'document_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES documents (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _formatMeta = const VerificationMeta('format');
  @override
  late final GeneratedColumn<String> format = GeneratedColumn<String>(
    'format',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pageCountMeta = const VerificationMeta(
    'pageCount',
  );
  @override
  late final GeneratedColumn<int> pageCount = GeneratedColumn<int>(
    'page_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _storedPathMeta = const VerificationMeta(
    'storedPath',
  );
  @override
  late final GeneratedColumn<String> storedPath = GeneratedColumn<String>(
    'stored_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importerVersionMeta = const VerificationMeta(
    'importerVersion',
  );
  @override
  late final GeneratedColumn<String> importerVersion = GeneratedColumn<String>(
    'importer_version',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentId,
    sha256,
    sizeBytes,
    format,
    pageCount,
    storedPath,
    importerVersion,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'document_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<DocumentVersion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('document_id')) {
      context.handle(
        _documentIdMeta,
        documentId.isAcceptableOrUnknown(data['document_id']!, _documentIdMeta),
      );
    } else if (isInserting) {
      context.missing(_documentIdMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('format')) {
      context.handle(
        _formatMeta,
        format.isAcceptableOrUnknown(data['format']!, _formatMeta),
      );
    } else if (isInserting) {
      context.missing(_formatMeta);
    }
    if (data.containsKey('page_count')) {
      context.handle(
        _pageCountMeta,
        pageCount.isAcceptableOrUnknown(data['page_count']!, _pageCountMeta),
      );
    } else if (isInserting) {
      context.missing(_pageCountMeta);
    }
    if (data.containsKey('stored_path')) {
      context.handle(
        _storedPathMeta,
        storedPath.isAcceptableOrUnknown(data['stored_path']!, _storedPathMeta),
      );
    } else if (isInserting) {
      context.missing(_storedPathMeta);
    }
    if (data.containsKey('importer_version')) {
      context.handle(
        _importerVersionMeta,
        importerVersion.isAcceptableOrUnknown(
          data['importer_version']!,
          _importerVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_importerVersionMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DocumentVersion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DocumentVersion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      documentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_id'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      format: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}format'],
      )!,
      pageCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_count'],
      )!,
      storedPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stored_path'],
      )!,
      importerVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}importer_version'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DocumentVersionsTable createAlias(String alias) {
    return $DocumentVersionsTable(attachedDatabase, alias);
  }
}

class DocumentVersion extends DataClass implements Insertable<DocumentVersion> {
  final String id;
  final String documentId;
  final String sha256;
  final int sizeBytes;
  final String format;
  final int pageCount;
  final String storedPath;
  final String importerVersion;
  final DateTime createdAt;
  const DocumentVersion({
    required this.id,
    required this.documentId,
    required this.sha256,
    required this.sizeBytes,
    required this.format,
    required this.pageCount,
    required this.storedPath,
    required this.importerVersion,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['document_id'] = Variable<String>(documentId);
    map['sha256'] = Variable<String>(sha256);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['format'] = Variable<String>(format);
    map['page_count'] = Variable<int>(pageCount);
    map['stored_path'] = Variable<String>(storedPath);
    map['importer_version'] = Variable<String>(importerVersion);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DocumentVersionsCompanion toCompanion(bool nullToAbsent) {
    return DocumentVersionsCompanion(
      id: Value(id),
      documentId: Value(documentId),
      sha256: Value(sha256),
      sizeBytes: Value(sizeBytes),
      format: Value(format),
      pageCount: Value(pageCount),
      storedPath: Value(storedPath),
      importerVersion: Value(importerVersion),
      createdAt: Value(createdAt),
    );
  }

  factory DocumentVersion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DocumentVersion(
      id: serializer.fromJson<String>(json['id']),
      documentId: serializer.fromJson<String>(json['documentId']),
      sha256: serializer.fromJson<String>(json['sha256']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      format: serializer.fromJson<String>(json['format']),
      pageCount: serializer.fromJson<int>(json['pageCount']),
      storedPath: serializer.fromJson<String>(json['storedPath']),
      importerVersion: serializer.fromJson<String>(json['importerVersion']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'documentId': serializer.toJson<String>(documentId),
      'sha256': serializer.toJson<String>(sha256),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'format': serializer.toJson<String>(format),
      'pageCount': serializer.toJson<int>(pageCount),
      'storedPath': serializer.toJson<String>(storedPath),
      'importerVersion': serializer.toJson<String>(importerVersion),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DocumentVersion copyWith({
    String? id,
    String? documentId,
    String? sha256,
    int? sizeBytes,
    String? format,
    int? pageCount,
    String? storedPath,
    String? importerVersion,
    DateTime? createdAt,
  }) => DocumentVersion(
    id: id ?? this.id,
    documentId: documentId ?? this.documentId,
    sha256: sha256 ?? this.sha256,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    format: format ?? this.format,
    pageCount: pageCount ?? this.pageCount,
    storedPath: storedPath ?? this.storedPath,
    importerVersion: importerVersion ?? this.importerVersion,
    createdAt: createdAt ?? this.createdAt,
  );
  DocumentVersion copyWithCompanion(DocumentVersionsCompanion data) {
    return DocumentVersion(
      id: data.id.present ? data.id.value : this.id,
      documentId: data.documentId.present
          ? data.documentId.value
          : this.documentId,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      format: data.format.present ? data.format.value : this.format,
      pageCount: data.pageCount.present ? data.pageCount.value : this.pageCount,
      storedPath: data.storedPath.present
          ? data.storedPath.value
          : this.storedPath,
      importerVersion: data.importerVersion.present
          ? data.importerVersion.value
          : this.importerVersion,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DocumentVersion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('sha256: $sha256, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('format: $format, ')
          ..write('pageCount: $pageCount, ')
          ..write('storedPath: $storedPath, ')
          ..write('importerVersion: $importerVersion, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    documentId,
    sha256,
    sizeBytes,
    format,
    pageCount,
    storedPath,
    importerVersion,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DocumentVersion &&
          other.id == this.id &&
          other.documentId == this.documentId &&
          other.sha256 == this.sha256 &&
          other.sizeBytes == this.sizeBytes &&
          other.format == this.format &&
          other.pageCount == this.pageCount &&
          other.storedPath == this.storedPath &&
          other.importerVersion == this.importerVersion &&
          other.createdAt == this.createdAt);
}

class DocumentVersionsCompanion extends UpdateCompanion<DocumentVersion> {
  final Value<String> id;
  final Value<String> documentId;
  final Value<String> sha256;
  final Value<int> sizeBytes;
  final Value<String> format;
  final Value<int> pageCount;
  final Value<String> storedPath;
  final Value<String> importerVersion;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DocumentVersionsCompanion({
    this.id = const Value.absent(),
    this.documentId = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.format = const Value.absent(),
    this.pageCount = const Value.absent(),
    this.storedPath = const Value.absent(),
    this.importerVersion = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentVersionsCompanion.insert({
    required String id,
    required String documentId,
    required String sha256,
    required int sizeBytes,
    required String format,
    required int pageCount,
    required String storedPath,
    required String importerVersion,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       documentId = Value(documentId),
       sha256 = Value(sha256),
       sizeBytes = Value(sizeBytes),
       format = Value(format),
       pageCount = Value(pageCount),
       storedPath = Value(storedPath),
       importerVersion = Value(importerVersion),
       createdAt = Value(createdAt);
  static Insertable<DocumentVersion> custom({
    Expression<String>? id,
    Expression<String>? documentId,
    Expression<String>? sha256,
    Expression<int>? sizeBytes,
    Expression<String>? format,
    Expression<int>? pageCount,
    Expression<String>? storedPath,
    Expression<String>? importerVersion,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentId != null) 'document_id': documentId,
      if (sha256 != null) 'sha256': sha256,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (format != null) 'format': format,
      if (pageCount != null) 'page_count': pageCount,
      if (storedPath != null) 'stored_path': storedPath,
      if (importerVersion != null) 'importer_version': importerVersion,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentVersionsCompanion copyWith({
    Value<String>? id,
    Value<String>? documentId,
    Value<String>? sha256,
    Value<int>? sizeBytes,
    Value<String>? format,
    Value<int>? pageCount,
    Value<String>? storedPath,
    Value<String>? importerVersion,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DocumentVersionsCompanion(
      id: id ?? this.id,
      documentId: documentId ?? this.documentId,
      sha256: sha256 ?? this.sha256,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      format: format ?? this.format,
      pageCount: pageCount ?? this.pageCount,
      storedPath: storedPath ?? this.storedPath,
      importerVersion: importerVersion ?? this.importerVersion,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (documentId.present) {
      map['document_id'] = Variable<String>(documentId.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (format.present) {
      map['format'] = Variable<String>(format.value);
    }
    if (pageCount.present) {
      map['page_count'] = Variable<int>(pageCount.value);
    }
    if (storedPath.present) {
      map['stored_path'] = Variable<String>(storedPath.value);
    }
    if (importerVersion.present) {
      map['importer_version'] = Variable<String>(importerVersion.value);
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
    return (StringBuffer('DocumentVersionsCompanion(')
          ..write('id: $id, ')
          ..write('documentId: $documentId, ')
          ..write('sha256: $sha256, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('format: $format, ')
          ..write('pageCount: $pageCount, ')
          ..write('storedPath: $storedPath, ')
          ..write('importerVersion: $importerVersion, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LibraryAssetsTable extends LibraryAssets
    with TableInfo<$LibraryAssetsTable, LibraryAsset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LibraryAssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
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
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sha256,
    relativePath,
    mediaType,
    sizeBytes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'library_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<LibraryAsset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeBytesMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LibraryAsset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LibraryAsset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LibraryAssetsTable createAlias(String alias) {
    return $LibraryAssetsTable(attachedDatabase, alias);
  }
}

class LibraryAsset extends DataClass implements Insertable<LibraryAsset> {
  final String id;
  final String sha256;
  final String relativePath;
  final String mediaType;
  final int sizeBytes;
  final DateTime createdAt;
  const LibraryAsset({
    required this.id,
    required this.sha256,
    required this.relativePath,
    required this.mediaType,
    required this.sizeBytes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['sha256'] = Variable<String>(sha256);
    map['relative_path'] = Variable<String>(relativePath);
    map['media_type'] = Variable<String>(mediaType);
    map['size_bytes'] = Variable<int>(sizeBytes);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LibraryAssetsCompanion toCompanion(bool nullToAbsent) {
    return LibraryAssetsCompanion(
      id: Value(id),
      sha256: Value(sha256),
      relativePath: Value(relativePath),
      mediaType: Value(mediaType),
      sizeBytes: Value(sizeBytes),
      createdAt: Value(createdAt),
    );
  }

  factory LibraryAsset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LibraryAsset(
      id: serializer.fromJson<String>(json['id']),
      sha256: serializer.fromJson<String>(json['sha256']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      sizeBytes: serializer.fromJson<int>(json['sizeBytes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'sha256': serializer.toJson<String>(sha256),
      'relativePath': serializer.toJson<String>(relativePath),
      'mediaType': serializer.toJson<String>(mediaType),
      'sizeBytes': serializer.toJson<int>(sizeBytes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  LibraryAsset copyWith({
    String? id,
    String? sha256,
    String? relativePath,
    String? mediaType,
    int? sizeBytes,
    DateTime? createdAt,
  }) => LibraryAsset(
    id: id ?? this.id,
    sha256: sha256 ?? this.sha256,
    relativePath: relativePath ?? this.relativePath,
    mediaType: mediaType ?? this.mediaType,
    sizeBytes: sizeBytes ?? this.sizeBytes,
    createdAt: createdAt ?? this.createdAt,
  );
  LibraryAsset copyWithCompanion(LibraryAssetsCompanion data) {
    return LibraryAsset(
      id: data.id.present ? data.id.value : this.id,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LibraryAsset(')
          ..write('id: $id, ')
          ..write('sha256: $sha256, ')
          ..write('relativePath: $relativePath, ')
          ..write('mediaType: $mediaType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sha256, relativePath, mediaType, sizeBytes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LibraryAsset &&
          other.id == this.id &&
          other.sha256 == this.sha256 &&
          other.relativePath == this.relativePath &&
          other.mediaType == this.mediaType &&
          other.sizeBytes == this.sizeBytes &&
          other.createdAt == this.createdAt);
}

class LibraryAssetsCompanion extends UpdateCompanion<LibraryAsset> {
  final Value<String> id;
  final Value<String> sha256;
  final Value<String> relativePath;
  final Value<String> mediaType;
  final Value<int> sizeBytes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const LibraryAssetsCompanion({
    this.id = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LibraryAssetsCompanion.insert({
    required String id,
    required String sha256,
    required String relativePath,
    required String mediaType,
    required int sizeBytes,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       sha256 = Value(sha256),
       relativePath = Value(relativePath),
       mediaType = Value(mediaType),
       sizeBytes = Value(sizeBytes),
       createdAt = Value(createdAt);
  static Insertable<LibraryAsset> custom({
    Expression<String>? id,
    Expression<String>? sha256,
    Expression<String>? relativePath,
    Expression<String>? mediaType,
    Expression<int>? sizeBytes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sha256 != null) 'sha256': sha256,
      if (relativePath != null) 'relative_path': relativePath,
      if (mediaType != null) 'media_type': mediaType,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LibraryAssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? sha256,
    Value<String>? relativePath,
    Value<String>? mediaType,
    Value<int>? sizeBytes,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return LibraryAssetsCompanion(
      id: id ?? this.id,
      sha256: sha256 ?? this.sha256,
      relativePath: relativePath ?? this.relativePath,
      mediaType: mediaType ?? this.mediaType,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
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
    return (StringBuffer('LibraryAssetsCompanion(')
          ..write('id: $id, ')
          ..write('sha256: $sha256, ')
          ..write('relativePath: $relativePath, ')
          ..write('mediaType: $mediaType, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PageGeometriesTable extends PageGeometries
    with TableInfo<$PageGeometriesTable, PageGeometryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PageGeometriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentVersionIdMeta = const VerificationMeta(
    'documentVersionId',
  );
  @override
  late final GeneratedColumn<String> documentVersionId =
      GeneratedColumn<String>(
        'document_version_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES document_versions (id) ON DELETE CASCADE',
        ),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaLeftMeta = const VerificationMeta(
    'mediaLeft',
  );
  @override
  late final GeneratedColumn<double> mediaLeft = GeneratedColumn<double>(
    'media_left',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaBottomMeta = const VerificationMeta(
    'mediaBottom',
  );
  @override
  late final GeneratedColumn<double> mediaBottom = GeneratedColumn<double>(
    'media_bottom',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaRightMeta = const VerificationMeta(
    'mediaRight',
  );
  @override
  late final GeneratedColumn<double> mediaRight = GeneratedColumn<double>(
    'media_right',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaTopMeta = const VerificationMeta(
    'mediaTop',
  );
  @override
  late final GeneratedColumn<double> mediaTop = GeneratedColumn<double>(
    'media_top',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cropLeftMeta = const VerificationMeta(
    'cropLeft',
  );
  @override
  late final GeneratedColumn<double> cropLeft = GeneratedColumn<double>(
    'crop_left',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cropBottomMeta = const VerificationMeta(
    'cropBottom',
  );
  @override
  late final GeneratedColumn<double> cropBottom = GeneratedColumn<double>(
    'crop_bottom',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cropRightMeta = const VerificationMeta(
    'cropRight',
  );
  @override
  late final GeneratedColumn<double> cropRight = GeneratedColumn<double>(
    'crop_right',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cropTopMeta = const VerificationMeta(
    'cropTop',
  );
  @override
  late final GeneratedColumn<double> cropTop = GeneratedColumn<double>(
    'crop_top',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rotationDegreesMeta = const VerificationMeta(
    'rotationDegrees',
  );
  @override
  late final GeneratedColumn<int> rotationDegrees = GeneratedColumn<int>(
    'rotation_degrees',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userUnitMeta = const VerificationMeta(
    'userUnit',
  );
  @override
  late final GeneratedColumn<double> userUnit = GeneratedColumn<double>(
    'user_unit',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    documentVersionId,
    pageIndex,
    mediaLeft,
    mediaBottom,
    mediaRight,
    mediaTop,
    cropLeft,
    cropBottom,
    cropRight,
    cropTop,
    rotationDegrees,
    userUnit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'page_geometries';
  @override
  VerificationContext validateIntegrity(
    Insertable<PageGeometryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_version_id')) {
      context.handle(
        _documentVersionIdMeta,
        documentVersionId.isAcceptableOrUnknown(
          data['document_version_id']!,
          _documentVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentVersionIdMeta);
    }
    if (data.containsKey('page_index')) {
      context.handle(
        _pageIndexMeta,
        pageIndex.isAcceptableOrUnknown(data['page_index']!, _pageIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_pageIndexMeta);
    }
    if (data.containsKey('media_left')) {
      context.handle(
        _mediaLeftMeta,
        mediaLeft.isAcceptableOrUnknown(data['media_left']!, _mediaLeftMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaLeftMeta);
    }
    if (data.containsKey('media_bottom')) {
      context.handle(
        _mediaBottomMeta,
        mediaBottom.isAcceptableOrUnknown(
          data['media_bottom']!,
          _mediaBottomMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mediaBottomMeta);
    }
    if (data.containsKey('media_right')) {
      context.handle(
        _mediaRightMeta,
        mediaRight.isAcceptableOrUnknown(data['media_right']!, _mediaRightMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaRightMeta);
    }
    if (data.containsKey('media_top')) {
      context.handle(
        _mediaTopMeta,
        mediaTop.isAcceptableOrUnknown(data['media_top']!, _mediaTopMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTopMeta);
    }
    if (data.containsKey('crop_left')) {
      context.handle(
        _cropLeftMeta,
        cropLeft.isAcceptableOrUnknown(data['crop_left']!, _cropLeftMeta),
      );
    } else if (isInserting) {
      context.missing(_cropLeftMeta);
    }
    if (data.containsKey('crop_bottom')) {
      context.handle(
        _cropBottomMeta,
        cropBottom.isAcceptableOrUnknown(data['crop_bottom']!, _cropBottomMeta),
      );
    } else if (isInserting) {
      context.missing(_cropBottomMeta);
    }
    if (data.containsKey('crop_right')) {
      context.handle(
        _cropRightMeta,
        cropRight.isAcceptableOrUnknown(data['crop_right']!, _cropRightMeta),
      );
    } else if (isInserting) {
      context.missing(_cropRightMeta);
    }
    if (data.containsKey('crop_top')) {
      context.handle(
        _cropTopMeta,
        cropTop.isAcceptableOrUnknown(data['crop_top']!, _cropTopMeta),
      );
    } else if (isInserting) {
      context.missing(_cropTopMeta);
    }
    if (data.containsKey('rotation_degrees')) {
      context.handle(
        _rotationDegreesMeta,
        rotationDegrees.isAcceptableOrUnknown(
          data['rotation_degrees']!,
          _rotationDegreesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rotationDegreesMeta);
    }
    if (data.containsKey('user_unit')) {
      context.handle(
        _userUnitMeta,
        userUnit.isAcceptableOrUnknown(data['user_unit']!, _userUnitMeta),
      );
    } else if (isInserting) {
      context.missing(_userUnitMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentVersionId, pageIndex};
  @override
  PageGeometryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PageGeometryRow(
      documentVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_version_id'],
      )!,
      pageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_index'],
      )!,
      mediaLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}media_left'],
      )!,
      mediaBottom: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}media_bottom'],
      )!,
      mediaRight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}media_right'],
      )!,
      mediaTop: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}media_top'],
      )!,
      cropLeft: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}crop_left'],
      )!,
      cropBottom: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}crop_bottom'],
      )!,
      cropRight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}crop_right'],
      )!,
      cropTop: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}crop_top'],
      )!,
      rotationDegrees: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rotation_degrees'],
      )!,
      userUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}user_unit'],
      )!,
    );
  }

  @override
  $PageGeometriesTable createAlias(String alias) {
    return $PageGeometriesTable(attachedDatabase, alias);
  }
}

class PageGeometryRow extends DataClass implements Insertable<PageGeometryRow> {
  final String documentVersionId;
  final int pageIndex;
  final double mediaLeft;
  final double mediaBottom;
  final double mediaRight;
  final double mediaTop;
  final double cropLeft;
  final double cropBottom;
  final double cropRight;
  final double cropTop;
  final int rotationDegrees;
  final double userUnit;
  const PageGeometryRow({
    required this.documentVersionId,
    required this.pageIndex,
    required this.mediaLeft,
    required this.mediaBottom,
    required this.mediaRight,
    required this.mediaTop,
    required this.cropLeft,
    required this.cropBottom,
    required this.cropRight,
    required this.cropTop,
    required this.rotationDegrees,
    required this.userUnit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_version_id'] = Variable<String>(documentVersionId);
    map['page_index'] = Variable<int>(pageIndex);
    map['media_left'] = Variable<double>(mediaLeft);
    map['media_bottom'] = Variable<double>(mediaBottom);
    map['media_right'] = Variable<double>(mediaRight);
    map['media_top'] = Variable<double>(mediaTop);
    map['crop_left'] = Variable<double>(cropLeft);
    map['crop_bottom'] = Variable<double>(cropBottom);
    map['crop_right'] = Variable<double>(cropRight);
    map['crop_top'] = Variable<double>(cropTop);
    map['rotation_degrees'] = Variable<int>(rotationDegrees);
    map['user_unit'] = Variable<double>(userUnit);
    return map;
  }

  PageGeometriesCompanion toCompanion(bool nullToAbsent) {
    return PageGeometriesCompanion(
      documentVersionId: Value(documentVersionId),
      pageIndex: Value(pageIndex),
      mediaLeft: Value(mediaLeft),
      mediaBottom: Value(mediaBottom),
      mediaRight: Value(mediaRight),
      mediaTop: Value(mediaTop),
      cropLeft: Value(cropLeft),
      cropBottom: Value(cropBottom),
      cropRight: Value(cropRight),
      cropTop: Value(cropTop),
      rotationDegrees: Value(rotationDegrees),
      userUnit: Value(userUnit),
    );
  }

  factory PageGeometryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PageGeometryRow(
      documentVersionId: serializer.fromJson<String>(json['documentVersionId']),
      pageIndex: serializer.fromJson<int>(json['pageIndex']),
      mediaLeft: serializer.fromJson<double>(json['mediaLeft']),
      mediaBottom: serializer.fromJson<double>(json['mediaBottom']),
      mediaRight: serializer.fromJson<double>(json['mediaRight']),
      mediaTop: serializer.fromJson<double>(json['mediaTop']),
      cropLeft: serializer.fromJson<double>(json['cropLeft']),
      cropBottom: serializer.fromJson<double>(json['cropBottom']),
      cropRight: serializer.fromJson<double>(json['cropRight']),
      cropTop: serializer.fromJson<double>(json['cropTop']),
      rotationDegrees: serializer.fromJson<int>(json['rotationDegrees']),
      userUnit: serializer.fromJson<double>(json['userUnit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentVersionId': serializer.toJson<String>(documentVersionId),
      'pageIndex': serializer.toJson<int>(pageIndex),
      'mediaLeft': serializer.toJson<double>(mediaLeft),
      'mediaBottom': serializer.toJson<double>(mediaBottom),
      'mediaRight': serializer.toJson<double>(mediaRight),
      'mediaTop': serializer.toJson<double>(mediaTop),
      'cropLeft': serializer.toJson<double>(cropLeft),
      'cropBottom': serializer.toJson<double>(cropBottom),
      'cropRight': serializer.toJson<double>(cropRight),
      'cropTop': serializer.toJson<double>(cropTop),
      'rotationDegrees': serializer.toJson<int>(rotationDegrees),
      'userUnit': serializer.toJson<double>(userUnit),
    };
  }

  PageGeometryRow copyWith({
    String? documentVersionId,
    int? pageIndex,
    double? mediaLeft,
    double? mediaBottom,
    double? mediaRight,
    double? mediaTop,
    double? cropLeft,
    double? cropBottom,
    double? cropRight,
    double? cropTop,
    int? rotationDegrees,
    double? userUnit,
  }) => PageGeometryRow(
    documentVersionId: documentVersionId ?? this.documentVersionId,
    pageIndex: pageIndex ?? this.pageIndex,
    mediaLeft: mediaLeft ?? this.mediaLeft,
    mediaBottom: mediaBottom ?? this.mediaBottom,
    mediaRight: mediaRight ?? this.mediaRight,
    mediaTop: mediaTop ?? this.mediaTop,
    cropLeft: cropLeft ?? this.cropLeft,
    cropBottom: cropBottom ?? this.cropBottom,
    cropRight: cropRight ?? this.cropRight,
    cropTop: cropTop ?? this.cropTop,
    rotationDegrees: rotationDegrees ?? this.rotationDegrees,
    userUnit: userUnit ?? this.userUnit,
  );
  PageGeometryRow copyWithCompanion(PageGeometriesCompanion data) {
    return PageGeometryRow(
      documentVersionId: data.documentVersionId.present
          ? data.documentVersionId.value
          : this.documentVersionId,
      pageIndex: data.pageIndex.present ? data.pageIndex.value : this.pageIndex,
      mediaLeft: data.mediaLeft.present ? data.mediaLeft.value : this.mediaLeft,
      mediaBottom: data.mediaBottom.present
          ? data.mediaBottom.value
          : this.mediaBottom,
      mediaRight: data.mediaRight.present
          ? data.mediaRight.value
          : this.mediaRight,
      mediaTop: data.mediaTop.present ? data.mediaTop.value : this.mediaTop,
      cropLeft: data.cropLeft.present ? data.cropLeft.value : this.cropLeft,
      cropBottom: data.cropBottom.present
          ? data.cropBottom.value
          : this.cropBottom,
      cropRight: data.cropRight.present ? data.cropRight.value : this.cropRight,
      cropTop: data.cropTop.present ? data.cropTop.value : this.cropTop,
      rotationDegrees: data.rotationDegrees.present
          ? data.rotationDegrees.value
          : this.rotationDegrees,
      userUnit: data.userUnit.present ? data.userUnit.value : this.userUnit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PageGeometryRow(')
          ..write('documentVersionId: $documentVersionId, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('mediaLeft: $mediaLeft, ')
          ..write('mediaBottom: $mediaBottom, ')
          ..write('mediaRight: $mediaRight, ')
          ..write('mediaTop: $mediaTop, ')
          ..write('cropLeft: $cropLeft, ')
          ..write('cropBottom: $cropBottom, ')
          ..write('cropRight: $cropRight, ')
          ..write('cropTop: $cropTop, ')
          ..write('rotationDegrees: $rotationDegrees, ')
          ..write('userUnit: $userUnit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    documentVersionId,
    pageIndex,
    mediaLeft,
    mediaBottom,
    mediaRight,
    mediaTop,
    cropLeft,
    cropBottom,
    cropRight,
    cropTop,
    rotationDegrees,
    userUnit,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PageGeometryRow &&
          other.documentVersionId == this.documentVersionId &&
          other.pageIndex == this.pageIndex &&
          other.mediaLeft == this.mediaLeft &&
          other.mediaBottom == this.mediaBottom &&
          other.mediaRight == this.mediaRight &&
          other.mediaTop == this.mediaTop &&
          other.cropLeft == this.cropLeft &&
          other.cropBottom == this.cropBottom &&
          other.cropRight == this.cropRight &&
          other.cropTop == this.cropTop &&
          other.rotationDegrees == this.rotationDegrees &&
          other.userUnit == this.userUnit);
}

class PageGeometriesCompanion extends UpdateCompanion<PageGeometryRow> {
  final Value<String> documentVersionId;
  final Value<int> pageIndex;
  final Value<double> mediaLeft;
  final Value<double> mediaBottom;
  final Value<double> mediaRight;
  final Value<double> mediaTop;
  final Value<double> cropLeft;
  final Value<double> cropBottom;
  final Value<double> cropRight;
  final Value<double> cropTop;
  final Value<int> rotationDegrees;
  final Value<double> userUnit;
  final Value<int> rowid;
  const PageGeometriesCompanion({
    this.documentVersionId = const Value.absent(),
    this.pageIndex = const Value.absent(),
    this.mediaLeft = const Value.absent(),
    this.mediaBottom = const Value.absent(),
    this.mediaRight = const Value.absent(),
    this.mediaTop = const Value.absent(),
    this.cropLeft = const Value.absent(),
    this.cropBottom = const Value.absent(),
    this.cropRight = const Value.absent(),
    this.cropTop = const Value.absent(),
    this.rotationDegrees = const Value.absent(),
    this.userUnit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PageGeometriesCompanion.insert({
    required String documentVersionId,
    required int pageIndex,
    required double mediaLeft,
    required double mediaBottom,
    required double mediaRight,
    required double mediaTop,
    required double cropLeft,
    required double cropBottom,
    required double cropRight,
    required double cropTop,
    required int rotationDegrees,
    required double userUnit,
    this.rowid = const Value.absent(),
  }) : documentVersionId = Value(documentVersionId),
       pageIndex = Value(pageIndex),
       mediaLeft = Value(mediaLeft),
       mediaBottom = Value(mediaBottom),
       mediaRight = Value(mediaRight),
       mediaTop = Value(mediaTop),
       cropLeft = Value(cropLeft),
       cropBottom = Value(cropBottom),
       cropRight = Value(cropRight),
       cropTop = Value(cropTop),
       rotationDegrees = Value(rotationDegrees),
       userUnit = Value(userUnit);
  static Insertable<PageGeometryRow> custom({
    Expression<String>? documentVersionId,
    Expression<int>? pageIndex,
    Expression<double>? mediaLeft,
    Expression<double>? mediaBottom,
    Expression<double>? mediaRight,
    Expression<double>? mediaTop,
    Expression<double>? cropLeft,
    Expression<double>? cropBottom,
    Expression<double>? cropRight,
    Expression<double>? cropTop,
    Expression<int>? rotationDegrees,
    Expression<double>? userUnit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (documentVersionId != null) 'document_version_id': documentVersionId,
      if (pageIndex != null) 'page_index': pageIndex,
      if (mediaLeft != null) 'media_left': mediaLeft,
      if (mediaBottom != null) 'media_bottom': mediaBottom,
      if (mediaRight != null) 'media_right': mediaRight,
      if (mediaTop != null) 'media_top': mediaTop,
      if (cropLeft != null) 'crop_left': cropLeft,
      if (cropBottom != null) 'crop_bottom': cropBottom,
      if (cropRight != null) 'crop_right': cropRight,
      if (cropTop != null) 'crop_top': cropTop,
      if (rotationDegrees != null) 'rotation_degrees': rotationDegrees,
      if (userUnit != null) 'user_unit': userUnit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PageGeometriesCompanion copyWith({
    Value<String>? documentVersionId,
    Value<int>? pageIndex,
    Value<double>? mediaLeft,
    Value<double>? mediaBottom,
    Value<double>? mediaRight,
    Value<double>? mediaTop,
    Value<double>? cropLeft,
    Value<double>? cropBottom,
    Value<double>? cropRight,
    Value<double>? cropTop,
    Value<int>? rotationDegrees,
    Value<double>? userUnit,
    Value<int>? rowid,
  }) {
    return PageGeometriesCompanion(
      documentVersionId: documentVersionId ?? this.documentVersionId,
      pageIndex: pageIndex ?? this.pageIndex,
      mediaLeft: mediaLeft ?? this.mediaLeft,
      mediaBottom: mediaBottom ?? this.mediaBottom,
      mediaRight: mediaRight ?? this.mediaRight,
      mediaTop: mediaTop ?? this.mediaTop,
      cropLeft: cropLeft ?? this.cropLeft,
      cropBottom: cropBottom ?? this.cropBottom,
      cropRight: cropRight ?? this.cropRight,
      cropTop: cropTop ?? this.cropTop,
      rotationDegrees: rotationDegrees ?? this.rotationDegrees,
      userUnit: userUnit ?? this.userUnit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentVersionId.present) {
      map['document_version_id'] = Variable<String>(documentVersionId.value);
    }
    if (pageIndex.present) {
      map['page_index'] = Variable<int>(pageIndex.value);
    }
    if (mediaLeft.present) {
      map['media_left'] = Variable<double>(mediaLeft.value);
    }
    if (mediaBottom.present) {
      map['media_bottom'] = Variable<double>(mediaBottom.value);
    }
    if (mediaRight.present) {
      map['media_right'] = Variable<double>(mediaRight.value);
    }
    if (mediaTop.present) {
      map['media_top'] = Variable<double>(mediaTop.value);
    }
    if (cropLeft.present) {
      map['crop_left'] = Variable<double>(cropLeft.value);
    }
    if (cropBottom.present) {
      map['crop_bottom'] = Variable<double>(cropBottom.value);
    }
    if (cropRight.present) {
      map['crop_right'] = Variable<double>(cropRight.value);
    }
    if (cropTop.present) {
      map['crop_top'] = Variable<double>(cropTop.value);
    }
    if (rotationDegrees.present) {
      map['rotation_degrees'] = Variable<int>(rotationDegrees.value);
    }
    if (userUnit.present) {
      map['user_unit'] = Variable<double>(userUnit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PageGeometriesCompanion(')
          ..write('documentVersionId: $documentVersionId, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('mediaLeft: $mediaLeft, ')
          ..write('mediaBottom: $mediaBottom, ')
          ..write('mediaRight: $mediaRight, ')
          ..write('mediaTop: $mediaTop, ')
          ..write('cropLeft: $cropLeft, ')
          ..write('cropBottom: $cropBottom, ')
          ..write('cropRight: $cropRight, ')
          ..write('cropTop: $cropTop, ')
          ..write('rotationDegrees: $rotationDegrees, ')
          ..write('userUnit: $userUnit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReadingStatesTable extends ReadingStates
    with TableInfo<$ReadingStatesTable, ReadingState> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReadingStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentVersionIdMeta = const VerificationMeta(
    'documentVersionId',
  );
  @override
  late final GeneratedColumn<String> documentVersionId =
      GeneratedColumn<String>(
        'document_version_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES document_versions (id) ON DELETE CASCADE',
        ),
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    documentVersionId,
    pageIndex,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reading_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReadingState> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_version_id')) {
      context.handle(
        _documentVersionIdMeta,
        documentVersionId.isAcceptableOrUnknown(
          data['document_version_id']!,
          _documentVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentVersionIdMeta);
    }
    if (data.containsKey('page_index')) {
      context.handle(
        _pageIndexMeta,
        pageIndex.isAcceptableOrUnknown(data['page_index']!, _pageIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_pageIndexMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentVersionId};
  @override
  ReadingState map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReadingState(
      documentVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_version_id'],
      )!,
      pageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_index'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ReadingStatesTable createAlias(String alias) {
    return $ReadingStatesTable(attachedDatabase, alias);
  }
}

class ReadingState extends DataClass implements Insertable<ReadingState> {
  final String documentVersionId;
  final int pageIndex;
  final DateTime updatedAt;
  const ReadingState({
    required this.documentVersionId,
    required this.pageIndex,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_version_id'] = Variable<String>(documentVersionId);
    map['page_index'] = Variable<int>(pageIndex);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ReadingStatesCompanion toCompanion(bool nullToAbsent) {
    return ReadingStatesCompanion(
      documentVersionId: Value(documentVersionId),
      pageIndex: Value(pageIndex),
      updatedAt: Value(updatedAt),
    );
  }

  factory ReadingState.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReadingState(
      documentVersionId: serializer.fromJson<String>(json['documentVersionId']),
      pageIndex: serializer.fromJson<int>(json['pageIndex']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentVersionId': serializer.toJson<String>(documentVersionId),
      'pageIndex': serializer.toJson<int>(pageIndex),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ReadingState copyWith({
    String? documentVersionId,
    int? pageIndex,
    DateTime? updatedAt,
  }) => ReadingState(
    documentVersionId: documentVersionId ?? this.documentVersionId,
    pageIndex: pageIndex ?? this.pageIndex,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ReadingState copyWithCompanion(ReadingStatesCompanion data) {
    return ReadingState(
      documentVersionId: data.documentVersionId.present
          ? data.documentVersionId.value
          : this.documentVersionId,
      pageIndex: data.pageIndex.present ? data.pageIndex.value : this.pageIndex,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReadingState(')
          ..write('documentVersionId: $documentVersionId, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(documentVersionId, pageIndex, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReadingState &&
          other.documentVersionId == this.documentVersionId &&
          other.pageIndex == this.pageIndex &&
          other.updatedAt == this.updatedAt);
}

class ReadingStatesCompanion extends UpdateCompanion<ReadingState> {
  final Value<String> documentVersionId;
  final Value<int> pageIndex;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const ReadingStatesCompanion({
    this.documentVersionId = const Value.absent(),
    this.pageIndex = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReadingStatesCompanion.insert({
    required String documentVersionId,
    required int pageIndex,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : documentVersionId = Value(documentVersionId),
       pageIndex = Value(pageIndex),
       updatedAt = Value(updatedAt);
  static Insertable<ReadingState> custom({
    Expression<String>? documentVersionId,
    Expression<int>? pageIndex,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (documentVersionId != null) 'document_version_id': documentVersionId,
      if (pageIndex != null) 'page_index': pageIndex,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReadingStatesCompanion copyWith({
    Value<String>? documentVersionId,
    Value<int>? pageIndex,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return ReadingStatesCompanion(
      documentVersionId: documentVersionId ?? this.documentVersionId,
      pageIndex: pageIndex ?? this.pageIndex,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentVersionId.present) {
      map['document_version_id'] = Variable<String>(documentVersionId.value);
    }
    if (pageIndex.present) {
      map['page_index'] = Variable<int>(pageIndex.value);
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
    return (StringBuffer('ReadingStatesCompanion(')
          ..write('documentVersionId: $documentVersionId, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EpubReadingStatesTable extends EpubReadingStates
    with TableInfo<$EpubReadingStatesTable, EpubReadingStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpubReadingStatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _documentVersionIdMeta = const VerificationMeta(
    'documentVersionId',
  );
  @override
  late final GeneratedColumn<String> documentVersionId =
      GeneratedColumn<String>(
        'document_version_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES document_versions (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _cfiMeta = const VerificationMeta('cfi');
  @override
  late final GeneratedColumn<String> cfi = GeneratedColumn<String>(
    'cfi',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fractionMeta = const VerificationMeta(
    'fraction',
  );
  @override
  late final GeneratedColumn<double> fraction = GeneratedColumn<double>(
    'fraction',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fontScaleMeta = const VerificationMeta(
    'fontScale',
  );
  @override
  late final GeneratedColumn<double> fontScale = GeneratedColumn<double>(
    'font_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _themeMeta = const VerificationMeta('theme');
  @override
  late final GeneratedColumn<String> theme = GeneratedColumn<String>(
    'theme',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    documentVersionId,
    cfi,
    fraction,
    fontScale,
    theme,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'epub_reading_states';
  @override
  VerificationContext validateIntegrity(
    Insertable<EpubReadingStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('document_version_id')) {
      context.handle(
        _documentVersionIdMeta,
        documentVersionId.isAcceptableOrUnknown(
          data['document_version_id']!,
          _documentVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentVersionIdMeta);
    }
    if (data.containsKey('cfi')) {
      context.handle(
        _cfiMeta,
        cfi.isAcceptableOrUnknown(data['cfi']!, _cfiMeta),
      );
    } else if (isInserting) {
      context.missing(_cfiMeta);
    }
    if (data.containsKey('fraction')) {
      context.handle(
        _fractionMeta,
        fraction.isAcceptableOrUnknown(data['fraction']!, _fractionMeta),
      );
    } else if (isInserting) {
      context.missing(_fractionMeta);
    }
    if (data.containsKey('font_scale')) {
      context.handle(
        _fontScaleMeta,
        fontScale.isAcceptableOrUnknown(data['font_scale']!, _fontScaleMeta),
      );
    } else if (isInserting) {
      context.missing(_fontScaleMeta);
    }
    if (data.containsKey('theme')) {
      context.handle(
        _themeMeta,
        theme.isAcceptableOrUnknown(data['theme']!, _themeMeta),
      );
    } else if (isInserting) {
      context.missing(_themeMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {documentVersionId};
  @override
  EpubReadingStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EpubReadingStateRow(
      documentVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_version_id'],
      )!,
      cfi: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cfi'],
      )!,
      fraction: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fraction'],
      )!,
      fontScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}font_scale'],
      )!,
      theme: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EpubReadingStatesTable createAlias(String alias) {
    return $EpubReadingStatesTable(attachedDatabase, alias);
  }
}

class EpubReadingStateRow extends DataClass
    implements Insertable<EpubReadingStateRow> {
  final String documentVersionId;
  final String cfi;
  final double fraction;
  final double fontScale;
  final String theme;
  final DateTime updatedAt;
  const EpubReadingStateRow({
    required this.documentVersionId,
    required this.cfi,
    required this.fraction,
    required this.fontScale,
    required this.theme,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['document_version_id'] = Variable<String>(documentVersionId);
    map['cfi'] = Variable<String>(cfi);
    map['fraction'] = Variable<double>(fraction);
    map['font_scale'] = Variable<double>(fontScale);
    map['theme'] = Variable<String>(theme);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  EpubReadingStatesCompanion toCompanion(bool nullToAbsent) {
    return EpubReadingStatesCompanion(
      documentVersionId: Value(documentVersionId),
      cfi: Value(cfi),
      fraction: Value(fraction),
      fontScale: Value(fontScale),
      theme: Value(theme),
      updatedAt: Value(updatedAt),
    );
  }

  factory EpubReadingStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EpubReadingStateRow(
      documentVersionId: serializer.fromJson<String>(json['documentVersionId']),
      cfi: serializer.fromJson<String>(json['cfi']),
      fraction: serializer.fromJson<double>(json['fraction']),
      fontScale: serializer.fromJson<double>(json['fontScale']),
      theme: serializer.fromJson<String>(json['theme']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'documentVersionId': serializer.toJson<String>(documentVersionId),
      'cfi': serializer.toJson<String>(cfi),
      'fraction': serializer.toJson<double>(fraction),
      'fontScale': serializer.toJson<double>(fontScale),
      'theme': serializer.toJson<String>(theme),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  EpubReadingStateRow copyWith({
    String? documentVersionId,
    String? cfi,
    double? fraction,
    double? fontScale,
    String? theme,
    DateTime? updatedAt,
  }) => EpubReadingStateRow(
    documentVersionId: documentVersionId ?? this.documentVersionId,
    cfi: cfi ?? this.cfi,
    fraction: fraction ?? this.fraction,
    fontScale: fontScale ?? this.fontScale,
    theme: theme ?? this.theme,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  EpubReadingStateRow copyWithCompanion(EpubReadingStatesCompanion data) {
    return EpubReadingStateRow(
      documentVersionId: data.documentVersionId.present
          ? data.documentVersionId.value
          : this.documentVersionId,
      cfi: data.cfi.present ? data.cfi.value : this.cfi,
      fraction: data.fraction.present ? data.fraction.value : this.fraction,
      fontScale: data.fontScale.present ? data.fontScale.value : this.fontScale,
      theme: data.theme.present ? data.theme.value : this.theme,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EpubReadingStateRow(')
          ..write('documentVersionId: $documentVersionId, ')
          ..write('cfi: $cfi, ')
          ..write('fraction: $fraction, ')
          ..write('fontScale: $fontScale, ')
          ..write('theme: $theme, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    documentVersionId,
    cfi,
    fraction,
    fontScale,
    theme,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EpubReadingStateRow &&
          other.documentVersionId == this.documentVersionId &&
          other.cfi == this.cfi &&
          other.fraction == this.fraction &&
          other.fontScale == this.fontScale &&
          other.theme == this.theme &&
          other.updatedAt == this.updatedAt);
}

class EpubReadingStatesCompanion extends UpdateCompanion<EpubReadingStateRow> {
  final Value<String> documentVersionId;
  final Value<String> cfi;
  final Value<double> fraction;
  final Value<double> fontScale;
  final Value<String> theme;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const EpubReadingStatesCompanion({
    this.documentVersionId = const Value.absent(),
    this.cfi = const Value.absent(),
    this.fraction = const Value.absent(),
    this.fontScale = const Value.absent(),
    this.theme = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpubReadingStatesCompanion.insert({
    required String documentVersionId,
    required String cfi,
    required double fraction,
    required double fontScale,
    required String theme,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : documentVersionId = Value(documentVersionId),
       cfi = Value(cfi),
       fraction = Value(fraction),
       fontScale = Value(fontScale),
       theme = Value(theme),
       updatedAt = Value(updatedAt);
  static Insertable<EpubReadingStateRow> custom({
    Expression<String>? documentVersionId,
    Expression<String>? cfi,
    Expression<double>? fraction,
    Expression<double>? fontScale,
    Expression<String>? theme,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (documentVersionId != null) 'document_version_id': documentVersionId,
      if (cfi != null) 'cfi': cfi,
      if (fraction != null) 'fraction': fraction,
      if (fontScale != null) 'font_scale': fontScale,
      if (theme != null) 'theme': theme,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpubReadingStatesCompanion copyWith({
    Value<String>? documentVersionId,
    Value<String>? cfi,
    Value<double>? fraction,
    Value<double>? fontScale,
    Value<String>? theme,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return EpubReadingStatesCompanion(
      documentVersionId: documentVersionId ?? this.documentVersionId,
      cfi: cfi ?? this.cfi,
      fraction: fraction ?? this.fraction,
      fontScale: fontScale ?? this.fontScale,
      theme: theme ?? this.theme,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (documentVersionId.present) {
      map['document_version_id'] = Variable<String>(documentVersionId.value);
    }
    if (cfi.present) {
      map['cfi'] = Variable<String>(cfi.value);
    }
    if (fraction.present) {
      map['fraction'] = Variable<double>(fraction.value);
    }
    if (fontScale.present) {
      map['font_scale'] = Variable<double>(fontScale.value);
    }
    if (theme.present) {
      map['theme'] = Variable<String>(theme.value);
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
    return (StringBuffer('EpubReadingStatesCompanion(')
          ..write('documentVersionId: $documentVersionId, ')
          ..write('cfi: $cfi, ')
          ..write('fraction: $fraction, ')
          ..write('fontScale: $fontScale, ')
          ..write('theme: $theme, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EpubTextAnnotationsTable extends EpubTextAnnotations
    with TableInfo<$EpubTextAnnotationsTable, EpubTextAnnotationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EpubTextAnnotationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentVersionIdMeta = const VerificationMeta(
    'documentVersionId',
  );
  @override
  late final GeneratedColumn<String> documentVersionId =
      GeneratedColumn<String>(
        'document_version_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES document_versions (id) ON DELETE CASCADE',
        ),
      );
  static const VerificationMeta _spineHrefMeta = const VerificationMeta(
    'spineHref',
  );
  @override
  late final GeneratedColumn<String> spineHref = GeneratedColumn<String>(
    'spine_href',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cfiRangeMeta = const VerificationMeta(
    'cfiRange',
  );
  @override
  late final GeneratedColumn<String> cfiRange = GeneratedColumn<String>(
    'cfi_range',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exactQuoteMeta = const VerificationMeta(
    'exactQuote',
  );
  @override
  late final GeneratedColumn<String> exactQuote = GeneratedColumn<String>(
    'exact_quote',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _prefixMeta = const VerificationMeta('prefix');
  @override
  late final GeneratedColumn<String> prefix = GeneratedColumn<String>(
    'prefix',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _suffixMeta = const VerificationMeta('suffix');
  @override
  late final GeneratedColumn<String> suffix = GeneratedColumn<String>(
    'suffix',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorArgbMeta = const VerificationMeta(
    'colorArgb',
  );
  @override
  late final GeneratedColumn<int> colorArgb = GeneratedColumn<int>(
    'color_argb',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _revisionMeta = const VerificationMeta(
    'revision',
  );
  @override
  late final GeneratedColumn<int> revision = GeneratedColumn<int>(
    'revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    documentVersionId,
    spineHref,
    cfiRange,
    exactQuote,
    prefix,
    suffix,
    colorArgb,
    note,
    revision,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'epub_text_annotations';
  @override
  VerificationContext validateIntegrity(
    Insertable<EpubTextAnnotationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('document_version_id')) {
      context.handle(
        _documentVersionIdMeta,
        documentVersionId.isAcceptableOrUnknown(
          data['document_version_id']!,
          _documentVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentVersionIdMeta);
    }
    if (data.containsKey('spine_href')) {
      context.handle(
        _spineHrefMeta,
        spineHref.isAcceptableOrUnknown(data['spine_href']!, _spineHrefMeta),
      );
    } else if (isInserting) {
      context.missing(_spineHrefMeta);
    }
    if (data.containsKey('cfi_range')) {
      context.handle(
        _cfiRangeMeta,
        cfiRange.isAcceptableOrUnknown(data['cfi_range']!, _cfiRangeMeta),
      );
    } else if (isInserting) {
      context.missing(_cfiRangeMeta);
    }
    if (data.containsKey('exact_quote')) {
      context.handle(
        _exactQuoteMeta,
        exactQuote.isAcceptableOrUnknown(data['exact_quote']!, _exactQuoteMeta),
      );
    } else if (isInserting) {
      context.missing(_exactQuoteMeta);
    }
    if (data.containsKey('prefix')) {
      context.handle(
        _prefixMeta,
        prefix.isAcceptableOrUnknown(data['prefix']!, _prefixMeta),
      );
    }
    if (data.containsKey('suffix')) {
      context.handle(
        _suffixMeta,
        suffix.isAcceptableOrUnknown(data['suffix']!, _suffixMeta),
      );
    }
    if (data.containsKey('color_argb')) {
      context.handle(
        _colorArgbMeta,
        colorArgb.isAcceptableOrUnknown(data['color_argb']!, _colorArgbMeta),
      );
    } else if (isInserting) {
      context.missing(_colorArgbMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('revision')) {
      context.handle(
        _revisionMeta,
        revision.isAcceptableOrUnknown(data['revision']!, _revisionMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EpubTextAnnotationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EpubTextAnnotationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      documentVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_version_id'],
      )!,
      spineHref: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}spine_href'],
      )!,
      cfiRange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cfi_range'],
      )!,
      exactQuote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exact_quote'],
      )!,
      prefix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prefix'],
      ),
      suffix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suffix'],
      ),
      colorArgb: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color_argb'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      revision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $EpubTextAnnotationsTable createAlias(String alias) {
    return $EpubTextAnnotationsTable(attachedDatabase, alias);
  }
}

class EpubTextAnnotationRow extends DataClass
    implements Insertable<EpubTextAnnotationRow> {
  final String id;
  final String documentVersionId;
  final String spineHref;
  final String cfiRange;
  final String exactQuote;
  final String? prefix;
  final String? suffix;
  final int colorArgb;
  final String? note;
  final int revision;
  final DateTime createdAt;
  final DateTime updatedAt;
  const EpubTextAnnotationRow({
    required this.id,
    required this.documentVersionId,
    required this.spineHref,
    required this.cfiRange,
    required this.exactQuote,
    this.prefix,
    this.suffix,
    required this.colorArgb,
    this.note,
    required this.revision,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['document_version_id'] = Variable<String>(documentVersionId);
    map['spine_href'] = Variable<String>(spineHref);
    map['cfi_range'] = Variable<String>(cfiRange);
    map['exact_quote'] = Variable<String>(exactQuote);
    if (!nullToAbsent || prefix != null) {
      map['prefix'] = Variable<String>(prefix);
    }
    if (!nullToAbsent || suffix != null) {
      map['suffix'] = Variable<String>(suffix);
    }
    map['color_argb'] = Variable<int>(colorArgb);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['revision'] = Variable<int>(revision);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  EpubTextAnnotationsCompanion toCompanion(bool nullToAbsent) {
    return EpubTextAnnotationsCompanion(
      id: Value(id),
      documentVersionId: Value(documentVersionId),
      spineHref: Value(spineHref),
      cfiRange: Value(cfiRange),
      exactQuote: Value(exactQuote),
      prefix: prefix == null && nullToAbsent
          ? const Value.absent()
          : Value(prefix),
      suffix: suffix == null && nullToAbsent
          ? const Value.absent()
          : Value(suffix),
      colorArgb: Value(colorArgb),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      revision: Value(revision),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory EpubTextAnnotationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EpubTextAnnotationRow(
      id: serializer.fromJson<String>(json['id']),
      documentVersionId: serializer.fromJson<String>(json['documentVersionId']),
      spineHref: serializer.fromJson<String>(json['spineHref']),
      cfiRange: serializer.fromJson<String>(json['cfiRange']),
      exactQuote: serializer.fromJson<String>(json['exactQuote']),
      prefix: serializer.fromJson<String?>(json['prefix']),
      suffix: serializer.fromJson<String?>(json['suffix']),
      colorArgb: serializer.fromJson<int>(json['colorArgb']),
      note: serializer.fromJson<String?>(json['note']),
      revision: serializer.fromJson<int>(json['revision']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'documentVersionId': serializer.toJson<String>(documentVersionId),
      'spineHref': serializer.toJson<String>(spineHref),
      'cfiRange': serializer.toJson<String>(cfiRange),
      'exactQuote': serializer.toJson<String>(exactQuote),
      'prefix': serializer.toJson<String?>(prefix),
      'suffix': serializer.toJson<String?>(suffix),
      'colorArgb': serializer.toJson<int>(colorArgb),
      'note': serializer.toJson<String?>(note),
      'revision': serializer.toJson<int>(revision),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  EpubTextAnnotationRow copyWith({
    String? id,
    String? documentVersionId,
    String? spineHref,
    String? cfiRange,
    String? exactQuote,
    Value<String?> prefix = const Value.absent(),
    Value<String?> suffix = const Value.absent(),
    int? colorArgb,
    Value<String?> note = const Value.absent(),
    int? revision,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => EpubTextAnnotationRow(
    id: id ?? this.id,
    documentVersionId: documentVersionId ?? this.documentVersionId,
    spineHref: spineHref ?? this.spineHref,
    cfiRange: cfiRange ?? this.cfiRange,
    exactQuote: exactQuote ?? this.exactQuote,
    prefix: prefix.present ? prefix.value : this.prefix,
    suffix: suffix.present ? suffix.value : this.suffix,
    colorArgb: colorArgb ?? this.colorArgb,
    note: note.present ? note.value : this.note,
    revision: revision ?? this.revision,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  EpubTextAnnotationRow copyWithCompanion(EpubTextAnnotationsCompanion data) {
    return EpubTextAnnotationRow(
      id: data.id.present ? data.id.value : this.id,
      documentVersionId: data.documentVersionId.present
          ? data.documentVersionId.value
          : this.documentVersionId,
      spineHref: data.spineHref.present ? data.spineHref.value : this.spineHref,
      cfiRange: data.cfiRange.present ? data.cfiRange.value : this.cfiRange,
      exactQuote: data.exactQuote.present
          ? data.exactQuote.value
          : this.exactQuote,
      prefix: data.prefix.present ? data.prefix.value : this.prefix,
      suffix: data.suffix.present ? data.suffix.value : this.suffix,
      colorArgb: data.colorArgb.present ? data.colorArgb.value : this.colorArgb,
      note: data.note.present ? data.note.value : this.note,
      revision: data.revision.present ? data.revision.value : this.revision,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EpubTextAnnotationRow(')
          ..write('id: $id, ')
          ..write('documentVersionId: $documentVersionId, ')
          ..write('spineHref: $spineHref, ')
          ..write('cfiRange: $cfiRange, ')
          ..write('exactQuote: $exactQuote, ')
          ..write('prefix: $prefix, ')
          ..write('suffix: $suffix, ')
          ..write('colorArgb: $colorArgb, ')
          ..write('note: $note, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    documentVersionId,
    spineHref,
    cfiRange,
    exactQuote,
    prefix,
    suffix,
    colorArgb,
    note,
    revision,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EpubTextAnnotationRow &&
          other.id == this.id &&
          other.documentVersionId == this.documentVersionId &&
          other.spineHref == this.spineHref &&
          other.cfiRange == this.cfiRange &&
          other.exactQuote == this.exactQuote &&
          other.prefix == this.prefix &&
          other.suffix == this.suffix &&
          other.colorArgb == this.colorArgb &&
          other.note == this.note &&
          other.revision == this.revision &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class EpubTextAnnotationsCompanion
    extends UpdateCompanion<EpubTextAnnotationRow> {
  final Value<String> id;
  final Value<String> documentVersionId;
  final Value<String> spineHref;
  final Value<String> cfiRange;
  final Value<String> exactQuote;
  final Value<String?> prefix;
  final Value<String?> suffix;
  final Value<int> colorArgb;
  final Value<String?> note;
  final Value<int> revision;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const EpubTextAnnotationsCompanion({
    this.id = const Value.absent(),
    this.documentVersionId = const Value.absent(),
    this.spineHref = const Value.absent(),
    this.cfiRange = const Value.absent(),
    this.exactQuote = const Value.absent(),
    this.prefix = const Value.absent(),
    this.suffix = const Value.absent(),
    this.colorArgb = const Value.absent(),
    this.note = const Value.absent(),
    this.revision = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EpubTextAnnotationsCompanion.insert({
    required String id,
    required String documentVersionId,
    required String spineHref,
    required String cfiRange,
    required String exactQuote,
    this.prefix = const Value.absent(),
    this.suffix = const Value.absent(),
    required int colorArgb,
    this.note = const Value.absent(),
    this.revision = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       documentVersionId = Value(documentVersionId),
       spineHref = Value(spineHref),
       cfiRange = Value(cfiRange),
       exactQuote = Value(exactQuote),
       colorArgb = Value(colorArgb),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<EpubTextAnnotationRow> custom({
    Expression<String>? id,
    Expression<String>? documentVersionId,
    Expression<String>? spineHref,
    Expression<String>? cfiRange,
    Expression<String>? exactQuote,
    Expression<String>? prefix,
    Expression<String>? suffix,
    Expression<int>? colorArgb,
    Expression<String>? note,
    Expression<int>? revision,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (documentVersionId != null) 'document_version_id': documentVersionId,
      if (spineHref != null) 'spine_href': spineHref,
      if (cfiRange != null) 'cfi_range': cfiRange,
      if (exactQuote != null) 'exact_quote': exactQuote,
      if (prefix != null) 'prefix': prefix,
      if (suffix != null) 'suffix': suffix,
      if (colorArgb != null) 'color_argb': colorArgb,
      if (note != null) 'note': note,
      if (revision != null) 'revision': revision,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EpubTextAnnotationsCompanion copyWith({
    Value<String>? id,
    Value<String>? documentVersionId,
    Value<String>? spineHref,
    Value<String>? cfiRange,
    Value<String>? exactQuote,
    Value<String?>? prefix,
    Value<String?>? suffix,
    Value<int>? colorArgb,
    Value<String?>? note,
    Value<int>? revision,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return EpubTextAnnotationsCompanion(
      id: id ?? this.id,
      documentVersionId: documentVersionId ?? this.documentVersionId,
      spineHref: spineHref ?? this.spineHref,
      cfiRange: cfiRange ?? this.cfiRange,
      exactQuote: exactQuote ?? this.exactQuote,
      prefix: prefix ?? this.prefix,
      suffix: suffix ?? this.suffix,
      colorArgb: colorArgb ?? this.colorArgb,
      note: note ?? this.note,
      revision: revision ?? this.revision,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (documentVersionId.present) {
      map['document_version_id'] = Variable<String>(documentVersionId.value);
    }
    if (spineHref.present) {
      map['spine_href'] = Variable<String>(spineHref.value);
    }
    if (cfiRange.present) {
      map['cfi_range'] = Variable<String>(cfiRange.value);
    }
    if (exactQuote.present) {
      map['exact_quote'] = Variable<String>(exactQuote.value);
    }
    if (prefix.present) {
      map['prefix'] = Variable<String>(prefix.value);
    }
    if (suffix.present) {
      map['suffix'] = Variable<String>(suffix.value);
    }
    if (colorArgb.present) {
      map['color_argb'] = Variable<int>(colorArgb.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (revision.present) {
      map['revision'] = Variable<int>(revision.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('EpubTextAnnotationsCompanion(')
          ..write('id: $id, ')
          ..write('documentVersionId: $documentVersionId, ')
          ..write('spineHref: $spineHref, ')
          ..write('cfiRange: $cfiRange, ')
          ..write('exactQuote: $exactQuote, ')
          ..write('prefix: $prefix, ')
          ..write('suffix: $suffix, ')
          ..write('colorArgb: $colorArgb, ')
          ..write('note: $note, ')
          ..write('revision: $revision, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StrokesTable extends Strokes with TableInfo<$StrokesTable, StrokeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StrokesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _strokeIdMeta = const VerificationMeta(
    'strokeId',
  );
  @override
  late final GeneratedColumn<String> strokeId = GeneratedColumn<String>(
    'stroke_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentVersionIdMeta = const VerificationMeta(
    'documentVersionId',
  );
  @override
  late final GeneratedColumn<String> documentVersionId =
      GeneratedColumn<String>(
        'document_version_id',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES document_versions (id) ON DELETE CASCADE',
        ),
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zIndexMeta = const VerificationMeta('zIndex');
  @override
  late final GeneratedColumn<int> zIndex = GeneratedColumn<int>(
    'z_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _strokeJsonMeta = const VerificationMeta(
    'strokeJson',
  );
  @override
  late final GeneratedColumn<String> strokeJson = GeneratedColumn<String>(
    'stroke_json',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    strokeId,
    documentVersionId,
    pageIndex,
    zIndex,
    strokeJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'strokes';
  @override
  VerificationContext validateIntegrity(
    Insertable<StrokeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('stroke_id')) {
      context.handle(
        _strokeIdMeta,
        strokeId.isAcceptableOrUnknown(data['stroke_id']!, _strokeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_strokeIdMeta);
    }
    if (data.containsKey('document_version_id')) {
      context.handle(
        _documentVersionIdMeta,
        documentVersionId.isAcceptableOrUnknown(
          data['document_version_id']!,
          _documentVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentVersionIdMeta);
    }
    if (data.containsKey('page_index')) {
      context.handle(
        _pageIndexMeta,
        pageIndex.isAcceptableOrUnknown(data['page_index']!, _pageIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_pageIndexMeta);
    }
    if (data.containsKey('z_index')) {
      context.handle(
        _zIndexMeta,
        zIndex.isAcceptableOrUnknown(data['z_index']!, _zIndexMeta),
      );
    } else if (isInserting) {
      context.missing(_zIndexMeta);
    }
    if (data.containsKey('stroke_json')) {
      context.handle(
        _strokeJsonMeta,
        strokeJson.isAcceptableOrUnknown(data['stroke_json']!, _strokeJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_strokeJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {strokeId};
  @override
  StrokeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StrokeRow(
      strokeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stroke_id'],
      )!,
      documentVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_version_id'],
      )!,
      pageIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}page_index'],
      )!,
      zIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}z_index'],
      )!,
      strokeJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stroke_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StrokesTable createAlias(String alias) {
    return $StrokesTable(attachedDatabase, alias);
  }
}

class StrokeRow extends DataClass implements Insertable<StrokeRow> {
  final String strokeId;
  final String documentVersionId;
  final int pageIndex;
  final int zIndex;
  final String strokeJson;
  final DateTime createdAt;
  const StrokeRow({
    required this.strokeId,
    required this.documentVersionId,
    required this.pageIndex,
    required this.zIndex,
    required this.strokeJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['stroke_id'] = Variable<String>(strokeId);
    map['document_version_id'] = Variable<String>(documentVersionId);
    map['page_index'] = Variable<int>(pageIndex);
    map['z_index'] = Variable<int>(zIndex);
    map['stroke_json'] = Variable<String>(strokeJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StrokesCompanion toCompanion(bool nullToAbsent) {
    return StrokesCompanion(
      strokeId: Value(strokeId),
      documentVersionId: Value(documentVersionId),
      pageIndex: Value(pageIndex),
      zIndex: Value(zIndex),
      strokeJson: Value(strokeJson),
      createdAt: Value(createdAt),
    );
  }

  factory StrokeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StrokeRow(
      strokeId: serializer.fromJson<String>(json['strokeId']),
      documentVersionId: serializer.fromJson<String>(json['documentVersionId']),
      pageIndex: serializer.fromJson<int>(json['pageIndex']),
      zIndex: serializer.fromJson<int>(json['zIndex']),
      strokeJson: serializer.fromJson<String>(json['strokeJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'strokeId': serializer.toJson<String>(strokeId),
      'documentVersionId': serializer.toJson<String>(documentVersionId),
      'pageIndex': serializer.toJson<int>(pageIndex),
      'zIndex': serializer.toJson<int>(zIndex),
      'strokeJson': serializer.toJson<String>(strokeJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StrokeRow copyWith({
    String? strokeId,
    String? documentVersionId,
    int? pageIndex,
    int? zIndex,
    String? strokeJson,
    DateTime? createdAt,
  }) => StrokeRow(
    strokeId: strokeId ?? this.strokeId,
    documentVersionId: documentVersionId ?? this.documentVersionId,
    pageIndex: pageIndex ?? this.pageIndex,
    zIndex: zIndex ?? this.zIndex,
    strokeJson: strokeJson ?? this.strokeJson,
    createdAt: createdAt ?? this.createdAt,
  );
  StrokeRow copyWithCompanion(StrokesCompanion data) {
    return StrokeRow(
      strokeId: data.strokeId.present ? data.strokeId.value : this.strokeId,
      documentVersionId: data.documentVersionId.present
          ? data.documentVersionId.value
          : this.documentVersionId,
      pageIndex: data.pageIndex.present ? data.pageIndex.value : this.pageIndex,
      zIndex: data.zIndex.present ? data.zIndex.value : this.zIndex,
      strokeJson: data.strokeJson.present
          ? data.strokeJson.value
          : this.strokeJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StrokeRow(')
          ..write('strokeId: $strokeId, ')
          ..write('documentVersionId: $documentVersionId, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('zIndex: $zIndex, ')
          ..write('strokeJson: $strokeJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    strokeId,
    documentVersionId,
    pageIndex,
    zIndex,
    strokeJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StrokeRow &&
          other.strokeId == this.strokeId &&
          other.documentVersionId == this.documentVersionId &&
          other.pageIndex == this.pageIndex &&
          other.zIndex == this.zIndex &&
          other.strokeJson == this.strokeJson &&
          other.createdAt == this.createdAt);
}

class StrokesCompanion extends UpdateCompanion<StrokeRow> {
  final Value<String> strokeId;
  final Value<String> documentVersionId;
  final Value<int> pageIndex;
  final Value<int> zIndex;
  final Value<String> strokeJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const StrokesCompanion({
    this.strokeId = const Value.absent(),
    this.documentVersionId = const Value.absent(),
    this.pageIndex = const Value.absent(),
    this.zIndex = const Value.absent(),
    this.strokeJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StrokesCompanion.insert({
    required String strokeId,
    required String documentVersionId,
    required int pageIndex,
    required int zIndex,
    required String strokeJson,
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  }) : strokeId = Value(strokeId),
       documentVersionId = Value(documentVersionId),
       pageIndex = Value(pageIndex),
       zIndex = Value(zIndex),
       strokeJson = Value(strokeJson),
       createdAt = Value(createdAt);
  static Insertable<StrokeRow> custom({
    Expression<String>? strokeId,
    Expression<String>? documentVersionId,
    Expression<int>? pageIndex,
    Expression<int>? zIndex,
    Expression<String>? strokeJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (strokeId != null) 'stroke_id': strokeId,
      if (documentVersionId != null) 'document_version_id': documentVersionId,
      if (pageIndex != null) 'page_index': pageIndex,
      if (zIndex != null) 'z_index': zIndex,
      if (strokeJson != null) 'stroke_json': strokeJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StrokesCompanion copyWith({
    Value<String>? strokeId,
    Value<String>? documentVersionId,
    Value<int>? pageIndex,
    Value<int>? zIndex,
    Value<String>? strokeJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return StrokesCompanion(
      strokeId: strokeId ?? this.strokeId,
      documentVersionId: documentVersionId ?? this.documentVersionId,
      pageIndex: pageIndex ?? this.pageIndex,
      zIndex: zIndex ?? this.zIndex,
      strokeJson: strokeJson ?? this.strokeJson,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (strokeId.present) {
      map['stroke_id'] = Variable<String>(strokeId.value);
    }
    if (documentVersionId.present) {
      map['document_version_id'] = Variable<String>(documentVersionId.value);
    }
    if (pageIndex.present) {
      map['page_index'] = Variable<int>(pageIndex.value);
    }
    if (zIndex.present) {
      map['z_index'] = Variable<int>(zIndex.value);
    }
    if (strokeJson.present) {
      map['stroke_json'] = Variable<String>(strokeJson.value);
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
    return (StringBuffer('StrokesCompanion(')
          ..write('strokeId: $strokeId, ')
          ..write('documentVersionId: $documentVersionId, ')
          ..write('pageIndex: $pageIndex, ')
          ..write('zIndex: $zIndex, ')
          ..write('strokeJson: $strokeJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ReaderDatabase extends GeneratedDatabase {
  _$ReaderDatabase(QueryExecutor e) : super(e);
  $ReaderDatabaseManager get managers => $ReaderDatabaseManager(this);
  late final $DocumentsTable documents = $DocumentsTable(this);
  late final $DocumentVersionsTable documentVersions = $DocumentVersionsTable(
    this,
  );
  late final $LibraryAssetsTable libraryAssets = $LibraryAssetsTable(this);
  late final $PageGeometriesTable pageGeometries = $PageGeometriesTable(this);
  late final $ReadingStatesTable readingStates = $ReadingStatesTable(this);
  late final $EpubReadingStatesTable epubReadingStates =
      $EpubReadingStatesTable(this);
  late final $EpubTextAnnotationsTable epubTextAnnotations =
      $EpubTextAnnotationsTable(this);
  late final $StrokesTable strokes = $StrokesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    documents,
    documentVersions,
    libraryAssets,
    pageGeometries,
    readingStates,
    epubReadingStates,
    epubTextAnnotations,
    strokes,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'documents',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('document_versions', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'document_versions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('page_geometries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'document_versions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reading_states', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'document_versions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('epub_reading_states', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'document_versions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('epub_text_annotations', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'document_versions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('strokes', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$DocumentsTableCreateCompanionBuilder = DocumentsCompanion Function({
  required String id,
  required String title,
  required String format,
  required DateTime createdAt,
  required DateTime updatedAt,
  Value<int> rowid,
});
typedef $$DocumentsTableUpdateCompanionBuilder = DocumentsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<String> format,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$DocumentsTableReferences
    extends BaseReferences<_$ReaderDatabase, $DocumentsTable, Document> {
  $$DocumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DocumentVersionsTable, List<DocumentVersion>>
  _documentVersionsRefsTable(_$ReaderDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.documentVersions,
        aliasName: 'documents__id__document_versions__document_id',
      );

  $$DocumentVersionsTableProcessedTableManager get documentVersionsRefs {
    final manager = $$DocumentVersionsTableTableManager(
      $_db,
      $_db.documentVersions,
    ).filter((f) => f.documentId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _documentVersionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DocumentsTableFilterComposer
    extends Composer<_$ReaderDatabase, $DocumentsTable> {
  $$DocumentsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> documentVersionsRefs(
    Expression<bool> Function($$DocumentVersionsTableFilterComposer f) f,
  ) {
    final $$DocumentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableOrderingComposer
    extends Composer<_$ReaderDatabase, $DocumentsTable> {
  $$DocumentsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DocumentsTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $DocumentsTable> {
  $$DocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> documentVersionsRefs<T extends Object>(
    Expression<T> Function($$DocumentVersionsTableAnnotationComposer a) f,
  ) {
    final $$DocumentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.documentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentsTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $DocumentsTable,
          Document,
          $$DocumentsTableFilterComposer,
          $$DocumentsTableOrderingComposer,
          $$DocumentsTableAnnotationComposer,
          $$DocumentsTableCreateCompanionBuilder,
          $$DocumentsTableUpdateCompanionBuilder,
          (Document, $$DocumentsTableReferences),
          Document,
          PrefetchHooks Function({bool documentVersionsRefs})
        > {
  $$DocumentsTableTableManager(_$ReaderDatabase db, $DocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentsCompanion(
                id: id,
                title: title,
                format: format,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String format,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DocumentsCompanion.insert(
                id: id,
                title: title,
                format: format,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentsTable, Document>(table),
                  $$DocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentVersionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (documentVersionsRefs) db.documentVersions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (documentVersionsRefs)
                    await $_getPrefetchedDataByColumns<
                      Document,
                      $DocumentsTable,
                      DocumentVersion,
                      $DocumentVersionsTable
                    >(
                      currentTable: table,
                      referencedTable: $$DocumentsTableReferences
                          ._documentVersionsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$DocumentsTableReferences(
                            db,
                            table,
                            p0,
                          ).documentVersionsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'document_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $DocumentsTable,
      Document,
      $$DocumentsTableFilterComposer,
      $$DocumentsTableOrderingComposer,
      $$DocumentsTableAnnotationComposer,
      $$DocumentsTableCreateCompanionBuilder,
      $$DocumentsTableUpdateCompanionBuilder,
      (Document, $$DocumentsTableReferences),
      Document,
      PrefetchHooks Function({bool documentVersionsRefs})
    >;
typedef $$DocumentVersionsTableCreateCompanionBuilder =
    DocumentVersionsCompanion Function({
      required String id,
      required String documentId,
      required String sha256,
      required int sizeBytes,
      required String format,
      required int pageCount,
      required String storedPath,
      required String importerVersion,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$DocumentVersionsTableUpdateCompanionBuilder =
    DocumentVersionsCompanion Function({
      Value<String> id,
      Value<String> documentId,
      Value<String> sha256,
      Value<int> sizeBytes,
      Value<String> format,
      Value<int> pageCount,
      Value<String> storedPath,
      Value<String> importerVersion,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$DocumentVersionsTableReferences
    extends
        BaseReferences<
          _$ReaderDatabase,
          $DocumentVersionsTable,
          DocumentVersion
        > {
  $$DocumentVersionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentsTable _documentIdTable(_$ReaderDatabase db) =>
      db.documents.createAlias('document_versions__document_id__documents__id');

  $$DocumentsTableProcessedTableManager get documentId {
    final $_column = $_itemColumn<String>('document_id')!;

    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$PageGeometriesTable, List<PageGeometryRow>>
  _pageGeometriesRefsTable(_$ReaderDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.pageGeometries,
        aliasName:
            'document_versions__id__page_geometries__document_version_id',
      );

  $$PageGeometriesTableProcessedTableManager get pageGeometriesRefs {
    final manager = $$PageGeometriesTableTableManager($_db, $_db.pageGeometries)
        .filter(
          (f) => f.documentVersionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_pageGeometriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ReadingStatesTable, List<ReadingState>>
  _readingStatesRefsTable(_$ReaderDatabase db) => MultiTypedResultKey.fromTable(
    db.readingStates,
    aliasName: 'document_versions__id__reading_states__document_version_id',
  );

  $$ReadingStatesTableProcessedTableManager get readingStatesRefs {
    final manager = $$ReadingStatesTableTableManager($_db, $_db.readingStates)
        .filter(
          (f) => f.documentVersionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_readingStatesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EpubReadingStatesTable, List<EpubReadingStateRow>>
  _epubReadingStatesRefsTable(_$ReaderDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.epubReadingStates,
        aliasName:
            'document_versions__id__epub_reading_states__document_version_id',
      );

  $$EpubReadingStatesTableProcessedTableManager get epubReadingStatesRefs {
    final manager =
        $$EpubReadingStatesTableTableManager(
          $_db,
          $_db.epubReadingStates,
        ).filter(
          (f) => f.documentVersionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _epubReadingStatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $EpubTextAnnotationsTable,
    List<EpubTextAnnotationRow>
  >
  _epubTextAnnotationsRefsTable(_$ReaderDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.epubTextAnnotations,
        aliasName:
            'document_versions__id__epub_text_annotations__document_version_id',
      );

  $$EpubTextAnnotationsTableProcessedTableManager get epubTextAnnotationsRefs {
    final manager =
        $$EpubTextAnnotationsTableTableManager(
          $_db,
          $_db.epubTextAnnotations,
        ).filter(
          (f) => f.documentVersionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _epubTextAnnotationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StrokesTable, List<StrokeRow>> _strokesRefsTable(
    _$ReaderDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.strokes,
    aliasName: 'document_versions__id__strokes__document_version_id',
  );

  $$StrokesTableProcessedTableManager get strokesRefs {
    final manager = $$StrokesTableTableManager($_db, $_db.strokes).filter(
      (f) => f.documentVersionId.id.sqlEquals($_itemColumn<String>('id')!),
    );

    final cache = $_typedResult.readTableOrNull(_strokesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DocumentVersionsTableFilterComposer
    extends Composer<_$ReaderDatabase, $DocumentVersionsTable> {
  $$DocumentVersionsTableFilterComposer({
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

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get storedPath => $composableBuilder(
    column: $table.storedPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get importerVersion => $composableBuilder(
    column: $table.importerVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentsTableFilterComposer get documentId {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> pageGeometriesRefs(
    Expression<bool> Function($$PageGeometriesTableFilterComposer f) f,
  ) {
    final $$PageGeometriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pageGeometries,
      getReferencedColumn: (t) => t.documentVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PageGeometriesTableFilterComposer(
            $db: $db,
            $table: $db.pageGeometries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> readingStatesRefs(
    Expression<bool> Function($$ReadingStatesTableFilterComposer f) f,
  ) {
    final $$ReadingStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingStates,
      getReferencedColumn: (t) => t.documentVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingStatesTableFilterComposer(
            $db: $db,
            $table: $db.readingStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> epubReadingStatesRefs(
    Expression<bool> Function($$EpubReadingStatesTableFilterComposer f) f,
  ) {
    final $$EpubReadingStatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.epubReadingStates,
      getReferencedColumn: (t) => t.documentVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpubReadingStatesTableFilterComposer(
            $db: $db,
            $table: $db.epubReadingStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> epubTextAnnotationsRefs(
    Expression<bool> Function($$EpubTextAnnotationsTableFilterComposer f) f,
  ) {
    final $$EpubTextAnnotationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.epubTextAnnotations,
      getReferencedColumn: (t) => t.documentVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EpubTextAnnotationsTableFilterComposer(
            $db: $db,
            $table: $db.epubTextAnnotations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> strokesRefs(
    Expression<bool> Function($$StrokesTableFilterComposer f) f,
  ) {
    final $$StrokesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.strokes,
      getReferencedColumn: (t) => t.documentVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StrokesTableFilterComposer(
            $db: $db,
            $table: $db.strokes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentVersionsTableOrderingComposer
    extends Composer<_$ReaderDatabase, $DocumentVersionsTable> {
  $$DocumentVersionsTableOrderingComposer({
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

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get format => $composableBuilder(
    column: $table.format,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageCount => $composableBuilder(
    column: $table.pageCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get storedPath => $composableBuilder(
    column: $table.storedPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get importerVersion => $composableBuilder(
    column: $table.importerVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentsTableOrderingComposer get documentId {
    final $$DocumentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableOrderingComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentVersionsTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $DocumentVersionsTable> {
  $$DocumentVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<String> get format =>
      $composableBuilder(column: $table.format, builder: (column) => column);

  GeneratedColumn<int> get pageCount =>
      $composableBuilder(column: $table.pageCount, builder: (column) => column);

  GeneratedColumn<String> get storedPath => $composableBuilder(
    column: $table.storedPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get importerVersion => $composableBuilder(
    column: $table.importerVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DocumentsTableAnnotationComposer get documentId {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentId,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> pageGeometriesRefs<T extends Object>(
    Expression<T> Function($$PageGeometriesTableAnnotationComposer a) f,
  ) {
    final $$PageGeometriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.pageGeometries,
      getReferencedColumn: (t) => t.documentVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PageGeometriesTableAnnotationComposer(
            $db: $db,
            $table: $db.pageGeometries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> readingStatesRefs<T extends Object>(
    Expression<T> Function($$ReadingStatesTableAnnotationComposer a) f,
  ) {
    final $$ReadingStatesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.readingStates,
      getReferencedColumn: (t) => t.documentVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReadingStatesTableAnnotationComposer(
            $db: $db,
            $table: $db.readingStates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> epubReadingStatesRefs<T extends Object>(
    Expression<T> Function($$EpubReadingStatesTableAnnotationComposer a) f,
  ) {
    final $$EpubReadingStatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.epubReadingStates,
          getReferencedColumn: (t) => t.documentVersionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EpubReadingStatesTableAnnotationComposer(
                $db: $db,
                $table: $db.epubReadingStates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> epubTextAnnotationsRefs<T extends Object>(
    Expression<T> Function($$EpubTextAnnotationsTableAnnotationComposer a) f,
  ) {
    final $$EpubTextAnnotationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.epubTextAnnotations,
          getReferencedColumn: (t) => t.documentVersionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EpubTextAnnotationsTableAnnotationComposer(
                $db: $db,
                $table: $db.epubTextAnnotations,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> strokesRefs<T extends Object>(
    Expression<T> Function($$StrokesTableAnnotationComposer a) f,
  ) {
    final $$StrokesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.strokes,
      getReferencedColumn: (t) => t.documentVersionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StrokesTableAnnotationComposer(
            $db: $db,
            $table: $db.strokes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DocumentVersionsTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $DocumentVersionsTable,
          DocumentVersion,
          $$DocumentVersionsTableFilterComposer,
          $$DocumentVersionsTableOrderingComposer,
          $$DocumentVersionsTableAnnotationComposer,
          $$DocumentVersionsTableCreateCompanionBuilder,
          $$DocumentVersionsTableUpdateCompanionBuilder,
          (DocumentVersion, $$DocumentVersionsTableReferences),
          DocumentVersion,
          PrefetchHooks Function({
            bool documentId,
            bool pageGeometriesRefs,
            bool readingStatesRefs,
            bool epubReadingStatesRefs,
            bool epubTextAnnotationsRefs,
            bool strokesRefs,
          })
        > {
  $$DocumentVersionsTableTableManager(
    _$ReaderDatabase db,
    $DocumentVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentVersionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentVersionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentVersionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> documentId = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<String> format = const Value.absent(),
                Value<int> pageCount = const Value.absent(),
                Value<String> storedPath = const Value.absent(),
                Value<String> importerVersion = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentVersionsCompanion(
                id: id,
                documentId: documentId,
                sha256: sha256,
                sizeBytes: sizeBytes,
                format: format,
                pageCount: pageCount,
                storedPath: storedPath,
                importerVersion: importerVersion,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String documentId,
                required String sha256,
                required int sizeBytes,
                required String format,
                required int pageCount,
                required String storedPath,
                required String importerVersion,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => DocumentVersionsCompanion.insert(
                id: id,
                documentId: documentId,
                sha256: sha256,
                sizeBytes: sizeBytes,
                format: format,
                pageCount: pageCount,
                storedPath: storedPath,
                importerVersion: importerVersion,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentVersionsTable, DocumentVersion>(table),
                  $$DocumentVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                documentId = false,
                pageGeometriesRefs = false,
                readingStatesRefs = false,
                epubReadingStatesRefs = false,
                epubTextAnnotationsRefs = false,
                strokesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (pageGeometriesRefs) db.pageGeometries,
                    if (readingStatesRefs) db.readingStates,
                    if (epubReadingStatesRefs) db.epubReadingStates,
                    if (epubTextAnnotationsRefs) db.epubTextAnnotations,
                    if (strokesRefs) db.strokes,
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
                        if (documentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.documentId,
                            referencedTable: $$DocumentVersionsTableReferences
                                ._documentIdTable(db),
                            referencedColumn: $$DocumentVersionsTableReferences
                                ._documentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (pageGeometriesRefs)
                        await $_getPrefetchedDataByColumns<
                          DocumentVersion,
                          $DocumentVersionsTable,
                          PageGeometryRow,
                          $PageGeometriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentVersionsTableReferences
                              ._pageGeometriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentVersionsTableReferences(
                                db,
                                table,
                                p0,
                              ).pageGeometriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'document_version_id',
                          typedResults: items,
                        ),
                      if (readingStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          DocumentVersion,
                          $DocumentVersionsTable,
                          ReadingState,
                          $ReadingStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentVersionsTableReferences
                              ._readingStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentVersionsTableReferences(
                                db,
                                table,
                                p0,
                              ).readingStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'document_version_id',
                          typedResults: items,
                        ),
                      if (epubReadingStatesRefs)
                        await $_getPrefetchedDataByColumns<
                          DocumentVersion,
                          $DocumentVersionsTable,
                          EpubReadingStateRow,
                          $EpubReadingStatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentVersionsTableReferences
                              ._epubReadingStatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentVersionsTableReferences(
                                db,
                                table,
                                p0,
                              ).epubReadingStatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'document_version_id',
                          typedResults: items,
                        ),
                      if (epubTextAnnotationsRefs)
                        await $_getPrefetchedDataByColumns<
                          DocumentVersion,
                          $DocumentVersionsTable,
                          EpubTextAnnotationRow,
                          $EpubTextAnnotationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentVersionsTableReferences
                              ._epubTextAnnotationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentVersionsTableReferences(
                                db,
                                table,
                                p0,
                              ).epubTextAnnotationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'document_version_id',
                          typedResults: items,
                        ),
                      if (strokesRefs)
                        await $_getPrefetchedDataByColumns<
                          DocumentVersion,
                          $DocumentVersionsTable,
                          StrokeRow,
                          $StrokesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DocumentVersionsTableReferences
                              ._strokesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DocumentVersionsTableReferences(
                                db,
                                table,
                                p0,
                              ).strokesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'document_version_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DocumentVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $DocumentVersionsTable,
      DocumentVersion,
      $$DocumentVersionsTableFilterComposer,
      $$DocumentVersionsTableOrderingComposer,
      $$DocumentVersionsTableAnnotationComposer,
      $$DocumentVersionsTableCreateCompanionBuilder,
      $$DocumentVersionsTableUpdateCompanionBuilder,
      (DocumentVersion, $$DocumentVersionsTableReferences),
      DocumentVersion,
      PrefetchHooks Function({
        bool documentId,
        bool pageGeometriesRefs,
        bool readingStatesRefs,
        bool epubReadingStatesRefs,
        bool epubTextAnnotationsRefs,
        bool strokesRefs,
      })
    >;
typedef $$LibraryAssetsTableCreateCompanionBuilder =
    LibraryAssetsCompanion Function({
      required String id,
      required String sha256,
      required String relativePath,
      required String mediaType,
      required int sizeBytes,
      required DateTime createdAt,
      Value<int> rowid,
    });
typedef $$LibraryAssetsTableUpdateCompanionBuilder =
    LibraryAssetsCompanion Function({
      Value<String> id,
      Value<String> sha256,
      Value<String> relativePath,
      Value<String> mediaType,
      Value<int> sizeBytes,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$LibraryAssetsTableFilterComposer
    extends Composer<_$ReaderDatabase, $LibraryAssetsTable> {
  $$LibraryAssetsTableFilterComposer({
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

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LibraryAssetsTableOrderingComposer
    extends Composer<_$ReaderDatabase, $LibraryAssetsTable> {
  $$LibraryAssetsTableOrderingComposer({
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

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LibraryAssetsTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $LibraryAssetsTable> {
  $$LibraryAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$LibraryAssetsTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $LibraryAssetsTable,
          LibraryAsset,
          $$LibraryAssetsTableFilterComposer,
          $$LibraryAssetsTableOrderingComposer,
          $$LibraryAssetsTableAnnotationComposer,
          $$LibraryAssetsTableCreateCompanionBuilder,
          $$LibraryAssetsTableUpdateCompanionBuilder,
          (
            LibraryAsset,
            BaseReferences<_$ReaderDatabase, $LibraryAssetsTable, LibraryAsset>,
          ),
          LibraryAsset,
          PrefetchHooks Function()
        > {
  $$LibraryAssetsTableTableManager(
    _$ReaderDatabase db,
    $LibraryAssetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LibraryAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LibraryAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LibraryAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<int> sizeBytes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LibraryAssetsCompanion(
                id: id,
                sha256: sha256,
                relativePath: relativePath,
                mediaType: mediaType,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String sha256,
                required String relativePath,
                required String mediaType,
                required int sizeBytes,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => LibraryAssetsCompanion.insert(
                id: id,
                sha256: sha256,
                relativePath: relativePath,
                mediaType: mediaType,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LibraryAssetsTable, LibraryAsset>(table),
                  BaseReferences<
                    _$ReaderDatabase,
                    $LibraryAssetsTable,
                    LibraryAsset
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LibraryAssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $LibraryAssetsTable,
      LibraryAsset,
      $$LibraryAssetsTableFilterComposer,
      $$LibraryAssetsTableOrderingComposer,
      $$LibraryAssetsTableAnnotationComposer,
      $$LibraryAssetsTableCreateCompanionBuilder,
      $$LibraryAssetsTableUpdateCompanionBuilder,
      (
        LibraryAsset,
        BaseReferences<_$ReaderDatabase, $LibraryAssetsTable, LibraryAsset>,
      ),
      LibraryAsset,
      PrefetchHooks Function()
    >;
typedef $$PageGeometriesTableCreateCompanionBuilder =
    PageGeometriesCompanion Function({
      required String documentVersionId,
      required int pageIndex,
      required double mediaLeft,
      required double mediaBottom,
      required double mediaRight,
      required double mediaTop,
      required double cropLeft,
      required double cropBottom,
      required double cropRight,
      required double cropTop,
      required int rotationDegrees,
      required double userUnit,
      Value<int> rowid,
    });
typedef $$PageGeometriesTableUpdateCompanionBuilder =
    PageGeometriesCompanion Function({
      Value<String> documentVersionId,
      Value<int> pageIndex,
      Value<double> mediaLeft,
      Value<double> mediaBottom,
      Value<double> mediaRight,
      Value<double> mediaTop,
      Value<double> cropLeft,
      Value<double> cropBottom,
      Value<double> cropRight,
      Value<double> cropTop,
      Value<int> rotationDegrees,
      Value<double> userUnit,
      Value<int> rowid,
    });

final class $$PageGeometriesTableReferences
    extends
        BaseReferences<
          _$ReaderDatabase,
          $PageGeometriesTable,
          PageGeometryRow
        > {
  $$PageGeometriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentVersionsTable _documentVersionIdTable(_$ReaderDatabase db) =>
      db.documentVersions.createAlias(
        'page_geometries__document_version_id__document_versions__id',
      );

  $$DocumentVersionsTableProcessedTableManager get documentVersionId {
    final $_column = $_itemColumn<String>('document_version_id')!;

    final manager = $$DocumentVersionsTableTableManager(
      $_db,
      $_db.documentVersions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentVersionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PageGeometriesTableFilterComposer
    extends Composer<_$ReaderDatabase, $PageGeometriesTable> {
  $$PageGeometriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mediaLeft => $composableBuilder(
    column: $table.mediaLeft,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mediaBottom => $composableBuilder(
    column: $table.mediaBottom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mediaRight => $composableBuilder(
    column: $table.mediaRight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mediaTop => $composableBuilder(
    column: $table.mediaTop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cropLeft => $composableBuilder(
    column: $table.cropLeft,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cropBottom => $composableBuilder(
    column: $table.cropBottom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cropRight => $composableBuilder(
    column: $table.cropRight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cropTop => $composableBuilder(
    column: $table.cropTop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rotationDegrees => $composableBuilder(
    column: $table.rotationDegrees,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get userUnit => $composableBuilder(
    column: $table.userUnit,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentVersionsTableFilterComposer get documentVersionId {
    final $$DocumentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PageGeometriesTableOrderingComposer
    extends Composer<_$ReaderDatabase, $PageGeometriesTable> {
  $$PageGeometriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mediaLeft => $composableBuilder(
    column: $table.mediaLeft,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mediaBottom => $composableBuilder(
    column: $table.mediaBottom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mediaRight => $composableBuilder(
    column: $table.mediaRight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mediaTop => $composableBuilder(
    column: $table.mediaTop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cropLeft => $composableBuilder(
    column: $table.cropLeft,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cropBottom => $composableBuilder(
    column: $table.cropBottom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cropRight => $composableBuilder(
    column: $table.cropRight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cropTop => $composableBuilder(
    column: $table.cropTop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rotationDegrees => $composableBuilder(
    column: $table.rotationDegrees,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get userUnit => $composableBuilder(
    column: $table.userUnit,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentVersionsTableOrderingComposer get documentVersionId {
    final $$DocumentVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PageGeometriesTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $PageGeometriesTable> {
  $$PageGeometriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get pageIndex =>
      $composableBuilder(column: $table.pageIndex, builder: (column) => column);

  GeneratedColumn<double> get mediaLeft =>
      $composableBuilder(column: $table.mediaLeft, builder: (column) => column);

  GeneratedColumn<double> get mediaBottom => $composableBuilder(
    column: $table.mediaBottom,
    builder: (column) => column,
  );

  GeneratedColumn<double> get mediaRight => $composableBuilder(
    column: $table.mediaRight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get mediaTop =>
      $composableBuilder(column: $table.mediaTop, builder: (column) => column);

  GeneratedColumn<double> get cropLeft =>
      $composableBuilder(column: $table.cropLeft, builder: (column) => column);

  GeneratedColumn<double> get cropBottom => $composableBuilder(
    column: $table.cropBottom,
    builder: (column) => column,
  );

  GeneratedColumn<double> get cropRight =>
      $composableBuilder(column: $table.cropRight, builder: (column) => column);

  GeneratedColumn<double> get cropTop =>
      $composableBuilder(column: $table.cropTop, builder: (column) => column);

  GeneratedColumn<int> get rotationDegrees => $composableBuilder(
    column: $table.rotationDegrees,
    builder: (column) => column,
  );

  GeneratedColumn<double> get userUnit =>
      $composableBuilder(column: $table.userUnit, builder: (column) => column);

  $$DocumentVersionsTableAnnotationComposer get documentVersionId {
    final $$DocumentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PageGeometriesTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $PageGeometriesTable,
          PageGeometryRow,
          $$PageGeometriesTableFilterComposer,
          $$PageGeometriesTableOrderingComposer,
          $$PageGeometriesTableAnnotationComposer,
          $$PageGeometriesTableCreateCompanionBuilder,
          $$PageGeometriesTableUpdateCompanionBuilder,
          (PageGeometryRow, $$PageGeometriesTableReferences),
          PageGeometryRow,
          PrefetchHooks Function({bool documentVersionId})
        > {
  $$PageGeometriesTableTableManager(
    _$ReaderDatabase db,
    $PageGeometriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PageGeometriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PageGeometriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PageGeometriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> documentVersionId = const Value.absent(),
                Value<int> pageIndex = const Value.absent(),
                Value<double> mediaLeft = const Value.absent(),
                Value<double> mediaBottom = const Value.absent(),
                Value<double> mediaRight = const Value.absent(),
                Value<double> mediaTop = const Value.absent(),
                Value<double> cropLeft = const Value.absent(),
                Value<double> cropBottom = const Value.absent(),
                Value<double> cropRight = const Value.absent(),
                Value<double> cropTop = const Value.absent(),
                Value<int> rotationDegrees = const Value.absent(),
                Value<double> userUnit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PageGeometriesCompanion(
                documentVersionId: documentVersionId,
                pageIndex: pageIndex,
                mediaLeft: mediaLeft,
                mediaBottom: mediaBottom,
                mediaRight: mediaRight,
                mediaTop: mediaTop,
                cropLeft: cropLeft,
                cropBottom: cropBottom,
                cropRight: cropRight,
                cropTop: cropTop,
                rotationDegrees: rotationDegrees,
                userUnit: userUnit,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String documentVersionId,
                required int pageIndex,
                required double mediaLeft,
                required double mediaBottom,
                required double mediaRight,
                required double mediaTop,
                required double cropLeft,
                required double cropBottom,
                required double cropRight,
                required double cropTop,
                required int rotationDegrees,
                required double userUnit,
                Value<int> rowid = const Value.absent(),
              }) => PageGeometriesCompanion.insert(
                documentVersionId: documentVersionId,
                pageIndex: pageIndex,
                mediaLeft: mediaLeft,
                mediaBottom: mediaBottom,
                mediaRight: mediaRight,
                mediaTop: mediaTop,
                cropLeft: cropLeft,
                cropBottom: cropBottom,
                cropRight: cropRight,
                cropTop: cropTop,
                rotationDegrees: rotationDegrees,
                userUnit: userUnit,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PageGeometriesTable, PageGeometryRow>(table),
                  $$PageGeometriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentVersionId = false}) {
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
                    if (documentVersionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentVersionId,
                        referencedTable: $$PageGeometriesTableReferences
                            ._documentVersionIdTable(db),
                        referencedColumn: $$PageGeometriesTableReferences
                            ._documentVersionIdTable(db)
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

typedef $$PageGeometriesTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $PageGeometriesTable,
      PageGeometryRow,
      $$PageGeometriesTableFilterComposer,
      $$PageGeometriesTableOrderingComposer,
      $$PageGeometriesTableAnnotationComposer,
      $$PageGeometriesTableCreateCompanionBuilder,
      $$PageGeometriesTableUpdateCompanionBuilder,
      (PageGeometryRow, $$PageGeometriesTableReferences),
      PageGeometryRow,
      PrefetchHooks Function({bool documentVersionId})
    >;
typedef $$ReadingStatesTableCreateCompanionBuilder =
    ReadingStatesCompanion Function({
      required String documentVersionId,
      required int pageIndex,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$ReadingStatesTableUpdateCompanionBuilder =
    ReadingStatesCompanion Function({
      Value<String> documentVersionId,
      Value<int> pageIndex,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$ReadingStatesTableReferences
    extends
        BaseReferences<_$ReaderDatabase, $ReadingStatesTable, ReadingState> {
  $$ReadingStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentVersionsTable _documentVersionIdTable(_$ReaderDatabase db) =>
      db.documentVersions.createAlias(
        'reading_states__document_version_id__document_versions__id',
      );

  $$DocumentVersionsTableProcessedTableManager get documentVersionId {
    final $_column = $_itemColumn<String>('document_version_id')!;

    final manager = $$DocumentVersionsTableTableManager(
      $_db,
      $_db.documentVersions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentVersionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReadingStatesTableFilterComposer
    extends Composer<_$ReaderDatabase, $ReadingStatesTable> {
  $$ReadingStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentVersionsTableFilterComposer get documentVersionId {
    final $$DocumentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingStatesTableOrderingComposer
    extends Composer<_$ReaderDatabase, $ReadingStatesTable> {
  $$ReadingStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentVersionsTableOrderingComposer get documentVersionId {
    final $$DocumentVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingStatesTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $ReadingStatesTable> {
  $$ReadingStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get pageIndex =>
      $composableBuilder(column: $table.pageIndex, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$DocumentVersionsTableAnnotationComposer get documentVersionId {
    final $$DocumentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReadingStatesTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $ReadingStatesTable,
          ReadingState,
          $$ReadingStatesTableFilterComposer,
          $$ReadingStatesTableOrderingComposer,
          $$ReadingStatesTableAnnotationComposer,
          $$ReadingStatesTableCreateCompanionBuilder,
          $$ReadingStatesTableUpdateCompanionBuilder,
          (ReadingState, $$ReadingStatesTableReferences),
          ReadingState,
          PrefetchHooks Function({bool documentVersionId})
        > {
  $$ReadingStatesTableTableManager(
    _$ReaderDatabase db,
    $ReadingStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReadingStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReadingStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReadingStatesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> documentVersionId = const Value.absent(),
                Value<int> pageIndex = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReadingStatesCompanion(
                documentVersionId: documentVersionId,
                pageIndex: pageIndex,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String documentVersionId,
                required int pageIndex,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => ReadingStatesCompanion.insert(
                documentVersionId: documentVersionId,
                pageIndex: pageIndex,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReadingStatesTable, ReadingState>(table),
                  $$ReadingStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentVersionId = false}) {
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
                    if (documentVersionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentVersionId,
                        referencedTable: $$ReadingStatesTableReferences
                            ._documentVersionIdTable(db),
                        referencedColumn: $$ReadingStatesTableReferences
                            ._documentVersionIdTable(db)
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

typedef $$ReadingStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $ReadingStatesTable,
      ReadingState,
      $$ReadingStatesTableFilterComposer,
      $$ReadingStatesTableOrderingComposer,
      $$ReadingStatesTableAnnotationComposer,
      $$ReadingStatesTableCreateCompanionBuilder,
      $$ReadingStatesTableUpdateCompanionBuilder,
      (ReadingState, $$ReadingStatesTableReferences),
      ReadingState,
      PrefetchHooks Function({bool documentVersionId})
    >;
typedef $$EpubReadingStatesTableCreateCompanionBuilder =
    EpubReadingStatesCompanion Function({
      required String documentVersionId,
      required String cfi,
      required double fraction,
      required double fontScale,
      required String theme,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$EpubReadingStatesTableUpdateCompanionBuilder =
    EpubReadingStatesCompanion Function({
      Value<String> documentVersionId,
      Value<String> cfi,
      Value<double> fraction,
      Value<double> fontScale,
      Value<String> theme,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$EpubReadingStatesTableReferences
    extends
        BaseReferences<
          _$ReaderDatabase,
          $EpubReadingStatesTable,
          EpubReadingStateRow
        > {
  $$EpubReadingStatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentVersionsTable _documentVersionIdTable(_$ReaderDatabase db) =>
      db.documentVersions.createAlias(
        'epub_reading_states__document_version_id__document_versions__id',
      );

  $$DocumentVersionsTableProcessedTableManager get documentVersionId {
    final $_column = $_itemColumn<String>('document_version_id')!;

    final manager = $$DocumentVersionsTableTableManager(
      $_db,
      $_db.documentVersions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentVersionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EpubReadingStatesTableFilterComposer
    extends Composer<_$ReaderDatabase, $EpubReadingStatesTable> {
  $$EpubReadingStatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cfi => $composableBuilder(
    column: $table.cfi,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fraction => $composableBuilder(
    column: $table.fraction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fontScale => $composableBuilder(
    column: $table.fontScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentVersionsTableFilterComposer get documentVersionId {
    final $$DocumentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpubReadingStatesTableOrderingComposer
    extends Composer<_$ReaderDatabase, $EpubReadingStatesTable> {
  $$EpubReadingStatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cfi => $composableBuilder(
    column: $table.cfi,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fraction => $composableBuilder(
    column: $table.fraction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fontScale => $composableBuilder(
    column: $table.fontScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get theme => $composableBuilder(
    column: $table.theme,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentVersionsTableOrderingComposer get documentVersionId {
    final $$DocumentVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpubReadingStatesTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $EpubReadingStatesTable> {
  $$EpubReadingStatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cfi =>
      $composableBuilder(column: $table.cfi, builder: (column) => column);

  GeneratedColumn<double> get fraction =>
      $composableBuilder(column: $table.fraction, builder: (column) => column);

  GeneratedColumn<double> get fontScale =>
      $composableBuilder(column: $table.fontScale, builder: (column) => column);

  GeneratedColumn<String> get theme =>
      $composableBuilder(column: $table.theme, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$DocumentVersionsTableAnnotationComposer get documentVersionId {
    final $$DocumentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpubReadingStatesTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $EpubReadingStatesTable,
          EpubReadingStateRow,
          $$EpubReadingStatesTableFilterComposer,
          $$EpubReadingStatesTableOrderingComposer,
          $$EpubReadingStatesTableAnnotationComposer,
          $$EpubReadingStatesTableCreateCompanionBuilder,
          $$EpubReadingStatesTableUpdateCompanionBuilder,
          (EpubReadingStateRow, $$EpubReadingStatesTableReferences),
          EpubReadingStateRow,
          PrefetchHooks Function({bool documentVersionId})
        > {
  $$EpubReadingStatesTableTableManager(
    _$ReaderDatabase db,
    $EpubReadingStatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpubReadingStatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpubReadingStatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EpubReadingStatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> documentVersionId = const Value.absent(),
                Value<String> cfi = const Value.absent(),
                Value<double> fraction = const Value.absent(),
                Value<double> fontScale = const Value.absent(),
                Value<String> theme = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpubReadingStatesCompanion(
                documentVersionId: documentVersionId,
                cfi: cfi,
                fraction: fraction,
                fontScale: fontScale,
                theme: theme,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String documentVersionId,
                required String cfi,
                required double fraction,
                required double fontScale,
                required String theme,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => EpubReadingStatesCompanion.insert(
                documentVersionId: documentVersionId,
                cfi: cfi,
                fraction: fraction,
                fontScale: fontScale,
                theme: theme,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EpubReadingStatesTable, EpubReadingStateRow>(
                    table,
                  ),
                  $$EpubReadingStatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentVersionId = false}) {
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
                    if (documentVersionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentVersionId,
                        referencedTable: $$EpubReadingStatesTableReferences
                            ._documentVersionIdTable(db),
                        referencedColumn: $$EpubReadingStatesTableReferences
                            ._documentVersionIdTable(db)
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

typedef $$EpubReadingStatesTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $EpubReadingStatesTable,
      EpubReadingStateRow,
      $$EpubReadingStatesTableFilterComposer,
      $$EpubReadingStatesTableOrderingComposer,
      $$EpubReadingStatesTableAnnotationComposer,
      $$EpubReadingStatesTableCreateCompanionBuilder,
      $$EpubReadingStatesTableUpdateCompanionBuilder,
      (EpubReadingStateRow, $$EpubReadingStatesTableReferences),
      EpubReadingStateRow,
      PrefetchHooks Function({bool documentVersionId})
    >;
typedef $$EpubTextAnnotationsTableCreateCompanionBuilder =
    EpubTextAnnotationsCompanion Function({
      required String id,
      required String documentVersionId,
      required String spineHref,
      required String cfiRange,
      required String exactQuote,
      Value<String?> prefix,
      Value<String?> suffix,
      required int colorArgb,
      Value<String?> note,
      Value<int> revision,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$EpubTextAnnotationsTableUpdateCompanionBuilder =
    EpubTextAnnotationsCompanion Function({
      Value<String> id,
      Value<String> documentVersionId,
      Value<String> spineHref,
      Value<String> cfiRange,
      Value<String> exactQuote,
      Value<String?> prefix,
      Value<String?> suffix,
      Value<int> colorArgb,
      Value<String?> note,
      Value<int> revision,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

final class $$EpubTextAnnotationsTableReferences
    extends
        BaseReferences<
          _$ReaderDatabase,
          $EpubTextAnnotationsTable,
          EpubTextAnnotationRow
        > {
  $$EpubTextAnnotationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DocumentVersionsTable _documentVersionIdTable(_$ReaderDatabase db) =>
      db.documentVersions.createAlias(
        'epub_text_annotations__document_version_id__document_versions__id',
      );

  $$DocumentVersionsTableProcessedTableManager get documentVersionId {
    final $_column = $_itemColumn<String>('document_version_id')!;

    final manager = $$DocumentVersionsTableTableManager(
      $_db,
      $_db.documentVersions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentVersionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EpubTextAnnotationsTableFilterComposer
    extends Composer<_$ReaderDatabase, $EpubTextAnnotationsTable> {
  $$EpubTextAnnotationsTableFilterComposer({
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

  ColumnFilters<String> get spineHref => $composableBuilder(
    column: $table.spineHref,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cfiRange => $composableBuilder(
    column: $table.cfiRange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exactQuote => $composableBuilder(
    column: $table.exactQuote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prefix => $composableBuilder(
    column: $table.prefix,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suffix => $composableBuilder(
    column: $table.suffix,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get colorArgb => $composableBuilder(
    column: $table.colorArgb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentVersionsTableFilterComposer get documentVersionId {
    final $$DocumentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpubTextAnnotationsTableOrderingComposer
    extends Composer<_$ReaderDatabase, $EpubTextAnnotationsTable> {
  $$EpubTextAnnotationsTableOrderingComposer({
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

  ColumnOrderings<String> get spineHref => $composableBuilder(
    column: $table.spineHref,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cfiRange => $composableBuilder(
    column: $table.cfiRange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exactQuote => $composableBuilder(
    column: $table.exactQuote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prefix => $composableBuilder(
    column: $table.prefix,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suffix => $composableBuilder(
    column: $table.suffix,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get colorArgb => $composableBuilder(
    column: $table.colorArgb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get revision => $composableBuilder(
    column: $table.revision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentVersionsTableOrderingComposer get documentVersionId {
    final $$DocumentVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpubTextAnnotationsTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $EpubTextAnnotationsTable> {
  $$EpubTextAnnotationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get spineHref =>
      $composableBuilder(column: $table.spineHref, builder: (column) => column);

  GeneratedColumn<String> get cfiRange =>
      $composableBuilder(column: $table.cfiRange, builder: (column) => column);

  GeneratedColumn<String> get exactQuote => $composableBuilder(
    column: $table.exactQuote,
    builder: (column) => column,
  );

  GeneratedColumn<String> get prefix =>
      $composableBuilder(column: $table.prefix, builder: (column) => column);

  GeneratedColumn<String> get suffix =>
      $composableBuilder(column: $table.suffix, builder: (column) => column);

  GeneratedColumn<int> get colorArgb =>
      $composableBuilder(column: $table.colorArgb, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get revision =>
      $composableBuilder(column: $table.revision, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$DocumentVersionsTableAnnotationComposer get documentVersionId {
    final $$DocumentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EpubTextAnnotationsTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $EpubTextAnnotationsTable,
          EpubTextAnnotationRow,
          $$EpubTextAnnotationsTableFilterComposer,
          $$EpubTextAnnotationsTableOrderingComposer,
          $$EpubTextAnnotationsTableAnnotationComposer,
          $$EpubTextAnnotationsTableCreateCompanionBuilder,
          $$EpubTextAnnotationsTableUpdateCompanionBuilder,
          (EpubTextAnnotationRow, $$EpubTextAnnotationsTableReferences),
          EpubTextAnnotationRow,
          PrefetchHooks Function({bool documentVersionId})
        > {
  $$EpubTextAnnotationsTableTableManager(
    _$ReaderDatabase db,
    $EpubTextAnnotationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EpubTextAnnotationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EpubTextAnnotationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EpubTextAnnotationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> documentVersionId = const Value.absent(),
                Value<String> spineHref = const Value.absent(),
                Value<String> cfiRange = const Value.absent(),
                Value<String> exactQuote = const Value.absent(),
                Value<String?> prefix = const Value.absent(),
                Value<String?> suffix = const Value.absent(),
                Value<int> colorArgb = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> revision = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EpubTextAnnotationsCompanion(
                id: id,
                documentVersionId: documentVersionId,
                spineHref: spineHref,
                cfiRange: cfiRange,
                exactQuote: exactQuote,
                prefix: prefix,
                suffix: suffix,
                colorArgb: colorArgb,
                note: note,
                revision: revision,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String documentVersionId,
                required String spineHref,
                required String cfiRange,
                required String exactQuote,
                Value<String?> prefix = const Value.absent(),
                Value<String?> suffix = const Value.absent(),
                required int colorArgb,
                Value<String?> note = const Value.absent(),
                Value<int> revision = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => EpubTextAnnotationsCompanion.insert(
                id: id,
                documentVersionId: documentVersionId,
                spineHref: spineHref,
                cfiRange: cfiRange,
                exactQuote: exactQuote,
                prefix: prefix,
                suffix: suffix,
                colorArgb: colorArgb,
                note: note,
                revision: revision,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EpubTextAnnotationsTable, EpubTextAnnotationRow>(
                    table,
                  ),
                  $$EpubTextAnnotationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentVersionId = false}) {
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
                    if (documentVersionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentVersionId,
                        referencedTable: $$EpubTextAnnotationsTableReferences
                            ._documentVersionIdTable(db),
                        referencedColumn: $$EpubTextAnnotationsTableReferences
                            ._documentVersionIdTable(db)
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

typedef $$EpubTextAnnotationsTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $EpubTextAnnotationsTable,
      EpubTextAnnotationRow,
      $$EpubTextAnnotationsTableFilterComposer,
      $$EpubTextAnnotationsTableOrderingComposer,
      $$EpubTextAnnotationsTableAnnotationComposer,
      $$EpubTextAnnotationsTableCreateCompanionBuilder,
      $$EpubTextAnnotationsTableUpdateCompanionBuilder,
      (EpubTextAnnotationRow, $$EpubTextAnnotationsTableReferences),
      EpubTextAnnotationRow,
      PrefetchHooks Function({bool documentVersionId})
    >;
typedef $$StrokesTableCreateCompanionBuilder = StrokesCompanion Function({
  required String strokeId,
  required String documentVersionId,
  required int pageIndex,
  required int zIndex,
  required String strokeJson,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$StrokesTableUpdateCompanionBuilder = StrokesCompanion Function({
  Value<String> strokeId,
  Value<String> documentVersionId,
  Value<int> pageIndex,
  Value<int> zIndex,
  Value<String> strokeJson,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$StrokesTableReferences
    extends BaseReferences<_$ReaderDatabase, $StrokesTable, StrokeRow> {
  $$StrokesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DocumentVersionsTable _documentVersionIdTable(_$ReaderDatabase db) =>
      db.documentVersions.createAlias(
        'strokes__document_version_id__document_versions__id',
      );

  $$DocumentVersionsTableProcessedTableManager get documentVersionId {
    final $_column = $_itemColumn<String>('document_version_id')!;

    final manager = $$DocumentVersionsTableTableManager(
      $_db,
      $_db.documentVersions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_documentVersionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StrokesTableFilterComposer
    extends Composer<_$ReaderDatabase, $StrokesTable> {
  $$StrokesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get strokeId => $composableBuilder(
    column: $table.strokeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get zIndex => $composableBuilder(
    column: $table.zIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get strokeJson => $composableBuilder(
    column: $table.strokeJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DocumentVersionsTableFilterComposer get documentVersionId {
    final $$DocumentVersionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableFilterComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StrokesTableOrderingComposer
    extends Composer<_$ReaderDatabase, $StrokesTable> {
  $$StrokesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get strokeId => $composableBuilder(
    column: $table.strokeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pageIndex => $composableBuilder(
    column: $table.pageIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get zIndex => $composableBuilder(
    column: $table.zIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get strokeJson => $composableBuilder(
    column: $table.strokeJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DocumentVersionsTableOrderingComposer get documentVersionId {
    final $$DocumentVersionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableOrderingComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StrokesTableAnnotationComposer
    extends Composer<_$ReaderDatabase, $StrokesTable> {
  $$StrokesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get strokeId =>
      $composableBuilder(column: $table.strokeId, builder: (column) => column);

  GeneratedColumn<int> get pageIndex =>
      $composableBuilder(column: $table.pageIndex, builder: (column) => column);

  GeneratedColumn<int> get zIndex =>
      $composableBuilder(column: $table.zIndex, builder: (column) => column);

  GeneratedColumn<String> get strokeJson => $composableBuilder(
    column: $table.strokeJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DocumentVersionsTableAnnotationComposer get documentVersionId {
    final $$DocumentVersionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.documentVersionId,
      referencedTable: $db.documentVersions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentVersionsTableAnnotationComposer(
            $db: $db,
            $table: $db.documentVersions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StrokesTableTableManager
    extends
        RootTableManager<
          _$ReaderDatabase,
          $StrokesTable,
          StrokeRow,
          $$StrokesTableFilterComposer,
          $$StrokesTableOrderingComposer,
          $$StrokesTableAnnotationComposer,
          $$StrokesTableCreateCompanionBuilder,
          $$StrokesTableUpdateCompanionBuilder,
          (StrokeRow, $$StrokesTableReferences),
          StrokeRow,
          PrefetchHooks Function({bool documentVersionId})
        > {
  $$StrokesTableTableManager(_$ReaderDatabase db, $StrokesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StrokesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StrokesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StrokesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> strokeId = const Value.absent(),
                Value<String> documentVersionId = const Value.absent(),
                Value<int> pageIndex = const Value.absent(),
                Value<int> zIndex = const Value.absent(),
                Value<String> strokeJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StrokesCompanion(
                strokeId: strokeId,
                documentVersionId: documentVersionId,
                pageIndex: pageIndex,
                zIndex: zIndex,
                strokeJson: strokeJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String strokeId,
                required String documentVersionId,
                required int pageIndex,
                required int zIndex,
                required String strokeJson,
                required DateTime createdAt,
                Value<int> rowid = const Value.absent(),
              }) => StrokesCompanion.insert(
                strokeId: strokeId,
                documentVersionId: documentVersionId,
                pageIndex: pageIndex,
                zIndex: zIndex,
                strokeJson: strokeJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StrokesTable, StrokeRow>(table),
                  $$StrokesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({documentVersionId = false}) {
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
                    if (documentVersionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.documentVersionId,
                        referencedTable: $$StrokesTableReferences
                            ._documentVersionIdTable(db),
                        referencedColumn: $$StrokesTableReferences
                            ._documentVersionIdTable(db)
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

typedef $$StrokesTableProcessedTableManager =
    ProcessedTableManager<
      _$ReaderDatabase,
      $StrokesTable,
      StrokeRow,
      $$StrokesTableFilterComposer,
      $$StrokesTableOrderingComposer,
      $$StrokesTableAnnotationComposer,
      $$StrokesTableCreateCompanionBuilder,
      $$StrokesTableUpdateCompanionBuilder,
      (StrokeRow, $$StrokesTableReferences),
      StrokeRow,
      PrefetchHooks Function({bool documentVersionId})
    >;

class $ReaderDatabaseManager {
  final _$ReaderDatabase _db;
  $ReaderDatabaseManager(this._db);
  $$DocumentsTableTableManager get documents =>
      $$DocumentsTableTableManager(_db, _db.documents);
  $$DocumentVersionsTableTableManager get documentVersions =>
      $$DocumentVersionsTableTableManager(_db, _db.documentVersions);
  $$LibraryAssetsTableTableManager get libraryAssets =>
      $$LibraryAssetsTableTableManager(_db, _db.libraryAssets);
  $$PageGeometriesTableTableManager get pageGeometries =>
      $$PageGeometriesTableTableManager(_db, _db.pageGeometries);
  $$ReadingStatesTableTableManager get readingStates =>
      $$ReadingStatesTableTableManager(_db, _db.readingStates);
  $$EpubReadingStatesTableTableManager get epubReadingStates =>
      $$EpubReadingStatesTableTableManager(_db, _db.epubReadingStates);
  $$EpubTextAnnotationsTableTableManager get epubTextAnnotations =>
      $$EpubTextAnnotationsTableTableManager(_db, _db.epubTextAnnotations);
  $$StrokesTableTableManager get strokes =>
      $$StrokesTableTableManager(_db, _db.strokes);
}
