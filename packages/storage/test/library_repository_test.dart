import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ink/ink.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:storage/storage.dart';

void main() {
  late Directory temp;
  late ReaderDatabase database;
  late DriftLibraryRepository repository;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('reader-storage-test-');
    database = ReaderDatabase(NativeDatabase.memory());
    repository = DriftLibraryRepository.forTesting(
      database: database,
      libraryRoot: Directory(p.join(temp.path, 'library')),
    );
  });

  tearDown(() async {
    await database.close();
    await temp.delete(recursive: true);
  });

  Future<File> sourcePdf(List<int> bytes) async {
    final file = File(p.join(temp.path, 'source.pdf'));
    await file.writeAsBytes(bytes);
    return file;
  }

  test(
    'imports a PDF, copies it into the managed library and deduplicates',
    () async {
      final source = await sourcePdf(<int>[37, 80, 68, 70, 1, 2, 3]);
      final entry = await repository.importPdf(
        sourceFile: source,
        title: 'My PDF',
        pageCount: 5,
      );

      expect(entry.title, 'My PDF');
      expect(entry.pageCount, 5);
      expect(entry.lastPageIndex, 0);
      expect(entry.sha256, hasLength(64));
      expect(await File(entry.filePath).exists(), isTrue);
      expect((await File(entry.filePath).readAsBytes()).length, 7);

      final listed = await repository.listDocuments();
      expect(listed, hasLength(1));
      expect(listed.single.versionId, entry.versionId);

      final duplicate = await repository.importPdf(
        sourceFile: source,
        title: 'Another title',
        pageCount: 5,
      );
      expect(duplicate.versionId, entry.versionId);
      expect(await repository.listDocuments(), hasLength(1));
    },
  );

  test('updates a document title after metadata repair', () async {
    final source = await sourcePdf(<int>[9, 8, 7, 6]);
    final entry = await repository.importPdf(
      sourceFile: source,
      title: '未命名 EPUB',
      pageCount: 2,
    );
    await repository.updateDocumentTitle(entry.documentId, '  回到马克思  ');
    final listed = await repository.listDocuments();
    expect(listed.single.title, '回到马克思');
    expect(
      () => repository.updateDocumentTitle(entry.documentId, '   '),
      throwsA(isA<AppFailure>()),
    );
  });

  test('reading state is persisted per document version', () async {
    final source = await sourcePdf(<int>[1, 2, 3, 4]);
    final entry = await repository.importPdf(
      sourceFile: source,
      title: 'Position test',
      pageCount: 10,
    );

    expect(await repository.lastPageFor(entry.versionId), isNull);
    await repository.saveReadingState(entry.versionId, 7);
    expect(await repository.lastPageFor(entry.versionId), 7);

    final listed = await repository.listDocuments();
    expect(listed.single.lastPageIndex, 7);
  });

  test('stores and replaces page geometries for a version', () async {
    final source = await sourcePdf(<int>[9, 8, 7]);
    final portrait = PageGeometry.standard(width: 595, height: 842);
    final rotated = PageGeometry(
      mediaBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 595, top: 842),
      cropBox: PdfRect.fromLTRB(left: 10, bottom: 20, right: 585, top: 822),
      rotation: PageRotation.clockwise90,
      userUnit: 1,
    );
    final entry = await repository.importPdf(
      sourceFile: source,
      title: 'Geometry test',
      pageCount: 2,
      pageGeometries: <PageGeometry>[portrait, rotated],
    );

    final stored = await repository.pageGeometriesFor(entry.versionId);
    expect(stored, hasLength(2));
    expect(stored[0].displaySize.width, 595);
    expect(stored[0].displaySize.height, 842);
    expect(stored[1].rotation, PageRotation.clockwise90);
    expect(stored[1].displaySize.width, 802);
    expect(stored[1].displaySize.height, 575);

    final replacement = PageGeometry.standard(width: 300, height: 400);
    await repository.savePageGeometries(entry.versionId, <PageGeometry>[
      replacement,
    ]);
    final replaced = await repository.pageGeometriesFor(entry.versionId);
    expect(replaced, hasLength(1));
    expect(replaced.single.displaySize.width, 300);
  });

  test('rejects missing files and invalid page counts', () async {
    await expectLater(
      repository.importPdf(
        sourceFile: File(p.join(temp.path, 'missing.pdf')),
        title: 'missing',
        pageCount: 1,
      ),
      throwsA(isA<Exception>()),
    );
    final source = await sourcePdf(<int>[1]);
    await expectLater(
      repository.importPdf(
        sourceFile: source,
        title: 'bad pages',
        pageCount: 0,
      ),
      throwsA(isA<Exception>()),
    );
  });

  test('saveReadingState rejects unknown versions', () async {
    await expectLater(
      repository.saveReadingState('00000000-0000-4000-8000-000000000000', 1),
      throwsA(isA<Exception>()),
    );
  });

  test('replaces page strokes and clears them atomically', () async {
    final source = await sourcePdf(<int>[5, 4, 3]);
    final entry = await repository.importPdf(
      sourceFile: source,
      title: 'Stroke test',
      pageCount: 2,
    );
    final first = _testStroke(
      documentVersionId: entry.versionId,
      pageIndex: 0,
      strokeId: '44444444-4444-4444-8444-444444444444',
    );
    final second = _testStroke(
      documentVersionId: entry.versionId,
      pageIndex: 0,
      strokeId: '55555555-5555-4555-8555-555555555555',
    );

    await repository.replacePageStrokes(entry.versionId, 0, <Stroke>[
      first,
      second,
    ]);
    final stored = await repository.strokesForVersion(entry.versionId);
    expect(stored[0], hasLength(2));
    expect(stored[0]![0].strokeId, first.strokeId);
    expect(stored[0]![1].strokeId, second.strokeId);

    await repository.replacePageStrokes(entry.versionId, 0, const <Stroke>[]);
    expect(await repository.strokesForVersion(entry.versionId), isEmpty);
  });

  test(
    'imports an EPUB and persists CFI, progress, font size and theme',
    () async {
      final source = File('../../tests/fixtures/epub/sample-epub3.epub');
      final entry = await repository.importEpub(
        sourceFile: source,
        title: '山中读书：EPUB 3 示例',
        spineCount: 3,
      );
      expect(entry.format, 'epub');
      expect(entry.isEpub, isTrue);
      expect(entry.pageCount, 3);
      expect(entry.filePath, endsWith('.epub'));
      expect(await File(entry.filePath).exists(), isTrue);

      await repository.saveEpubState(
        documentVersionId: entry.versionId,
        cfi: '/6/4[ch1]!/4/2',
        fraction: 0.42,
        fontScale: 1.25,
        theme: 'sepia',
      );
      final state = await repository.epubStateFor(entry.versionId);
      expect(state, isNotNull);
      expect(state!.cfi, '/6/4[ch1]!/4/2');
      expect(state.fraction, 0.42);
      expect(state.fontScale, 1.25);
      expect(state.theme, 'sepia');

      final listed = await repository.listDocuments();
      expect(listed.single.epubCfi, '/6/4[ch1]!/4/2');
      expect(listed.single.epubFraction, 0.42);
      expect(listed.single.epubFontScale, 1.25);
      expect(listed.single.epubTheme, 'sepia');

      final duplicate = await repository.importEpub(
        sourceFile: source,
        title: '另一个标题',
        spineCount: 3,
      );
      expect(duplicate.versionId, entry.versionId);
      expect(await repository.listDocuments(), hasLength(1));
    },
  );

  test('stores, updates and deletes EPUB text annotations', () async {
    final source = File('../../tests/fixtures/epub/sample-epub3.epub');
    final entry = await repository.importEpub(
      sourceFile: source,
      title: '山中读书：EPUB 3 示例',
      spineCount: 3,
    );
    final annotation = await repository.addEpubTextAnnotation(
      documentVersionId: entry.versionId,
      spineHref: 'Text/chapter1.xhtml',
      cfiRange: 'epubcfi(/6/4[ch1]!/4/2/1:0,/4/2/1:12)',
      exactQuote: '山中读书',
      prefix: '开头',
      suffix: '示例',
      colorArgb: 0xFFF3D36B,
      note: '重点',
    );
    expect(annotation.documentVersionId, entry.versionId);
    expect(annotation.spineHref, 'Text/chapter1.xhtml');
    expect(annotation.cfiRange, startsWith('epubcfi('));
    expect(annotation.exactQuote, '山中读书');
    expect(annotation.prefix, '开头');
    expect(annotation.suffix, '示例');
    expect(annotation.colorArgb, 0xFFF3D36B);
    expect(annotation.note, '重点');
    expect(annotation.revision, 1);

    final listed = await repository.epubTextAnnotationsFor(entry.versionId);
    expect(listed, hasLength(1));
    expect(listed.single.id, annotation.id);

    final updated = await repository.updateEpubTextAnnotation(
      annotationId: annotation.id,
      colorArgb: 0xFF9BC4EF,
      note: '  修改后的批注  ',
    );
    expect(updated.colorArgb, 0xFF9BC4EF);
    expect(updated.note, '修改后的批注');
    expect(updated.revision, 2);
    expect(updated.cfiRange, annotation.cfiRange);
    expect(updated.createdAt, listed.single.createdAt);
    expect(updated.exactQuote, annotation.exactQuote);

    await expectLater(
      repository.addEpubTextAnnotation(
        documentVersionId: entry.versionId,
        spineHref: 'Text/chapter1.xhtml',
        cfiRange: annotation.cfiRange,
        exactQuote: '另一段文字',
        colorArgb: 0xFFF3D36B,
      ),
      throwsA(isA<AppFailure>()),
    );
    await expectLater(
      repository.addEpubTextAnnotation(
        documentVersionId: entry.versionId,
        spineHref: 'Text/chapter1.xhtml',
        cfiRange: '/6/4',
        exactQuote: '文字',
        colorArgb: 0xFFF3D36B,
      ),
      throwsA(isA<AppFailure>()),
    );

    await repository.deleteEpubTextAnnotation(annotation.id);
    expect(await repository.epubTextAnnotationsFor(entry.versionId), isEmpty);
    await expectLater(
      repository.updateEpubTextAnnotation(
        annotationId: annotation.id,
        colorArgb: 0xFFF3D36B,
      ),
      throwsA(isA<AppFailure>()),
    );
  });

  test('backup includes EPUB file and EPUB reading state', () async {
    final source = File('../../tests/fixtures/epub/sample-epub2.epub');
    final entry = await repository.importEpub(
      sourceFile: source,
      title: '山中读书：EPUB 2 示例',
      spineCount: 3,
    );
    await repository.saveEpubState(
      documentVersionId: entry.versionId,
      cfi: '/6/4[ch2]!/4/2',
      fraction: 0.63,
      fontScale: 1.1,
      theme: 'dark',
    );
    final annotation = await repository.addEpubTextAnnotation(
      documentVersionId: entry.versionId,
      spineHref: 'Text/chapter2.xhtml',
      cfiRange: 'epubcfi(/6/4[ch2]!/4/2/1:0,/4/2/1:16)',
      exactQuote: '第二段选文',
      prefix: '前后',
      suffix: '文',
      colorArgb: 0xFFF3D36B,
      note: '备份里的批注',
    );
    final backup = File(p.join(temp.path, 'epub-backup.zip'));
    await repository.createBackup(backup);

    await repository.deleteDocument(entry.documentId);
    expect(await repository.listDocuments(), isEmpty);
    expect(await repository.epubTextAnnotationsFor(entry.versionId), isEmpty);
    expect(await File(entry.filePath).exists(), isFalse);

    final summary = await repository.restoreBackup(backup);
    expect(summary.documentsAdded, 1);
    expect(summary.filesAdded, 1);
    final restored = await repository.listDocuments();
    expect(restored, hasLength(1));
    expect(restored.single.isEpub, isTrue);
    expect(await File(restored.single.filePath).exists(), isTrue);
    final state = await repository.epubStateFor(restored.single.versionId);
    expect(state, isNotNull);
    expect(state!.cfi, '/6/4[ch2]!/4/2');
    expect(state.fraction, 0.63);
    expect(state.fontScale, 1.1);
    expect(state.theme, 'dark');
    final restoredAnnotations = await repository.epubTextAnnotationsFor(
      restored.single.versionId,
    );
    expect(restoredAnnotations, hasLength(1));
    expect(restoredAnnotations.single.id, annotation.id);
    expect(restoredAnnotations.single.exactQuote, '第二段选文');
    expect(restoredAnnotations.single.note, '备份里的批注');
    expect(restoredAnnotations.single.colorArgb, 0xFFF3D36B);
    expect(restoredAnnotations.single.prefix, '前后');
    expect(restoredAnnotations.single.suffix, '文');
  });

  test('backs up, deletes and restores a document with its stroke', () async {
    final source = await sourcePdf(<int>[1, 2, 3, 4, 5]);
    final entry = await repository.importPdf(
      sourceFile: source,
      title: 'Backup test',
      pageCount: 2,
    );
    final stroke = _testStroke(
      documentVersionId: entry.versionId,
      pageIndex: 0,
      strokeId: '66666666-6666-4666-8666-666666666666',
    );
    await repository.replacePageStrokes(entry.versionId, 0, <Stroke>[stroke]);

    final backup = File(p.join(temp.path, 'library-backup.zip'));
    await repository.createBackup(backup);
    expect(await backup.length(), greaterThan(0));

    await repository.deleteDocument(entry.documentId);
    expect(await repository.listDocuments(), isEmpty);
    expect(await File(entry.filePath).exists(), isFalse);

    final summary = await repository.restoreBackup(backup);
    expect(summary.documentsAdded, 1);
    expect(summary.filesAdded, 1);
    final restored = await repository.listDocuments();
    expect(restored, hasLength(1));
    expect(restored.single.title, 'Backup test');
    expect(await File(restored.single.filePath).exists(), isTrue);
    final strokes = await repository.strokesForVersion(
      restored.single.versionId,
    );
    expect(strokes[0], hasLength(1));
    expect(strokes[0]!.single.strokeId, stroke.strokeId);
  });

  test('restores a schema v3 backup without the EPUB state table', () async {
    final source = await sourcePdf(<int>[1, 2, 3, 4, 5]);
    final entry = await repository.importPdf(
      sourceFile: source,
      title: 'Legacy backup PDF',
      pageCount: 4,
    );
    await repository.saveReadingState(entry.versionId, 2);
    final backup = File(p.join(temp.path, 'v4-native.zip'));
    await repository.createBackup(backup);

    final decoded = ZipDecoder().decodeBytes(await backup.readAsBytes());
    final legacy = Archive();
    for (final file in decoded) {
      if (!file.isFile) continue;
      var bytes = file.readBytes();
      if (file.name == 'reader.sqlite' && bytes != null) {
        final snapshot = File(p.join(temp.path, 'legacy.sqlite'));
        await snapshot.writeAsBytes(bytes, flush: true);
        final raw = sqlite.sqlite3.open(snapshot.path);
        raw.execute('DROP TABLE epub_reading_states');
        raw.execute('DROP TABLE epub_text_annotations');
        raw.execute('PRAGMA user_version = 3');
        raw.close();
        bytes = await snapshot.readAsBytes();
      } else if (file.name == 'manifest.json' && bytes != null) {
        final manifest = jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
        manifest['schemaVersion'] = 3;
        bytes = utf8.encode(jsonEncode(manifest));
      }
      legacy.addFile(ArchiveFile(file.name, bytes!.length, bytes));
    }
    final legacyBackup = File(p.join(temp.path, 'v3-backup.zip'));
    await legacyBackup.writeAsBytes(ZipEncoder().encode(legacy), flush: true);

    await repository.deleteDocument(entry.documentId);
    final summary = await repository.restoreBackup(legacyBackup);
    expect(summary.documentsAdded, 1);
    expect(await repository.listDocuments(), hasLength(1));
    expect(await repository.lastPageFor(entry.versionId), 2);
  });

  test(
    'restores a schema v4 backup after the annotation table exists',
    () async {
      final source = File('../../tests/fixtures/epub/sample-epub2.epub');
      final entry = await repository.importEpub(
        sourceFile: source,
        title: '旧版 EPUB',
        spineCount: 3,
      );
      await repository.saveEpubState(
        documentVersionId: entry.versionId,
        cfi: '/6/4[ch2]!/4/2',
        fraction: 0.5,
        fontScale: 1,
        theme: 'light',
      );
      await repository.addEpubTextAnnotation(
        documentVersionId: entry.versionId,
        spineHref: 'Text/chapter2.xhtml',
        cfiRange: 'epubcfi(/6/4[ch2]!/4/2/1:0,/4/2/1:8)',
        exactQuote: '旧备份中的选文',
        colorArgb: 0xFFF3D36B,
      );
      final backup = File(p.join(temp.path, 'v5-native.zip'));
      await repository.createBackup(backup);

      final decoded = ZipDecoder().decodeBytes(await backup.readAsBytes());
      final legacy = Archive();
      for (final file in decoded) {
        if (!file.isFile) continue;
        var bytes = file.readBytes();
        if (file.name == 'reader.sqlite' && bytes != null) {
          final snapshot = File(p.join(temp.path, 'v4.sqlite'));
          await snapshot.writeAsBytes(bytes, flush: true);
          final raw = sqlite.sqlite3.open(snapshot.path);
          raw.execute('DROP TABLE epub_text_annotations');
          raw.execute('PRAGMA user_version = 4');
          raw.close();
          bytes = await snapshot.readAsBytes();
        } else if (file.name == 'manifest.json' && bytes != null) {
          final manifest =
              jsonDecode(utf8.decode(bytes)) as Map<String, Object?>;
          manifest['schemaVersion'] = 4;
          bytes = utf8.encode(jsonEncode(manifest));
        }
        legacy.addFile(ArchiveFile(file.name, bytes!.length, bytes));
      }
      final legacyBackup = File(p.join(temp.path, 'v4-backup.zip'));
      await legacyBackup.writeAsBytes(ZipEncoder().encode(legacy), flush: true);

      await repository.deleteDocument(entry.documentId);
      final summary = await repository.restoreBackup(legacyBackup);
      expect(summary.documentsAdded, 1);
      final restored = await repository.listDocuments();
      expect(restored, hasLength(1));
      final state = await repository.epubStateFor(restored.single.versionId);
      expect(state, isNotNull);
      expect(state!.cfi, '/6/4[ch2]!/4/2');
      expect(
        await repository.epubTextAnnotationsFor(restored.single.versionId),
        isEmpty,
      );
    },
  );

  test('migrates a v1 database to v5 and preserves library rows', () async {
    final path = p.join(temp.path, 'v1.sqlite');
    final raw = sqlite.sqlite3.open(path);
    raw.execute('PRAGMA user_version = 1');
    raw.execute('''
      CREATE TABLE documents (
        id TEXT NOT NULL PRIMARY KEY,
        title TEXT NOT NULL,
        format TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    raw.execute('''
      CREATE TABLE document_versions (
        id TEXT NOT NULL PRIMARY KEY,
        document_id TEXT NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
        sha256 TEXT NOT NULL,
        size_bytes INTEGER NOT NULL,
        format TEXT NOT NULL,
        page_count INTEGER NOT NULL,
        stored_path TEXT NOT NULL,
        importer_version TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    raw.execute('''
      CREATE TABLE library_assets (
        id TEXT NOT NULL PRIMARY KEY,
        sha256 TEXT NOT NULL,
        relative_path TEXT NOT NULL,
        media_type TEXT NOT NULL,
        size_bytes INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    raw.execute('''
      CREATE TABLE reading_states (
        document_version_id TEXT NOT NULL PRIMARY KEY
          REFERENCES document_versions(id) ON DELETE CASCADE,
        page_index INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    raw.execute(
      'INSERT INTO documents (id, title, format, created_at, updated_at) '
      'VALUES (?, ?, ?, ?, ?)',
      <Object?>[
        '11111111-1111-4111-8111-111111111111',
        'M1 book',
        'pdf',
        100,
        100,
      ],
    );
    raw.execute(
      'INSERT INTO document_versions '
      '(id, document_id, sha256, size_bytes, format, page_count, stored_path, '
      'importer_version, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      <Object?>[
        '22222222-2222-4222-8222-222222222222',
        '11111111-1111-4111-8111-111111111111',
        List<String>.filled(64, 'a').join(),
        123,
        'pdf',
        3,
        'a.pdf',
        'm1',
        100,
      ],
    );
    raw.execute(
      'INSERT INTO reading_states '
      '(document_version_id, page_index, updated_at) VALUES (?, ?, ?)',
      <Object?>['22222222-2222-4222-8222-222222222222', 2, 100],
    );
    raw.close();

    final migrated = ReaderDatabase(NativeDatabase(File(path)));
    final migratedRepository = DriftLibraryRepository.forTesting(
      database: migrated,
      libraryRoot: Directory(p.join(temp.path, 'migrated-library')),
    );
    try {
      final documents = await migrated.select(migrated.documents).get();
      expect(documents, hasLength(1));
      expect(documents.single.title, 'M1 book');

      final states = await migrated.select(migrated.readingStates).get();
      expect(states.single.pageIndex, 2);
      expect(
        await migratedRepository.pageGeometriesFor(
          '22222222-2222-4222-8222-222222222222',
        ),
        isEmpty,
      );

      await migratedRepository.savePageGeometries(
        '22222222-2222-4222-8222-222222222222',
        <PageGeometry>[PageGeometry.standard(width: 595, height: 842)],
      );
      expect(
        await migratedRepository.pageGeometriesFor(
          '22222222-2222-4222-8222-222222222222',
        ),
        hasLength(1),
      );

      final stroke = _testStroke(
        documentVersionId: '22222222-2222-4222-8222-222222222222',
        pageIndex: 2,
        strokeId: '33333333-3333-4333-8333-333333333333',
      );
      await migratedRepository.replacePageStrokes(
        '22222222-2222-4222-8222-222222222222',
        2,
        <Stroke>[stroke],
      );
      final restored = await migratedRepository.strokesForVersion(
        '22222222-2222-4222-8222-222222222222',
      );
      expect(restored[2], hasLength(1));
      expect(restored[2]!.single.strokeId, stroke.strokeId);
      final version = await migrated
          .customSelect('PRAGMA user_version')
          .getSingle();
      expect(version.read<int>('user_version'), 5);
      expect(await migrated.select(migrated.epubReadingStates).get(), isEmpty);
      expect(
        await migrated.select(migrated.epubTextAnnotations).get(),
        isEmpty,
      );
    } finally {
      await migrated.close();
    }
  });
}

Stroke _testStroke({
  required String documentVersionId,
  required int pageIndex,
  required String strokeId,
}) {
  return Stroke(
    strokeId: strokeId,
    documentVersionId: documentVersionId,
    pageIndex: pageIndex,
    brush: Brush.pen(),
    samples: <StrokeSample>[
      StrokeSample(x: 10, y: 20, pressure: 0.5, relativeMs: 0),
      StrokeSample(x: 30, y: 40, pressure: 0.8, relativeMs: 10),
    ],
  );
}
