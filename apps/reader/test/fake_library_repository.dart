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
  Future<int?> lastPageFor(String documentVersionId) async =>
      _pages[documentVersionId];

  @override
  Future<void> saveReadingState(String documentVersionId, int pageIndex) async {
    _pages[documentVersionId] = pageIndex;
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
}) {
  final now = DateTime.utc(2026, 12, 2);
  return LibraryEntry(
    documentId: '11111111-1111-4111-8111-111111111111',
    versionId: '22222222-2222-4222-8222-222222222222',
    title: title,
    format: 'pdf',
    pageCount: pageCount,
    sizeBytes: 1024,
    sha256: List<String>.filled(64, 'a').join(),
    storedPath: 'test.pdf',
    filePath: r'F:\tmp\test.pdf',
    importedAt: now,
    updatedAt: now,
    lastPageIndex: lastPageIndex,
  );
}
