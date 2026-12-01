import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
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
}
