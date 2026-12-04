import 'dart:io';

import 'package:dart_mupdf_donut/dart_mupdf.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ink/ink.dart';
import 'package:pdfium_dart/pdfium_dart.dart';
import 'package:reader_pdf/reader_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('flattens a stroke and preserves searchable page text', () async {
    final pdfium = getPdfium()..FPDF_InitLibrary();
    final directory = await Directory.systemTemp.createTemp('pdf-export-test-');
    final output = File('${directory.path}/exported.pdf');
    try {
      final source = File('../../tests/fixtures/pdf/g0-basic.pdf');
      const versionId = '6f0c2f5e-8a4d-4f7b-9d3e-2b1a4c5d6e7f';
      final stroke = Stroke(
        strokeId: '88888888-8888-4888-8888-888888888888',
        documentVersionId: versionId,
        pageIndex: 0,
        brush: Brush.pen(),
        samples: <StrokeSample>[
          StrokeSample(x: 100, y: 200, pressure: 0.4, relativeMs: 0),
          StrokeSample(x: 150, y: 220, pressure: 0.8, relativeMs: 10),
        ],
      );
      final ok = exportPdfInCurrentIsolate(<String, Object?>{
        'source': source.path,
        'output': output.path,
        'strokes': <String, Object?>{
          '0': <Object?>[stroke.toJson()],
        },
      });
      expect(ok, isTrue);
      final bytes = await output.readAsBytes();
      expect(String.fromCharCodes(bytes.take(8)), '%PDF-1.7');
      final document = Document.openFile(output.path);
      try {
        expect(document.pageCount, 3);
        expect(document.getPage(0).getText(), contains('G0 fixture page 1'));
      } finally {
        document.close();
      }
    } finally {
      pdfium.FPDF_DestroyLibrary();
      await directory.delete(recursive: true);
    }
  });
}
