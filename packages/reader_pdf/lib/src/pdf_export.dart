import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:typed_data';

import 'package:domain/domain.dart';
import 'package:ffi/ffi.dart';
import 'package:ink/ink.dart';
import 'package:pdfium_dart/pdfium_dart.dart';
import 'package:pdfrx/pdfrx.dart';

/// Result of a PDF export.
final class PdfExportResult {
  const PdfExportResult({required this.outputPath, required this.pageCount});

  final String outputPath;
  final int pageCount;
}

/// Exports a PDF with persisted strokes flattened into page content.
///
/// PDFium is only ever called on pdfrx's background worker isolate via
/// [PdfrxEntryFunctions.compute]. Calling PDFium from the UI isolate crashes
/// on Android with "Cannot invoke native callback from a different isolate".
final class PdfExportService {
  const PdfExportService();

  Future<PdfExportResult> export({
    required String sourcePdfPath,
    required String outputPdfPath,
    required Map<int, List<Stroke>> strokesByPage,
  }) async {
    final source = File(sourcePdfPath);
    if (!await source.exists()) {
      throw const AppFailure(FailureCode.fileMissing, '要导出的 PDF 不存在');
    }
    if (strokesByPage.isEmpty) {
      await source.copy(outputPdfPath);
      return PdfExportResult(outputPath: outputPdfPath, pageCount: 0);
    }
    final request = <String, Object?>{
      'source': sourcePdfPath,
      'output': outputPdfPath,
      'strokes': <String, Object?>{
        for (final entry in strokesByPage.entries)
          '${entry.key}': <Object?>[
            for (final stroke in entry.value) stroke.toJson(),
          ],
      },
    };
    final ok = await PdfrxEntryFunctions.instance.compute(
      exportPdfInCurrentIsolate,
      request,
    );
    if (!ok) {
      throw const AppFailure(FailureCode.pdfRender, 'PDF 导出失败');
    }
    return PdfExportResult(
      outputPath: outputPdfPath,
      pageCount: strokesByPage.length,
    );
  }
}

/// Exports using PDFium already initialized in the current isolate.
///
/// This is the worker callback for [PdfExportService] and is also exposed for
/// native tests. Do not call it from the Flutter UI isolate while pdfrx is
/// active; use [PdfExportService.export].
bool exportPdfInCurrentIsolate(Map<String, Object?> request) {
  final sourcePath = request['source'];
  final outputPath = request['output'];
  final rawStrokes = request['strokes'];
  if (sourcePath is! String || outputPath is! String || rawStrokes is! Map) {
    throw const AppFailure(FailureCode.invalidArgument, '导出参数无效');
  }
  final pdfium = getPdfium();
  final path = sourcePath.toNativeUtf8();
  FPDF_DOCUMENT? document;
  final bytes = BytesBuilder(copy: true);
  ffi.NativeCallable<
    ffi.Int Function(
      ffi.Pointer<FPDF_FILEWRITE_>,
      ffi.Pointer<ffi.Void>,
      ffi.UnsignedLong,
    )
  >?
  writeCallable;
  ffi.Pointer<FPDF_FILEWRITE_>? fileWrite;
  try {
    document = pdfium.FPDF_LoadDocument(path.cast<ffi.Char>(), ffi.nullptr);
    if (document.address == 0) {
      throw const AppFailure(FailureCode.pdfOpen, 'PDFium 无法打开要导出的 PDF');
    }
    final pageCount = pdfium.FPDF_GetPageCount(document);
    for (final entry in rawStrokes.entries) {
      final pageIndex = int.tryParse('${entry.key}');
      final rawPageStrokes = entry.value;
      if (pageIndex == null ||
          pageIndex < 0 ||
          pageIndex >= pageCount ||
          rawPageStrokes is! List) {
        throw const AppFailure(FailureCode.invalidArgument, '导出笔迹页索引无效');
      }
      final page = pdfium.FPDF_LoadPage(document, pageIndex);
      if (page.address == 0) {
        throw AppFailure(
          FailureCode.pdfRender,
          'PDFium 无法加载第 ${pageIndex + 1} 页',
        );
      }
      try {
        for (final rawStroke in rawPageStrokes) {
          final stroke = Stroke.fromJson(rawStroke);
          _appendStroke(pdfium, page, stroke);
        }
        if (pdfium.FPDFPage_GenerateContent(page) == 0) {
          throw AppFailure(FailureCode.pdfRender, '第 ${pageIndex + 1} 页内容生成失败');
        }
      } finally {
        pdfium.FPDF_ClosePage(page);
      }
    }

    writeCallable =
        ffi.NativeCallable<
          ffi.Int Function(
            ffi.Pointer<FPDF_FILEWRITE_>,
            ffi.Pointer<ffi.Void>,
            ffi.UnsignedLong,
          )
        >.isolateLocal((
          ffi.Pointer<FPDF_FILEWRITE_> self,
          ffi.Pointer<ffi.Void> data,
          int size,
        ) {
          bytes.add(data.cast<ffi.Uint8>().asTypedList(size));
          return 1;
        }, exceptionalReturn: 0);
    fileWrite = calloc<FPDF_FILEWRITE_>();
    fileWrite.ref.version = 1;
    fileWrite.ref.WriteBlock = writeCallable.nativeFunction;
    if (pdfium.FPDF_SaveAsCopy(document, fileWrite.cast<FPDF_FILEWRITE>(), 0) ==
        0) {
      throw const AppFailure(FailureCode.pdfRender, 'PDFium 保存导出文件失败');
    }
    File(outputPath).writeAsBytesSync(bytes.takeBytes(), flush: true);
    return true;
  } finally {
    fileWrite?.let(calloc.free);
    writeCallable?.close();
    final loadedDocument = document;
    if (loadedDocument != null && loadedDocument.address != 0) {
      pdfium.FPDF_CloseDocument(loadedDocument);
    }
    calloc.free(path);
  }
}

void _appendStroke(PDFium pdfium, FPDF_PAGE page, Stroke stroke) {
  final samples = stroke.samples;
  if (samples.isEmpty) return;
  final argb = stroke.brush.argbColor;
  final alpha = ((argb >> 24) & 0xFF) * stroke.brush.opacity;
  final red = (argb >> 16) & 0xFF;
  final green = (argb >> 8) & 0xFF;
  final blue = argb & 0xFF;
  final isHighlighter = stroke.brush.kind == BrushKind.highlighter;

  if (samples.length == 1 || isHighlighter) {
    final path = pdfium.FPDFPageObj_CreateNewPath(
      samples.first.x,
      samples.first.y,
    );
    if (path.address == 0) return;
    var inserted = false;
    try {
      for (var index = 1; index < samples.length; index++) {
        pdfium.FPDFPath_LineTo(path, samples[index].x, samples[index].y);
      }
      if (samples.length == 1) {
        pdfium.FPDFPath_LineTo(path, samples.first.x + 0.01, samples.first.y);
      }
      pdfium.FPDFPath_SetDrawMode(path, 0, 1);
      pdfium.FPDFPageObj_SetStrokeColor(
        path,
        red,
        green,
        blue,
        alpha.round().clamp(0, 255),
      );
      pdfium.FPDFPageObj_SetStrokeWidth(path, stroke.brush.widthPt);
      if (pdfium.FPDFPage_InsertObject(page, path) != 0) {
        inserted = true;
      }
    } finally {
      if (!inserted) pdfium.FPDFPageObj_Destroy(path);
    }
    return;
  }

  for (var index = 1; index < samples.length; index++) {
    final a = samples[index - 1];
    final b = samples[index];
    final pressure = (a.pressure + b.pressure) / 2;
    final path = pdfium.FPDFPageObj_CreateNewPath(a.x, a.y);
    if (path.address == 0) return;
    var inserted = false;
    try {
      pdfium.FPDFPath_LineTo(path, b.x, b.y);
      pdfium.FPDFPath_SetDrawMode(path, 0, 1);
      pdfium.FPDFPageObj_SetStrokeColor(path, red, green, blue, 255);
      pdfium.FPDFPageObj_SetStrokeWidth(
        path,
        stroke.brush.widthPt * pressureWidthFactor(pressure),
      );
      if (pdfium.FPDFPage_InsertObject(page, path) != 0) {
        inserted = true;
      }
    } finally {
      if (!inserted) pdfium.FPDFPageObj_Destroy(path);
    }
  }
}

extension _PointerFree on ffi.Pointer<FPDF_FILEWRITE_> {
  void let(void Function(ffi.Pointer<FPDF_FILEWRITE_>) action) => action(this);
}
