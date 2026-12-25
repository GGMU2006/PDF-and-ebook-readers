import 'package:flutter_test/flutter_test.dart';
import 'package:reader_epub/reader_epub.dart';

void main() {
  test(
    'EPUB reader annotation bridge payload keeps the CFI and ARGB color',
    () {
      const annotation = EpubReaderAnnotation(
        id: '9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d',
        cfi: 'epubcfi(/6/4[ch1]!/4/2/1:0,/4/2/1:12)',
        colorArgb: 0xFFF3D36B,
      );
      expect(annotation.toJson(), <String, Object?>{
        'id': '9a8b7c6d-5e4f-4a3b-8c2d-1e0f9a8b7c6d',
        'cfi': 'epubcfi(/6/4[ch1]!/4/2/1:0,/4/2/1:12)',
        'colorArgb': 0xFFF3D36B,
      });
    },
  );

  test('EPUB reader selection carries quote and context separately', () {
    const selection = EpubReaderSelection(
      cfi: 'epubcfi(/6/4[ch1]!/4/2/1:0,/4/2/1:4)',
      spineHref: 'Text/chapter1.xhtml',
      quote: '山中读书',
      prefix: '开头',
      suffix: '示例',
    );
    expect(selection.cfi, startsWith('epubcfi('));
    expect(selection.spineHref, 'Text/chapter1.xhtml');
    expect(selection.quote, '山中读书');
    expect(selection.prefix, '开头');
    expect(selection.suffix, '示例');
  });
}
