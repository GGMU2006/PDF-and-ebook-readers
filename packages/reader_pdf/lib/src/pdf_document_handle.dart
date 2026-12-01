import 'dart:ui' as ui;

import 'package:domain/domain.dart';
import 'package:pdfrx/pdfrx.dart';

/// Initializes PDFium for the Flutter app. Call once before opening documents.
Future<void> initializePdfEngine() async {
  await pdfrxFlutterInitialize();
}

/// Size of a page as reported by the rendering engine.
///
/// [widthPt] and [heightPt] are already rotated (display size in points).
final class PdfPageSize {
  PdfPageSize({
    required this.widthPt,
    required this.heightPt,
    required this.rotation,
  }) {
    if (widthPt <= 0 || heightPt <= 0) {
      throw ArgumentError('page size must be positive');
    }
  }

  final double widthPt;
  final double heightPt;
  final PageRotation rotation;
}

/// A rendered page bitmap plus the pixel size actually produced.
final class PdfRenderedPage {
  const PdfRenderedPage({required this.image, required this.pixelSize});

  final ui.Image image;
  final ui.Size pixelSize;

  void dispose() => image.dispose();
}

/// Engine-neutral handle to one PDF document.
///
/// Implementations must wrap engine errors in [AppFailure] so the UI can show
/// stable error codes.
abstract interface class PdfDocumentHandle {
  int get pageCount;

  PdfPageSize pageSize(int index);

  Future<PdfRenderedPage> renderPage(int index, {required int pixelWidth});

  Future<void> dispose();
}

/// pdfrx/PDFium implementation. The only place in the app that talks to
/// pdfrx directly.
final class PdfrxDocumentHandle implements PdfDocumentHandle {
  PdfrxDocumentHandle._(this._document);

  factory PdfrxDocumentHandle(PdfDocument document) =>
      PdfrxDocumentHandle._(document);

  static Future<PdfrxDocumentHandle> openAsset(String assetName) async {
    try {
      final document = await PdfDocument.openAsset(assetName);
      return PdfrxDocumentHandle._(document);
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw AppFailure(FailureCode.pdfOpen, '无法打开 PDF：$error', cause: error);
    }
  }

  static Future<PdfrxDocumentHandle> openFile(String path) async {
    try {
      final document = await PdfDocument.openFile(path);
      return PdfrxDocumentHandle._(document);
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw AppFailure(FailureCode.pdfOpen, '无法打开 PDF：$error', cause: error);
    }
  }

  final PdfDocument _document;

  @override
  int get pageCount => _document.pages.length;

  @override
  PdfPageSize pageSize(int index) {
    final page = _pageAt(index);
    return PdfPageSize(
      widthPt: page.width,
      heightPt: page.height,
      rotation: _mapRotation(page.rotation),
    );
  }

  @override
  Future<PdfRenderedPage> renderPage(
    int index, {
    required int pixelWidth,
  }) async {
    if (pixelWidth <= 0) {
      throw ArgumentError.value(pixelWidth, 'pixelWidth', 'must be > 0');
    }
    final page = _pageAt(index);
    final size = pageSize(index);
    final pixelHeight = (pixelWidth * size.heightPt / size.widthPt)
        .round()
        .clamp(1, 8192);
    try {
      await page.ensureLoaded();
      final pdfImage = await page.render(
        fullWidth: pixelWidth.toDouble(),
        fullHeight: pixelHeight.toDouble(),
      );
      if (pdfImage == null) {
        throw const AppFailure(FailureCode.pdfRender, 'PDF 页面渲染返回空图像');
      }
      try {
        final image = await pdfImage.createImage();
        return PdfRenderedPage(
          image: image,
          pixelSize: ui.Size(
            pdfImage.width.toDouble(),
            pdfImage.height.toDouble(),
          ),
        );
      } finally {
        pdfImage.dispose();
      }
    } on AppFailure {
      rethrow;
    } catch (error) {
      throw AppFailure(
        FailureCode.pdfRender,
        'PDF 页面渲染失败：$error',
        cause: error,
      );
    }
  }

  PdfPage _pageAt(int index) {
    if (index < 0 || index >= _document.pages.length) {
      throw RangeError.range(index, 0, _document.pages.length - 1, 'index');
    }
    return _document.pages[index];
  }

  @override
  Future<void> dispose() async {
    await _document.dispose();
  }
}

PageRotation _mapRotation(PdfPageRotation rotation) {
  return switch (rotation) {
    PdfPageRotation.none => PageRotation.none,
    PdfPageRotation.clockwise90 => PageRotation.clockwise90,
    PdfPageRotation.clockwise180 => PageRotation.clockwise180,
    PdfPageRotation.clockwise270 => PageRotation.clockwise270,
  };
}
