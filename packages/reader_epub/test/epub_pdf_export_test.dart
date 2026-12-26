import 'package:flutter_test/flutter_test.dart';
import 'package:reader_epub/reader_epub.dart';

void main() {
  test('EPUB PDF export page keeps the CFI, fraction and page details', () {
    const page = EpubPdfExportPage(
      cfi: 'epubcfi(/6/4[ch1]!/4/2/1:0,/4/2/1:12)',
      fraction: 0.42,
      sectionIndex: 2,
      page: 3,
      pages: 11,
    );

    expect(page.cfi, 'epubcfi(/6/4[ch1]!/4/2/1:0,/4/2/1:12)');
    expect(page.fraction, 0.42);
    expect(page.sectionIndex, 2);
    expect(page.page, 3);
    expect(page.pages, 11);
  });
}
