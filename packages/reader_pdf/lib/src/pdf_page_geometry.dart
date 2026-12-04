import 'package:dart_mupdf_donut/dart_mupdf.dart' as mupdf;
import 'package:domain/domain.dart';

/// Extracts page geometry from the original PDF user space.
///
/// Uses a pure-Dart PDF parser, not PDFium. This deliberately avoids invoking
/// PDFium from a different isolate than pdfrx's worker, which crashes the
/// process with "Cannot invoke native callback from a different isolate".
Future<List<PageGeometry>> readPdfPageGeometries(String filePath) async {
  mupdf.Document? document;
  try {
    document = mupdf.Document.openFile(filePath);
    final pages = <PageGeometry>[];
    for (final page in document.pages) {
      final media = page.mediaBox;
      final crop = (page.cropBox ?? media).intersect(media);
      final userUnit = page.pageDict.getDouble('UserUnit') ?? 1.0;
      pages.add(
        PageGeometry(
          mediaBox: PdfRect.fromLTRB(
            left: media.x0,
            bottom: media.y0,
            right: media.x1,
            top: media.y1,
          ),
          cropBox: PdfRect.fromLTRB(
            left: crop.x0,
            bottom: crop.y0,
            right: crop.x1,
            top: crop.y1,
          ),
          rotation: PageRotation.fromDegrees(_normalizeRotation(page.rotation)),
          userUnit: userUnit,
        ),
      );
    }
    return pages;
  } on AppFailure {
    rethrow;
  } catch (error) {
    throw AppFailure(FailureCode.pdfOpen, '无法读取 PDF 页面几何', cause: error);
  } finally {
    document?.close();
  }
}

int _normalizeRotation(int degrees) {
  final normalized = ((degrees % 360) + 360) % 360;
  if (normalized == 0 ||
      normalized == 90 ||
      normalized == 180 ||
      normalized == 270) {
    return normalized;
  }
  throw FormatException('PDF 页面旋转不是 90° 的整数倍: $degrees');
}
