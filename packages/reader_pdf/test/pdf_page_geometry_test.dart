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

  test('infers a non-default UserUnit from the engine page size', () async {
    final pdfium = getPdfium()..FPDF_InitLibrary();
    final directory = await Directory.systemTemp.createTemp('userunit-test-');
    final file = File('${directory.path}/userunit.pdf');
    try {
      await file.writeAsString(_minimalPdf(userUnit: 2));
      final pages = await readPdfPageGeometries(file.path);
      expect(pages, hasLength(1));
      expect(pages.single.mediaBox.width, closeTo(100, 0.01));
      expect(pages.single.mediaBox.height, closeTo(200, 0.01));
      expect(pages.single.userUnit, closeTo(2, 0.01));
      expect(pages.single.displaySize.width, closeTo(200, 0.01));
      expect(pages.single.displaySize.height, closeTo(400, 0.01));
    } finally {
      pdfium.FPDF_DestroyLibrary();
      await directory.delete(recursive: true);
    }
  });
}

/// Minimal one-page PDF with a configurable `/UserUnit`, used to prove the
/// engine-vs-CropBox inference without adding a binary fixture.
String _minimalPdf({required double userUnit}) {
  final objects = <String>[
    '<< /Type /Catalog /Pages 2 0 R >>',
    '<< /Type /Pages /Kids [3 0 R] /Count 1 >>',
    '<< /Type /Page /Parent 2 0 R /MediaBox [0 0 100 200] '
        '/UserUnit $userUnit /Contents 4 0 R /Resources << >> >>',
    '<< /Length 0 >>\nstream\n\nendstream',
  ];
  final buffer = StringBuffer('%PDF-1.4\n');
  final offsets = <int>[];
  for (var index = 0; index < objects.length; index++) {
    offsets.add(buffer.length);
    buffer.write('${index + 1} 0 obj\n${objects[index]}\nendobj\n');
  }
  final xrefOffset = buffer.length;
  buffer.write('xref\n0 ${objects.length + 1}\n');
  buffer.write('0000000000 65535 f \n');
  for (final offset in offsets) {
    buffer.write('${offset.toString().padLeft(10, '0')} 00000 n \n');
  }
  buffer.write(
    'trailer\n<< /Size ${objects.length + 1} /Root 1 0 R >>\n'
    'startxref\n$xrefOffset\n%%EOF\n',
  );
  return buffer.toString();
}
