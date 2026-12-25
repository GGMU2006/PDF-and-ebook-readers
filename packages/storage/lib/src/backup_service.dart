import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:domain/domain.dart';
import 'package:path/path.dart' as p;

import 'reader_database.dart';

/// Result of merging a backup into the current library.
final class RestoreSummary {
  const RestoreSummary({
    required this.documentsAdded,
    required this.filesAdded,
  });

  final int documentsAdded;
  final int filesAdded;
}

/// Creates/restores a portable backup: a SQLite snapshot plus the managed PDF
/// files. Restore merges rows/files into the current library; it never deletes
/// current documents.
final class BackupService {
  BackupService({
    required this.database,
    required this.libraryRoot,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String backupFormat = 'pdfreader-backup';
  static const int backupFormatVersion = 1;

  final ReaderDatabase database;
  final Directory libraryRoot;
  final DateTime Function() _clock;

  Future<File> createBackup(File destination) async {
    await destination.parent.create(recursive: true);
    final temp = await Directory.systemTemp.createTemp('reader-backup-');
    try {
      final snapshot = File(p.join(temp.path, 'reader.sqlite'));
      await database.customStatement(
        "VACUUM INTO '${_sqlEscape(snapshot.path)}'",
      );
      final snapshotBytes = await snapshot.readAsBytes();
      final archive = Archive();
      archive.addFile(
        ArchiveFile('reader.sqlite', snapshotBytes.length, snapshotBytes),
      );
      if (await libraryRoot.exists()) {
        await for (final entity in libraryRoot.list()) {
          final extension = p.extension(entity.path).toLowerCase();
          if (entity is! File ||
              (extension != '.pdf' && extension != '.epub')) {
            continue;
          }
          final bytes = await entity.readAsBytes();
          final file = ArchiveFile(
            'library/${p.basename(entity.path)}',
            bytes.length,
            bytes,
          )..compression = CompressionType.none;
          archive.addFile(file);
        }
      }
      final manifest = <String, Object?>{
        'format': backupFormat,
        'formatVersion': backupFormatVersion,
        'schemaVersion': database.schemaVersion,
        'createdAt': _clock().toUtc().toIso8601String(),
      };
      archive.addFile(
        ArchiveFile.string('manifest.json', jsonEncode(manifest)),
      );
      final encoded = ZipEncoder().encode(archive);
      await destination.writeAsBytes(encoded, flush: true);
      return destination;
    } finally {
      await temp.delete(recursive: true);
    }
  }

  Future<RestoreSummary> restoreBackup(File source) async {
    if (!await source.exists()) {
      throw const AppFailure(FailureCode.storage, '备份文件不存在');
    }
    final archive = ZipDecoder().decodeBytes(
      await source.readAsBytes(),
      verify: true,
    );
    final files = <String, List<int>>{};
    for (final entry in archive) {
      if (!entry.isFile) continue;
      final name = entry.name.replaceAll('\\', '/');
      if (name.startsWith('/') || name.split('/').contains('..')) {
        throw const AppFailure(FailureCode.storage, '备份包含非法路径');
      }
      final bytes = entry.readBytes();
      if (bytes != null) files[name] = bytes;
    }
    final manifestBytes = files['manifest.json'];
    final databaseBytes = files['reader.sqlite'];
    if (manifestBytes == null || databaseBytes == null) {
      throw const AppFailure(FailureCode.storage, '备份缺少 manifest 或数据库');
    }
    final manifest = _decodeManifest(manifestBytes);
    final backupSchema = manifest['schemaVersion'];
    if (backupSchema is! int ||
        backupSchema < 3 ||
        backupSchema > database.schemaVersion) {
      throw const AppFailure(FailureCode.storage, '备份 schema 版本不兼容');
    }

    final temp = await Directory.systemTemp.createTemp('reader-restore-');
    try {
      final snapshot = File(p.join(temp.path, 'reader.sqlite'));
      await snapshot.writeAsBytes(databaseBytes, flush: true);
      final documentsBefore = await _count('documents');
      await database.customStatement(
        "ATTACH DATABASE '${_sqlEscape(snapshot.path)}' AS backup",
      );
      try {
        final attachedVersion = await database
            .customSelect('PRAGMA backup.user_version')
            .getSingle();
        final attachedSchema = attachedVersion.read<int>('user_version');
        if (attachedSchema < 3 || attachedSchema > database.schemaVersion) {
          throw const AppFailure(FailureCode.storage, '备份数据库版本不兼容');
        }
        for (final statement in _mergeStatements) {
          await database.customStatement(statement);
        }
        if (attachedSchema >= 4) {
          await database.customStatement(_mergeEpubReadingStates);
        }
        if (attachedSchema >= 5) {
          await database.customStatement(_mergeEpubTextAnnotations);
        }
      } finally {
        await database.customStatement('DETACH DATABASE backup');
      }
      final documentsAfter = await _count('documents');
      var filesAdded = 0;
      await libraryRoot.create(recursive: true);
      for (final entry in files.entries) {
        if (!entry.key.startsWith('library/')) continue;
        final fileName = p.basename(entry.key);
        final extension = p.extension(fileName).toLowerCase();
        if (extension != '.pdf' && extension != '.epub') continue;
        final target = File(p.join(libraryRoot.path, fileName));
        if (await target.exists()) continue;
        await target.writeAsBytes(entry.value, flush: true);
        filesAdded++;
      }
      return RestoreSummary(
        documentsAdded: documentsAfter - documentsBefore,
        filesAdded: filesAdded,
      );
    } finally {
      await temp.delete(recursive: true);
    }
  }

  Future<int> _count(String table) async {
    final row = await database
        .customSelect('SELECT COUNT(*) AS c FROM $table')
        .getSingle();
    return row.read<int>('c');
  }

  Map<String, Object?> _decodeManifest(List<int> bytes) {
    try {
      final value = jsonDecode(utf8.decode(bytes));
      if (value is! Map) {
        throw const FormatException('manifest is not an object');
      }
      final manifest = <String, Object?>{
        for (final entry in value.entries) '${entry.key}': entry.value,
      };
      if (manifest['format'] != backupFormat ||
          manifest['formatVersion'] != backupFormatVersion) {
        throw const FormatException('unsupported backup format');
      }
      return manifest;
    } catch (error) {
      throw AppFailure(FailureCode.storage, '备份 manifest 无效', cause: error);
    }
  }

  String _sqlEscape(String value) => value.replaceAll("'", "''");
}

const List<String> _mergeStatements = <String>[
  'INSERT OR IGNORE INTO documents (id, title, format, created_at, updated_at) '
      'SELECT id, title, format, created_at, updated_at FROM backup.documents',
  'INSERT OR IGNORE INTO document_versions '
      '(id, document_id, sha256, size_bytes, format, page_count, stored_path, '
      'importer_version, created_at) '
      'SELECT id, document_id, sha256, size_bytes, format, page_count, '
      'stored_path, importer_version, created_at FROM backup.document_versions',
  'INSERT OR IGNORE INTO library_assets '
      '(id, sha256, relative_path, media_type, size_bytes, created_at) '
      'SELECT id, sha256, relative_path, media_type, size_bytes, created_at '
      'FROM backup.library_assets',
  'INSERT OR IGNORE INTO page_geometries '
      '(document_version_id, page_index, media_left, media_bottom, media_right, '
      'media_top, crop_left, crop_bottom, crop_right, crop_top, '
      'rotation_degrees, user_unit) '
      'SELECT document_version_id, page_index, media_left, media_bottom, '
      'media_right, media_top, crop_left, crop_bottom, crop_right, crop_top, '
      'rotation_degrees, user_unit FROM backup.page_geometries',
  'INSERT OR IGNORE INTO reading_states '
      '(document_version_id, page_index, updated_at) '
      'SELECT document_version_id, page_index, updated_at '
      'FROM backup.reading_states',
  'INSERT OR IGNORE INTO strokes '
      '(stroke_id, document_version_id, page_index, z_index, stroke_json, '
      'created_at) '
      'SELECT stroke_id, document_version_id, page_index, z_index, stroke_json, '
      'created_at FROM backup.strokes',
];

const String _mergeEpubReadingStates =
    'INSERT OR IGNORE INTO epub_reading_states '
    '(document_version_id, cfi, fraction, font_scale, theme, updated_at) '
    'SELECT document_version_id, cfi, fraction, font_scale, theme, updated_at '
    'FROM backup.epub_reading_states';

const String _mergeEpubTextAnnotations =
    'INSERT OR IGNORE INTO epub_text_annotations '
    '(id, document_version_id, spine_href, cfi_range, exact_quote, prefix, '
    'suffix, color_argb, note, revision, created_at, updated_at) '
    'SELECT id, document_version_id, spine_href, cfi_range, exact_quote, prefix, '
    'suffix, color_argb, note, revision, created_at, updated_at '
    'FROM backup.epub_text_annotations';
