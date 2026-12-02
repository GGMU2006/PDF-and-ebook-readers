import 'dart:io';

import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfium_dart/pdfium_dart.dart';
import 'package:reader_pdf/reader_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('extracts MediaBox/CropBox/rotation from the fixture PDF', () async {
    // Avoid pdfrxFlutterInitialize here: it requires path_provider plugins,
    // which plain Flutter tests do not implement. Initialize PDFium directly
    // for this low-level extraction test.
    final pdfium = getPdfium()..FPDF_InitLibrary();
    try {
      final file = File('../../tests/fixtures/pdf/g0-basic.pdf');
      expect(file.existsSync(), isTrue, reason: file.absolute.path);

      final pages = await readPdfPageGeometries(file.path);
      expect(pages, hasLength(3));

      expect(pages[0].mediaBox.left, 0);
      expect(pages[0].mediaBox.bottom, 0);
      expect(pages[0].mediaBox.right, closeTo(595, 0.01));
      expect(pages[0].mediaBox.top, closeTo(842, 0.01));
      expect(pages[0].rotation, PageRotation.none);
      expect(pages[0].displaySize.width, closeTo(595, 0.01));
      expect(pages[0].displaySize.height, closeTo(842, 0.01));

      expect(pages[1].displaySize.width, closeTo(842, 0.01));
      expect(pages[1].displaySize.height, closeTo(595, 0.01));

      expect(pages[2].rotation, PageRotation.clockwise90);
      expect(pages[2].displaySize.width, closeTo(842, 0.01));
      expect(pages[2].displaySize.height, closeTo(595, 0.01));
      expect(pages[2].userUnit, 1);
    } finally {
      pdfium.FPDF_DestroyLibrary();
    }
  });
}
