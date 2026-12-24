import 'dart:io';

import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reader_epub/reader_epub.dart';

void main() {
  test('inspects EPUB 3 title, author, language and spine count', () async {
    final info = await inspectEpubFile(
      '../../tests/fixtures/epub/sample-epub3.epub',
    );
    expect(info.title, '山中读书：EPUB 3 示例');
    expect(info.author, '示例作者');
    expect(info.language, 'zh-CN');
    expect(info.spineCount, 3);
    expect(info.isFixedLayout, isFalse);
  });

  test('inspects EPUB 2 title, author, language and spine count', () async {
    final info = await inspectEpubFile(
      '../../tests/fixtures/epub/sample-epub2.epub',
    );
    expect(info.title, '山中读书：EPUB 2 示例');
    expect(info.author, '示例作者');
    expect(info.spineCount, 3);
  });

  test('falls back to NCX docTitle when OPF has no dc:title', () async {
    final info = await inspectEpubFile(
      '../../tests/fixtures/epub/titleless-ncx.epub',
    );
    expect(info.title, '回到马克思');
  });

  test('falls back to cleaned filename when metadata has no title', () async {
    final info = await inspectEpubFile(
      '../../tests/fixtures/epub/titleless.epub',
      fallbackTitle:
          '回到马克思：经济学语境中的哲学话语(第4版) (张一兵) '
          '(z-library.sk, 1lib.sk, z-lib.sk)',
    );
    expect(info.title, '回到马克思：经济学语境中的哲学话语(第4版) (张一兵)');
  });

  test('rejects a non-EPUB zip or plain bytes', () {
    expect(
      () => inspectEpubBytes(<int>[1, 2, 3, 4]),
      throwsA(isA<AppFailure>()),
    );
  });

  test('rejects a zip without EPUB mimetype', () async {
    final bytes = await File('../../tests/fixtures/epub/sample-epub3.epub')
        .readAsBytes();
    // Flip one byte of the uncompressed mimetype payload.
    final index = String.fromCharCodes(bytes).indexOf('application/epub+zip');
    expect(index, greaterThan(0));
    final corrupted = List<int>.of(bytes);
    corrupted[index] = 'x'.codeUnitAt(0);
    expect(() => inspectEpubBytes(corrupted), throwsA(isA<AppFailure>()));
  });
}
