import 'dart:ffi' as ffi;
import 'dart:io';

import 'package:dart_mupdf_donut/dart_mupdf.dart';
import 'package:ffi/ffi.dart';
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
      } finally {
        document.close();
      }

      final path = output.path.toNativeUtf8();
      FPDF_DOCUMENT? exported;
      FPDF_PAGE? page;
      FPDF_TEXTPAGE? textPage;
      try {
        exported = pdfium.FPDF_LoadDocument(path.cast<ffi.Char>(), ffi.nullptr);
        expect(exported.address, isNot(0));
        page = pdfium.FPDF_LoadPage(exported, 0);
        expect(page.address, isNot(0));
        textPage = pdfium.FPDFText_LoadPage(page);
        expect(pdfium.FPDFText_CountChars(textPage), greaterThan(0));
      } finally {
        if (textPage != null) pdfium.FPDFText_ClosePage(textPage);
        if (page != null) pdfium.FPDF_ClosePage(page);
        if (exported != null) pdfium.FPDF_CloseDocument(exported);
        calloc.free(path);
      }
    } finally {
      pdfium.FPDF_DestroyLibrary();
      await directory.delete(recursive: true);
    }
  });
}
