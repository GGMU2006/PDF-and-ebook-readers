import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:ink/ink.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'backup_service.dart';
import 'reader_database.dart';

/// A library row joined with its current version and reading state.
final class LibraryEntry {
  const LibraryEntry({
    required this.documentId,
    required this.versionId,
    required this.title,
    required this.format,
    required this.pageCount,
    required this.sizeBytes,
    required this.sha256,
    required this.storedPath,
    required this.filePath,
    required this.importedAt,
    required this.updatedAt,
    required this.lastPageIndex,
    this.epubCfi,
    this.epubFraction = 0,
    this.epubFontScale = 1,
    this.epubTheme = 'light',
  });

  final String documentId;
  final String versionId;
  final String title;
  final String format;
  final int pageCount;
  final int sizeBytes;
  final String sha256;
  final String storedPath;
  final String filePath;
  final DateTime importedAt;
  final DateTime updatedAt;
  final int lastPageIndex;
  final String? epubCfi;
  final double epubFraction;
  final double epubFontScale;
  final String epubTheme;

  bool get isEpub => format == 'epub';
}

/// Semantic reading state of a reflowable EPUB.
final class EpubReadingState {
  const EpubReadingState({
    required this.cfi,
    required this.fraction,
    required this.fontScale,
    required this.theme,
    required this.updatedAt,
  });

  final String cfi;
  final double fraction;
  final double fontScale;
  final String theme;
  final DateTime updatedAt;
}

/// A text highlight with an optional comment in a reflowable EPUB.
final class EpubTextAnnotation {
  const EpubTextAnnotation({
    required this.id,
    required this.documentVersionId,
    required this.spineHref,
    required this.cfiRange,
    required this.exactQuote,
    required this.colorArgb,
    required this.revision,
    required this.createdAt,
    required this.updatedAt,
    this.prefix,
    this.suffix,
    this.note,
  });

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

  bool get hasNote => note != null && note!.trim().isNotEmpty;
}

/// Storage operations needed by the library UI; fakeable in widget tests.
abstract interface class LibraryRepository {
  Future<List<LibraryEntry>> listDocuments();

  /// Copies [sourceFile] into the managed library and creates a version row.
  /// The same content hash is never imported twice.
  Future<LibraryEntry> importPdf({
    required File sourceFile,
    required String title,
    required int pageCount,
    List<PageGeometry>? pageGeometries,
  });

  Future<LibraryEntry> importEpub({
    required File sourceFile,
    required String title,
    required int spineCount,
  });

  Future<int?> lastPageFor(String documentVersionId);

  Future<void> saveReadingState(String documentVersionId, int pageIndex);

  Future<EpubReadingState?> epubStateFor(String documentVersionId);

  Future<void> updateDocumentTitle(String documentId, String title);

  Future<void> saveEpubState({
    required String documentVersionId,
    required String cfi,
    required double fraction,
    required double fontScale,
    required String theme,
  });

  /// All EPUB text highlights/comments, ordered by creation time.
  Future<List<EpubTextAnnotation>> epubTextAnnotationsFor(
    String documentVersionId,
  );

  /// Creates one EPUB text highlight; text anchors are immutable afterwards.
  Future<EpubTextAnnotation> addEpubTextAnnotation({
    required String documentVersionId,
    required String spineHref,
    required String cfiRange,
    required String exactQuote,
    String? prefix,
    String? suffix,
    required int colorArgb,
    String? note,
  });

  /// Changes only the highlight color and optional comment of an annotation.
  Future<EpubTextAnnotation> updateEpubTextAnnotation({
    required String annotationId,
    required int colorArgb,
    String? note,
  });

  Future<void> deleteEpubTextAnnotation(String annotationId);

  /// Replaces all stored page geometries for [documentVersionId].
  Future<void> savePageGeometries(
    String documentVersionId,
    List<PageGeometry> pages,
  );

  /// Page geometries in page-index order; empty when not extracted yet.
  Future<List<PageGeometry>> pageGeometriesFor(String documentVersionId);

  /// All persisted strokes grouped by page, ordered as they were painted.
  Future<Map<int, List<Stroke>>> strokesForVersion(String documentVersionId);

  /// Atomically replaces all strokes on one page.
  Future<void> replacePageStrokes(
    String documentVersionId,
    int pageIndex,
    List<Stroke> strokes,
  );

  /// Creates a portable backup at [destination].
  Future<File> createBackup(File destination);

  /// Merges a backup into the current library.
  Future<RestoreSummary> restoreBackup(File source);

  /// Deletes a document, its versions/geometry/strokes and unshared files.
  Future<void> deleteDocument(String documentId);

  Future<void> close();
}

/// Drift implementation. Files live under [libraryRoot]; DB rows store the
/// relative file name so moving the app data directory does not corrupt links.
final class DriftLibraryRepository implements LibraryRepository {
  DriftLibraryRepository({
    required this.database,
    required this.libraryRoot,
    DateTime Function()? clock,
    this.importerVersion = 'm1',
  }) : _clock = clock ?? DateTime.now;

  factory DriftLibraryRepository.forTesting({
    required ReaderDatabase database,
    required Directory libraryRoot,
    DateTime Function()? clock,
  }) {
    return DriftLibraryRepository(
      database: database,
      libraryRoot: libraryRoot,
      clock: clock,
    );
  }

  static Future<DriftLibraryRepository> openDefault() async {
    final documents = await getApplicationDocumentsDirectory();
    final root = Directory(p.join(documents.path, 'library'));
    await root.create(recursive: true);
    return DriftLibraryRepository(
      database: ReaderDatabase.open(),
      libraryRoot: root,
    );
  }

  final ReaderDatabase database;
  final Directory libraryRoot;
  final String importerVersion;
  final DateTime Function() _clock;

  @override
  Future<List<LibraryEntry>> listDocuments() async {
    final docs = await (database.select(
      database.documents,
    )..orderBy([(table) => OrderingTerm.desc(table.updatedAt)])).get();
    final entries = <LibraryEntry>[];
    for (final document in docs) {
      final version =
          await (database.select(database.documentVersions)
                ..where((table) => table.documentId.equals(document.id))
                ..orderBy([(table) => OrderingTerm.desc(table.createdAt)])
                ..limit(1))
              .getSingleOrNull();
      if (version != null) {
        entries.add(await _entryForVersion(version));
      }
    }
    return entries;
  }

  @override
  Future<LibraryEntry> importPdf({
    required File sourceFile,
    required String title,
    required int pageCount,
    List<PageGeometry>? pageGeometries,
  }) async {
    if (!await sourceFile.exists()) {
      throw const AppFailure(FailureCode.invalidArgument, '要导入的 PDF 不存在');
    }
    if (pageCount <= 0) {
      throw const AppFailure(FailureCode.invalidArgument, 'PDF 页数无效');
    }
    if (pageGeometries != null && pageGeometries.length != pageCount) {
      throw const AppFailure(FailureCode.invalidArgument, '页面几何数量与页数不一致');
    }
    final normalizedTitle = title.trim().isEmpty ? '未命名 PDF' : title.trim();
    final sourceSize = await sourceFile.length();
    final sha256Hex = await _sha256OfFile(sourceFile);

    final existing =
        await (database.select(database.documentVersions)
              ..where((table) => table.sha256.equals(sha256Hex))
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) {
      return await _entryForVersion(existing);
    }

    await libraryRoot.create(recursive: true);
    final tempFile = File(
      p.join(libraryRoot.path, '.import-${newEntityId()}.tmp'),
    );
    final storedPath = '$sha256Hex.pdf';
    final finalFile = File(p.join(libraryRoot.path, storedPath));
    var createdFile = false;
    var committed = false;
    try {
      await sourceFile.copy(tempFile.path);
      final copiedSize = await tempFile.length();
      if (copiedSize != sourceSize) {
        throw const AppFailure(
          FailureCode.invalidArgument,
          '导入时文件大小不一致，可能已被修改',
        );
      }
      final copiedHash = await _sha256OfFile(tempFile);
      if (copiedHash != sha256Hex) {
        throw const AppFailure(
          FailureCode.invalidArgument,
          '导入时文件内容哈希不一致，可能已被修改',
        );
      }
      if (await finalFile.exists()) {
        await tempFile.delete();
      } else {
        await tempFile.rename(finalFile.path);
        createdFile = true;
      }

      final now = _clock();
      final documentId = newEntityId();
      final versionId = newEntityId();
      await database.transaction(() async {
        await database
            .into(database.documents)
            .insert(
              DocumentsCompanion.insert(
                id: documentId,
                title: normalizedTitle,
                format: 'pdf',
                createdAt: now,
                updatedAt: now,
              ),
            );
        await database
            .into(database.documentVersions)
            .insert(
              DocumentVersionsCompanion.insert(
                id: versionId,
                documentId: documentId,
                sha256: sha256Hex,
                sizeBytes: sourceSize,
                format: 'pdf',
                pageCount: pageCount,
                storedPath: storedPath,
                importerVersion: importerVersion,
                createdAt: now,
              ),
            );
        await database
            .into(database.libraryAssets)
            .insert(
              LibraryAssetsCompanion.insert(
                id: newEntityId(),
                sha256: sha256Hex,
                relativePath: 'library/$storedPath',
                mediaType: 'application/pdf',
                sizeBytes: sourceSize,
                createdAt: now,
              ),
            );
        if (pageGeometries != null) {
          await _insertPageGeometries(versionId, pageGeometries);
        }
      });
      committed = true;
      final version = await (database.select(
        database.documentVersions,
      )..where((table) => table.id.equals(versionId))).getSingle();
      return await _entryForVersion(version);
    } catch (error) {
      if (!committed && createdFile && await finalFile.exists()) {
        await finalFile.delete();
      }
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      if (error is AppFailure) rethrow;
      throw AppFailure(
        FailureCode.invalidArgument,
        '导入 PDF 失败：$error',
        cause: error,
      );
    }
  }

  @override
  Future<LibraryEntry> importEpub({
    required File sourceFile,
    required String title,
    required int spineCount,
  }) async {
    if (!await sourceFile.exists()) {
      throw const AppFailure(FailureCode.invalidArgument, '要导入的 EPUB 不存在');
    }
    if (spineCount <= 0) {
      throw const AppFailure(FailureCode.invalidArgument, 'EPUB 章节数无效');
    }
    final normalizedTitle = title.trim().isEmpty ? '未命名 EPUB' : title.trim();
    final sourceSize = await sourceFile.length();
    final sha256Hex = await _sha256OfFile(sourceFile);

    final existing =
        await (database.select(database.documentVersions)
              ..where((table) => table.sha256.equals(sha256Hex))
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) {
      return await _entryForVersion(existing);
    }

    await libraryRoot.create(recursive: true);
    final tempFile = File(
      p.join(libraryRoot.path, '.import-${newEntityId()}.tmp'),
    );
    final storedPath = '$sha256Hex.epub';
    final finalFile = File(p.join(libraryRoot.path, storedPath));
    var createdFile = false;
    var committed = false;
    try {
      await sourceFile.copy(tempFile.path);
      final copiedSize = await tempFile.length();
      if (copiedSize != sourceSize) {
        throw const AppFailure(
          FailureCode.invalidArgument,
          '导入时文件大小不一致，可能已被修改',
        );
      }
      final copiedHash = await _sha256OfFile(tempFile);
      if (copiedHash != sha256Hex) {
        throw const AppFailure(
          FailureCode.invalidArgument,
          '导入时文件内容哈希不一致，可能已被修改',
        );
      }
      if (await finalFile.exists()) {
        await tempFile.delete();
      } else {
        await tempFile.rename(finalFile.path);
        createdFile = true;
      }

      final now = _clock();
      final documentId = newEntityId();
      final versionId = newEntityId();
      await database.transaction(() async {
        await database
            .into(database.documents)
            .insert(
              DocumentsCompanion.insert(
                id: documentId,
                title: normalizedTitle,
                format: 'epub',
                createdAt: now,
                updatedAt: now,
              ),
            );
        await database
            .into(database.documentVersions)
            .insert(
              DocumentVersionsCompanion.insert(
                id: versionId,
                documentId: documentId,
                sha256: sha256Hex,
                sizeBytes: sourceSize,
                format: 'epub',
                pageCount: spineCount,
                storedPath: storedPath,
                importerVersion: 'm5-epub',
                createdAt: now,
              ),
            );
        await database
            .into(database.libraryAssets)
            .insert(
              LibraryAssetsCompanion.insert(
                id: newEntityId(),
                sha256: sha256Hex,
                relativePath: 'library/$storedPath',
                mediaType: 'application/epub+zip',
                sizeBytes: sourceSize,
                createdAt: now,
              ),
            );
      });
      committed = true;
      final version = await (database.select(
        database.documentVersions,
      )..where((table) => table.id.equals(versionId))).getSingle();
      return await _entryForVersion(version);
    } catch (error) {
      if (!committed && createdFile && await finalFile.exists()) {
        await finalFile.delete();
      }
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      if (error is AppFailure) rethrow;
      throw AppFailure(
        FailureCode.invalidArgument,
        '导入 EPUB 失败：$error',
        cause: error,
      );
    }
  }

  @override
  Future<EpubReadingState?> epubStateFor(String documentVersionId) async {
    final state =
        await (database.select(database.epubReadingStates)..where(
              (table) => table.documentVersionId.equals(documentVersionId),
            ))
            .getSingleOrNull();
    if (state == null) return null;
    return EpubReadingState(
      cfi: state.cfi,
      fraction: state.fraction,
      fontScale: state.fontScale,
      theme: state.theme,
      updatedAt: state.updatedAt,
    );
  }

  @override
  Future<void> saveEpubState({
    required String documentVersionId,
    required String cfi,
    required double fraction,
    required double fontScale,
    required String theme,
  }) async {
    if (cfi.trim().isEmpty) {
      throw const AppFailure(FailureCode.invalidArgument, 'EPUB 位置无效');
    }
    if (!fraction.isFinite || fraction < 0 || fraction > 1) {
      throw const AppFailure(FailureCode.invalidArgument, 'EPUB 进度无效');
    }
    if (!fontScale.isFinite || fontScale < 0.5 || fontScale > 3) {
      throw const AppFailure(FailureCode.invalidArgument, 'EPUB 字号无效');
    }
    if (theme != 'light' && theme != 'sepia' && theme != 'dark') {
      throw const AppFailure(FailureCode.invalidArgument, 'EPUB 主题无效');
    }
    final version = await (database.select(
      database.documentVersions,
    )..where((table) => table.id.equals(documentVersionId))).getSingleOrNull();
    if (version == null) {
      throw const AppFailure(FailureCode.invalidArgument, '文档版本不存在');
    }
    final now = _clock();
    await database.transaction(() async {
      await database
          .into(database.epubReadingStates)
          .insertOnConflictUpdate(
            EpubReadingStatesCompanion.insert(
              documentVersionId: documentVersionId,
              cfi: cfi,
              fraction: fraction,
              fontScale: fontScale,
              theme: theme,
              updatedAt: now,
            ),
          );
      await (database.update(database.documents)
            ..where((table) => table.id.equals(version.documentId)))
          .write(DocumentsCompanion(updatedAt: Value<DateTime>(now)));
    });
  }

  @override
  Future<List<EpubTextAnnotation>> epubTextAnnotationsFor(
    String documentVersionId,
  ) async {
    final rows =
        await (database.select(database.epubTextAnnotations)
              ..where(
                (table) => table.documentVersionId.equals(documentVersionId),
              )
              ..orderBy([
                (table) => OrderingTerm.asc(table.createdAt),
                (table) => OrderingTerm.asc(table.id),
              ]))
            .get();
    return <EpubTextAnnotation>[
      for (final row in rows) _epubAnnotationFromRow(row),
    ];
  }

  @override
  Future<EpubTextAnnotation> addEpubTextAnnotation({
    required String documentVersionId,
    required String spineHref,
    required String cfiRange,
    required String exactQuote,
    String? prefix,
    String? suffix,
    required int colorArgb,
    String? note,
  }) async {
    _validateAnnotationColor(colorArgb);
    final href = spineHref.trim();
    final cfi = cfiRange.trim();
    final quote = exactQuote.trim();
    if (href.isEmpty ||
        cfi.isEmpty ||
        !cfi.startsWith('epubcfi(') ||
        !cfi.endsWith(')') ||
        quote.isEmpty) {
      throw const AppFailure(FailureCode.invalidArgument, 'EPUB 选文锚点无效');
    }
    final version = await (database.select(
      database.documentVersions,
    )..where((table) => table.id.equals(documentVersionId))).getSingleOrNull();
    if (version == null) {
      throw const AppFailure(FailureCode.invalidArgument, '文档版本不存在');
    }
    final duplicate =
        await (database.select(database.epubTextAnnotations)..where(
              (table) =>
                  table.documentVersionId.equals(documentVersionId) &
                  table.cfiRange.equals(cfi),
            ))
            .getSingleOrNull();
    if (duplicate != null) {
      throw const AppFailure(FailureCode.invalidArgument, '这段文字已经添加过高亮');
    }
    final now = _clock();
    final id = newEntityId();
    final annotation = EpubTextAnnotation(
      id: id,
      documentVersionId: documentVersionId,
      spineHref: href,
      cfiRange: cfi,
      exactQuote: quote,
      prefix: _optionalAnnotationText(prefix),
      suffix: _optionalAnnotationText(suffix),
      colorArgb: colorArgb,
      note: _optionalAnnotationText(note),
      revision: 1,
      createdAt: now,
      updatedAt: now,
    );
    await database.transaction(() async {
      await database
          .into(database.epubTextAnnotations)
          .insert(
            EpubTextAnnotationsCompanion.insert(
              id: annotation.id,
              documentVersionId: annotation.documentVersionId,
              spineHref: annotation.spineHref,
              cfiRange: annotation.cfiRange,
              exactQuote: annotation.exactQuote,
              prefix: Value<String?>(annotation.prefix),
              suffix: Value<String?>(annotation.suffix),
              colorArgb: annotation.colorArgb,
              note: Value<String?>(annotation.note),
              revision: Value<int>(annotation.revision),
              createdAt: annotation.createdAt,
              updatedAt: annotation.updatedAt,
            ),
          );
      await (database.update(database.documents)
            ..where((table) => table.id.equals(version.documentId)))
          .write(DocumentsCompanion(updatedAt: Value<DateTime>(now)));
    });
    return annotation;
  }

  @override
  Future<EpubTextAnnotation> updateEpubTextAnnotation({
    required String annotationId,
    required int colorArgb,
    String? note,
  }) async {
    _validateAnnotationColor(colorArgb);
    final row = await (database.select(
      database.epubTextAnnotations,
    )..where((table) => table.id.equals(annotationId))).getSingleOrNull();
    if (row == null) {
      throw const AppFailure(FailureCode.invalidArgument, '批注不存在');
    }
    final now = _clock();
    final cleanedNote = _optionalAnnotationText(note);
    final revision = row.revision + 1;
    await (database.update(
      database.epubTextAnnotations,
    )..where((table) => table.id.equals(annotationId))).write(
      EpubTextAnnotationsCompanion(
        colorArgb: Value<int>(colorArgb),
        note: Value<String?>(cleanedNote),
        revision: Value<int>(revision),
        updatedAt: Value<DateTime>(now),
      ),
    );
    return _epubAnnotationFromRow(
      row.copyWith(
        colorArgb: colorArgb,
        note: Value<String?>(cleanedNote),
        revision: revision,
        updatedAt: now,
      ),
    );
  }

  @override
  Future<void> deleteEpubTextAnnotation(String annotationId) async {
    await (database.delete(
      database.epubTextAnnotations,
    )..where((table) => table.id.equals(annotationId))).go();
  }

  @override
  Future<void> updateDocumentTitle(String documentId, String title) async {
    final normalized = title.trim();
    if (normalized.isEmpty) {
      throw const AppFailure(FailureCode.invalidArgument, '书名不能为空');
    }
    final now = _clock();
    final updated =
        await (database.update(
          database.documents,
        )..where((table) => table.id.equals(documentId))).write(
          DocumentsCompanion(
            title: Value<String>(normalized),
            updatedAt: Value<DateTime>(now),
          ),
        );
    if (updated == 0) {
      throw const AppFailure(FailureCode.invalidArgument, '文档不存在');
    }
  }

  @override
  Future<int?> lastPageFor(String documentVersionId) async {
    final state =
        await (database.select(database.readingStates)..where(
              (table) => table.documentVersionId.equals(documentVersionId),
            ))
            .getSingleOrNull();
    return state?.pageIndex;
  }

  @override
  Future<void> saveReadingState(String documentVersionId, int pageIndex) async {
    if (pageIndex < 0) {
      throw const AppFailure(FailureCode.invalidArgument, '阅读页索引不能为负');
    }
    final version = await (database.select(
      database.documentVersions,
    )..where((table) => table.id.equals(documentVersionId))).getSingleOrNull();
    if (version == null) {
      throw const AppFailure(FailureCode.invalidArgument, '文档版本不存在');
    }
    final now = _clock();
    await database.transaction(() async {
      await database
          .into(database.readingStates)
          .insertOnConflictUpdate(
            ReadingStatesCompanion.insert(
              documentVersionId: documentVersionId,
              pageIndex: pageIndex,
              updatedAt: now,
            ),
          );
      await (database.update(database.documents)
            ..where((table) => table.id.equals(version.documentId)))
          .write(DocumentsCompanion(updatedAt: Value<DateTime>(now)));
    });
  }

  @override
  Future<void> savePageGeometries(
    String documentVersionId,
    List<PageGeometry> pages,
  ) async {
    if (pages.isEmpty) {
      throw const AppFailure(FailureCode.invalidArgument, '页面几何不能为空');
    }
    final version = await (database.select(
      database.documentVersions,
    )..where((table) => table.id.equals(documentVersionId))).getSingleOrNull();
    if (version == null) {
      throw const AppFailure(FailureCode.invalidArgument, '文档版本不存在');
    }
    await database.transaction(() async {
      await (database.delete(database.pageGeometries)..where(
            (table) => table.documentVersionId.equals(documentVersionId),
          ))
          .go();
      await _insertPageGeometries(documentVersionId, pages);
    });
  }

  @override
  Future<List<PageGeometry>> pageGeometriesFor(String documentVersionId) async {
    final rows =
        await (database.select(database.pageGeometries)
              ..where(
                (table) => table.documentVersionId.equals(documentVersionId),
              )
              ..orderBy([(table) => OrderingTerm.asc(table.pageIndex)]))
            .get();
    return <PageGeometry>[
      for (final row in rows)
        PageGeometry(
          mediaBox: PdfRect.fromLTRB(
            left: row.mediaLeft,
            bottom: row.mediaBottom,
            right: row.mediaRight,
            top: row.mediaTop,
          ),
          cropBox: PdfRect.fromLTRB(
            left: row.cropLeft,
            bottom: row.cropBottom,
            right: row.cropRight,
            top: row.cropTop,
          ),
          rotation: PageRotation.fromDegrees(row.rotationDegrees),
          userUnit: row.userUnit,
        ),
    ];
  }

  Future<void> _insertPageGeometries(
    String documentVersionId,
    List<PageGeometry> pages,
  ) async {
    for (var index = 0; index < pages.length; index++) {
      final page = pages[index];
      await database
          .into(database.pageGeometries)
          .insert(
            PageGeometriesCompanion.insert(
              documentVersionId: documentVersionId,
              pageIndex: index,
              mediaLeft: page.mediaBox.left,
              mediaBottom: page.mediaBox.bottom,
              mediaRight: page.mediaBox.right,
              mediaTop: page.mediaBox.top,
              cropLeft: page.cropBox.left,
              cropBottom: page.cropBox.bottom,
              cropRight: page.cropBox.right,
              cropTop: page.cropBox.top,
              rotationDegrees: page.rotation.degrees,
              userUnit: page.userUnit,
            ),
          );
    }
  }

  @override
  Future<Map<int, List<Stroke>>> strokesForVersion(
    String documentVersionId,
  ) async {
    final rows =
        await (database.select(database.strokes)
              ..where(
                (table) => table.documentVersionId.equals(documentVersionId),
              )
              ..orderBy([
                (table) => OrderingTerm.asc(table.pageIndex),
                (table) => OrderingTerm.asc(table.zIndex),
              ]))
            .get();
    final result = <int, List<Stroke>>{};
    for (final row in rows) {
      final Stroke stroke;
      try {
        stroke = Stroke.fromJson(jsonDecode(row.strokeJson));
      } catch (error) {
        throw AppFailure(
          FailureCode.storage,
          '笔迹数据损坏（${row.strokeId}）',
          cause: error,
        );
      }
      if (stroke.documentVersionId != documentVersionId ||
          stroke.pageIndex != row.pageIndex) {
        throw AppFailure(FailureCode.storage, '笔迹数据与页面/版本不匹配（${row.strokeId}）');
      }
      result.putIfAbsent(row.pageIndex, () => <Stroke>[]).add(stroke);
    }
    return result;
  }

  @override
  Future<void> replacePageStrokes(
    String documentVersionId,
    int pageIndex,
    List<Stroke> strokes,
  ) async {
    if (pageIndex < 0) {
      throw const AppFailure(FailureCode.invalidArgument, '页面索引不能为负');
    }
    final version = await (database.select(
      database.documentVersions,
    )..where((table) => table.id.equals(documentVersionId))).getSingleOrNull();
    if (version == null) {
      throw const AppFailure(FailureCode.invalidArgument, '文档版本不存在');
    }
    if (pageIndex >= version.pageCount) {
      throw const AppFailure(FailureCode.invalidArgument, '页面索引超出文档范围');
    }
    for (final stroke in strokes) {
      if (stroke.documentVersionId != documentVersionId ||
          stroke.pageIndex != pageIndex) {
        throw const AppFailure(FailureCode.invalidArgument, '笔迹归属与页面不匹配');
      }
    }
    final now = _clock();
    await database.transaction(() async {
      await (database.delete(database.strokes)..where(
            (table) =>
                table.documentVersionId.equals(documentVersionId) &
                table.pageIndex.equals(pageIndex),
          ))
          .go();
      for (var index = 0; index < strokes.length; index++) {
        final stroke = strokes[index];
        await database
            .into(database.strokes)
            .insert(
              StrokesCompanion.insert(
                strokeId: stroke.strokeId,
                documentVersionId: documentVersionId,
                pageIndex: pageIndex,
                zIndex: index,
                strokeJson: jsonEncode(stroke.toJson()),
                createdAt: now,
              ),
            );
      }
    });
  }

  Future<LibraryEntry> _entryForVersion(DocumentVersion version) async {
    final document = await (database.select(
      database.documents,
    )..where((table) => table.id.equals(version.documentId))).getSingleOrNull();
    if (document == null) {
      throw const AppFailure(FailureCode.invalidArgument, '文档记录缺失');
    }
    final state =
        await (database.select(database.readingStates)
              ..where((table) => table.documentVersionId.equals(version.id)))
            .getSingleOrNull();
    final epubState = document.format == 'epub'
        ? await (database.select(database.epubReadingStates)
                ..where((table) => table.documentVersionId.equals(version.id)))
              .getSingleOrNull()
        : null;
    return LibraryEntry(
      documentId: document.id,
      versionId: version.id,
      title: document.title,
      format: document.format,
      pageCount: version.pageCount,
      sizeBytes: version.sizeBytes,
      sha256: version.sha256,
      storedPath: version.storedPath,
      filePath: p.join(libraryRoot.path, version.storedPath),
      importedAt: version.createdAt,
      updatedAt: document.updatedAt,
      lastPageIndex: state?.pageIndex ?? 0,
      epubCfi: epubState?.cfi,
      epubFraction: epubState?.fraction ?? 0,
      epubFontScale: epubState?.fontScale ?? 1,
      epubTheme: epubState?.theme ?? 'light',
    );
  }

  @override
  Future<void> close() => database.close();

  @override
  Future<File> createBackup(File destination) {
    return BackupService(
      database: database,
      libraryRoot: libraryRoot,
      clock: _clock,
    ).createBackup(destination);
  }

  @override
  Future<RestoreSummary> restoreBackup(File source) {
    return BackupService(
      database: database,
      libraryRoot: libraryRoot,
      clock: _clock,
    ).restoreBackup(source);
  }

  @override
  Future<void> deleteDocument(String documentId) async {
    final versions = await (database.select(
      database.documentVersions,
    )..where((table) => table.documentId.equals(documentId))).get();
    if (versions.isEmpty) {
      throw const AppFailure(FailureCode.invalidArgument, '文档不存在');
    }
    await database.transaction(() async {
      await (database.delete(
        database.documents,
      )..where((table) => table.id.equals(documentId))).go();
    });
    for (final version in versions) {
      final remaining =
          await (database.select(database.documentVersions)
                ..where((table) => table.storedPath.equals(version.storedPath))
                ..limit(1))
              .getSingleOrNull();
      if (remaining != null) continue;
      final file = File(p.join(libraryRoot.path, version.storedPath));
      if (await file.exists()) {
        await file.delete();
      }
    }
  }

  Future<String> _sha256OfFile(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }
}

EpubTextAnnotation _epubAnnotationFromRow(EpubTextAnnotationRow row) {
  return EpubTextAnnotation(
    id: row.id,
    documentVersionId: row.documentVersionId,
    spineHref: row.spineHref,
    cfiRange: row.cfiRange,
    exactQuote: row.exactQuote,
    prefix: row.prefix,
    suffix: row.suffix,
    colorArgb: row.colorArgb,
    note: row.note,
    revision: row.revision,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );
}

void _validateAnnotationColor(int value) {
  if (value < 0 || value > 0xFFFFFFFF) {
    throw const AppFailure(FailureCode.invalidArgument, '高亮颜色无效');
  }
}

String? _optionalAnnotationText(String? value) {
  final text = value?.trim();
  return text == null || text.isEmpty ? null : text;
}
