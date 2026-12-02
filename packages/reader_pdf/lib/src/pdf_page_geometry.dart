import 'dart:ffi' as ffi;

import 'package:domain/domain.dart';
import 'package:ffi/ffi.dart';
import 'package:pdfium_dart/pdfium_dart.dart';

/// Extracts page geometry from the original PDF user space.
///
/// Call after [initializePdfEngine] (pdfrx initializes PDFium once for the
/// process). UserUnit is inferred from the engine page size versus the raw
/// CropBox because PDFium exposes no public UserUnit getter.
Future<List<PageGeometry>> readPdfPageGeometries(String filePath) async {
  final pdfium = getPdfium();
  final path = filePath.toNativeUtf8();
  FPDF_DOCUMENT? document;
  try {
    document = pdfium.FPDF_LoadDocument(path.cast<ffi.Char>(), ffi.nullptr);
    if (document.address == 0) {
      throw const AppFailure(FailureCode.pdfOpen, 'PDFium 无法打开 PDF，无法读取页面几何');
    }
    final pageCount = pdfium.FPDF_GetPageCount(document);
    if (pageCount <= 0) {
      throw const AppFailure(FailureCode.pdfOpen, 'PDF 没有页面');
    }
    final result = <PageGeometry>[];
    for (var index = 0; index < pageCount; index++) {
      final page = pdfium.FPDF_LoadPage(document, index);
      if (page.address == 0) {
        throw AppFailure(FailureCode.pdfRender, 'PDFium 无法加载第 ${index + 1} 页');
      }
      try {
        result.add(_readPageGeometry(pdfium, page));
      } finally {
        pdfium.FPDF_ClosePage(page);
      }
    }
    return result;
  } finally {
    final loadedDocument = document;
    if (loadedDocument != null && loadedDocument.address != 0) {
      pdfium.FPDF_CloseDocument(loadedDocument);
    }
    calloc.free(path);
  }
}

PageGeometry _readPageGeometry(PDFium pdfium, FPDF_PAGE page) {
  final media = _readBox(pdfium: pdfium, page: page, crop: false);
  final crop = _readBox(pdfium: pdfium, page: page, crop: true);
  final rawRotation = pdfium.FPDFPage_GetRotation(page);
  final rotation = PageRotation.fromDegrees((rawRotation % 4) * 90);
  final (mediaBox, cropBox) = _chooseBoxes(pdfium, page, media, crop);
  final userUnit = _inferUserUnit(pdfium, page, cropBox, rotation);
  return PageGeometry(
    mediaBox: mediaBox,
    cropBox: cropBox,
    rotation: rotation,
    userUnit: userUnit,
  );
}

/// PDFium has no public UserUnit getter. Infer it by comparing the engine's
/// reported page size with the raw CropBox, trying both unrotated and rotated
/// interpretations (PDFium versions differ on whether width/height include
/// rotation). A ratio of 1 is the default.
double _inferUserUnit(
  PDFium pdfium,
  FPDF_PAGE page,
  PdfRect cropBox,
  PageRotation rotation,
) {
  final engineWidth = pdfium.FPDF_GetPageWidthF(page);
  final engineHeight = pdfium.FPDF_GetPageHeightF(page);
  if (!engineWidth.isFinite ||
      !engineHeight.isFinite ||
      engineWidth <= 0 ||
      engineHeight <= 0) {
    return 1;
  }
  final rotated =
      rotation == PageRotation.clockwise90 ||
      rotation == PageRotation.clockwise270;
  final displayWidth = rotated ? cropBox.height : cropBox.width;
  final displayHeight = rotated ? cropBox.width : cropBox.height;
  final candidates = <(double, double)>[
    (engineWidth / cropBox.width, engineHeight / cropBox.height),
    (engineWidth / displayWidth, engineHeight / displayHeight),
  ];
  for (final candidate in candidates) {
    final x = candidate.$1;
    final y = candidate.$2;
    if (!x.isFinite || !y.isFinite || x <= 0 || y <= 0) continue;
    final average = (x + y) / 2;
    if (average < 0.01 || average > 100) continue;
    final tolerance = average * 0.01;
    if ((x - y).abs() <= tolerance) {
      return (average - 1).abs() < 0.0001 ? 1 : average;
    }
  }
  return 1;
}

(PdfRect, PdfRect) _chooseBoxes(
  PDFium pdfium,
  FPDF_PAGE page,
  PdfRect? media,
  PdfRect? crop,
) {
  var mediaBox = media;
  if (mediaBox == null) {
    // Last-resort fallback for malformed pages: use the engine's reported size.
    final width = pdfium.FPDF_GetPageWidthF(page);
    final height = pdfium.FPDF_GetPageHeightF(page);
    if (!width.isFinite || !height.isFinite || width <= 0 || height <= 0) {
      throw const AppFailure(FailureCode.pdfRender, 'PDF 页面几何无效');
    }
    mediaBox = PdfRect.fromLTRB(left: 0, bottom: 0, right: width, top: height);
  }
  final cropBox = (crop != null && crop.width > 0 && crop.height > 0)
      ? crop
      : mediaBox;
  return (mediaBox, cropBox);
}

PdfRect? _readBox({
  required PDFium pdfium,
  required FPDF_PAGE page,
  required bool crop,
}) {
  final left = calloc<ffi.Float>();
  final bottom = calloc<ffi.Float>();
  final right = calloc<ffi.Float>();
  final top = calloc<ffi.Float>();
  try {
    final ok = crop
        ? pdfium.FPDFPage_GetCropBox(page, left, bottom, right, top)
        : pdfium.FPDFPage_GetMediaBox(page, left, bottom, right, top);
    if (ok == 0) return null;
    final l = left.value;
    final b = bottom.value;
    final r = right.value;
    final t = top.value;
    if (!l.isFinite || !b.isFinite || !r.isFinite || !t.isFinite) return null;
    if (r <= l || t <= b) return null;
    return PdfRect.fromLTRB(left: l, bottom: b, right: r, top: t);
  } catch (_) {
    return null;
  } finally {
    calloc.free(left);
    calloc.free(bottom);
    calloc.free(right);
    calloc.free(top);
  }
}
