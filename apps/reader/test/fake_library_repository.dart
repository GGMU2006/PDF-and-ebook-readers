import 'dart:io';

import 'package:domain/domain.dart';
import 'package:ink/ink.dart';
import 'package:storage/storage.dart';

/// In-memory [LibraryRepository] for widget tests; no SQLite or file picker.
final class FakeLibraryRepository implements LibraryRepository {
  FakeLibraryRepository({List<LibraryEntry> entries = const <LibraryEntry>[]})
    : _entries = List<LibraryEntry>.of(entries);

  final List<LibraryEntry> _entries;
  final Map<String, int> _pages = <String, int>{};
  final Map<String, List<PageGeometry>> _geometries =
      <String, List<PageGeometry>>{};
  final Map<String, Map<int, List<Stroke>>> _strokes =
      <String, Map<int, List<Stroke>>>{};
  final Map<String, EpubReadingState> _epubStates =
      <String, EpubReadingState>{};
  final Map<String, List<EpubTextAnnotation>> _epubAnnotations =
      <String, List<EpubTextAnnotation>>{};
  bool closed = false;

  @override
  Future<List<LibraryEntry>> listDocuments() async =>
      List<LibraryEntry>.unmodifiable(_entries);

  @override
  Future<LibraryEntry> importPdf({
    required File sourceFile,
    required String title,
    required int pageCount,
    List<PageGeometry>? pageGeometries,
  }) async {
    throw UnimplementedError('not used in widget tests');
  }

  @override
  Future<LibraryEntry> importEpub({
    required File sourceFile,
    required String title,
    required int spineCount,
  }) async {
    throw UnimplementedError('not used in widget tests');
  }

  @override
  Future<int?> lastPageFor(String documentVersionId) async =>
      _pages[documentVersionId];

  @override
  Future<void> saveReadingState(String documentVersionId, int pageIndex) async {
    _pages[documentVersionId] = pageIndex;
  }

  @override
  Future<EpubReadingState?> epubStateFor(String documentVersionId) async =>
      _epubStates[documentVersionId];

  @override
  Future<void> updateDocumentTitle(String documentId, String title) async {
    final index = _entries.indexWhere(
      (entry) => entry.documentId == documentId,
    );
    if (index < 0) return;
    final old = _entries[index];
    _entries[index] = LibraryEntry(
      documentId: old.documentId,
      versionId: old.versionId,
      title: title,
      format: old.format,
      pageCount: old.pageCount,
      sizeBytes: old.sizeBytes,
      sha256: old.sha256,
      storedPath: old.storedPath,
      filePath: old.filePath,
      importedAt: old.importedAt,
      updatedAt: old.updatedAt,
      lastPageIndex: old.lastPageIndex,
      epubCfi: old.epubCfi,
      epubFraction: old.epubFraction,
      epubFontScale: old.epubFontScale,
      epubTheme: old.epubTheme,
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
    _epubStates[documentVersionId] = EpubReadingState(
      cfi: cfi,
      fraction: fraction,
      fontScale: fontScale,
      theme: theme,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<List<EpubTextAnnotation>> epubTextAnnotationsFor(
    String documentVersionId,
  ) async {
    return List<EpubTextAnnotation>.of(
      _epubAnnotations[documentVersionId] ?? const <EpubTextAnnotation>[],
    );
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
    final now = DateTime.now();
    final annotation = EpubTextAnnotation(
      id: newEntityId(),
      documentVersionId: documentVersionId,
      spineHref: spineHref,
      cfiRange: cfiRange,
      exactQuote: exactQuote,
      prefix: prefix,
      suffix: suffix,
      colorArgb: colorArgb,
      note: note,
      revision: 1,
      createdAt: now,
      updatedAt: now,
    );
    _epubAnnotations
        .putIfAbsent(
          documentVersionId,
          () => <EpubTextAnnotation>[],
        )
        .add(annotation);
    return annotation;
  }

  @override
  Future<EpubTextAnnotation> updateEpubTextAnnotation({
    required String annotationId,
    required int colorArgb,
    String? note,
  }) async {
    for (final list in _epubAnnotations.values) {
      final index = list.indexWhere((a) => a.id == annotationId);
      if (index < 0) continue;
      final old = list[index];
      final updated = EpubTextAnnotation(
        id: old.id,
        documentVersionId: old.documentVersionId,
        spineHref: old.spineHref,
        cfiRange: old.cfiRange,
        exactQuote: old.exactQuote,
        prefix: old.prefix,
        suffix: old.suffix,
        colorArgb: colorArgb,
        note: note,
        revision: old.revision + 1,
        createdAt: old.createdAt,
        updatedAt: DateTime.now(),
      );
      list[index] = updated;
      return updated;
    }
    throw StateError('annotation not found');
  }

  @override
  Future<void> deleteEpubTextAnnotation(String annotationId) async {
    for (final list in _epubAnnotations.values) {
      list.removeWhere((a) => a.id == annotationId);
    }
  }

  @override
  Future<void> savePageGeometries(
    String documentVersionId,
    List<PageGeometry> pages,
  ) async {
    _geometries[documentVersionId] = List<PageGeometry>.of(pages);
  }

  @override
  Future<List<PageGeometry>> pageGeometriesFor(String documentVersionId) async {
    return List<PageGeometry>.of(
      _geometries[documentVersionId] ?? const <PageGeometry>[],
    );
  }

  @override
  Future<Map<int, List<Stroke>>> strokesForVersion(
    String documentVersionId,
  ) async {
    final pages = _strokes[documentVersionId];
    if (pages == null) return <int, List<Stroke>>{};
    return <int, List<Stroke>>{
      for (final entry in pages.entries)
        entry.key: List<Stroke>.of(entry.value),
    };
  }

  @override
  Future<void> replacePageStrokes(
    String documentVersionId,
    int pageIndex,
    List<Stroke> strokes,
  ) async {
    final pages = _strokes.putIfAbsent(
      documentVersionId,
      () => <int, List<Stroke>>{},
    );
    pages[pageIndex] = List<Stroke>.of(strokes);
  }

  @override
  Future<File> createBackup(File destination) async {
    throw UnimplementedError('not used in widget tests');
  }

  @override
  Future<RestoreSummary> restoreBackup(File source) async {
    throw UnimplementedError('not used in widget tests');
  }

  @override
  Future<void> deleteDocument(String documentId) async {
    _entries.removeWhere((entry) => entry.documentId == documentId);
  }

  @override
  Future<void> close() async {
    closed = true;
  }
}

LibraryEntry testEntry({
  String title = 'Test Book',
  int pageCount = 12,
  int lastPageIndex = 3,
  String format = 'pdf',
  double epubFraction = 0,
  String? epubCfi,
  String? filePath,
}) {
  final now = DateTime.utc(2026, 12, 2);
  return LibraryEntry(
    documentId: '11111111-1111-4111-8111-111111111111',
    versionId: '22222222-2222-4222-8222-222222222222',
    title: title,
    format: format,
    pageCount: pageCount,
    sizeBytes: 1024,
    sha256: List<String>.filled(64, 'a').join(),
    storedPath: 'test.pdf',
    filePath: filePath ?? r'F:\tmp\test.pdf',
    importedAt: now,
    updatedAt: now,
    lastPageIndex: lastPageIndex,
    epubCfi: epubCfi,
    epubFraction: epubFraction,
  );
}
