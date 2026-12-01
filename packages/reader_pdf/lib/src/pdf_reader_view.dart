import 'package:flutter/widgets.dart';
import 'package:pdfrx/pdfrx.dart';

import 'pdf_document_handle.dart';

/// Metadata read from a PDF before importing it into the library.
final class PdfInspection {
  const PdfInspection({required this.pageCount, required this.pages});

  final int pageCount;
  final List<PdfPageSize> pages;
}

/// Opens a PDF file, reads page count/sizes and disposes the engine handle.
Future<PdfInspection> inspectPdfFile(String filePath) async {
  final handle = await PdfrxDocumentHandle.openFile(filePath);
  try {
    final pages = <PdfPageSize>[
      for (var index = 0; index < handle.pageCount; index++)
        handle.pageSize(index),
    ];
    return PdfInspection(pageCount: pages.length, pages: pages);
  } finally {
    await handle.dispose();
  }
}

/// M1 read-only viewer for imported PDFs. The built-in G0 sample keeps using
/// [PageCanvas] plus the ink layer; arbitrary PDFs get native geometry support
/// in a later milestone before inking is enabled.
class PdfReaderView extends StatelessWidget {
  const PdfReaderView({
    super.key,
    required this.filePath,
    this.initialPage = 1,
    this.onPageChanged,
  });

  final String filePath;

  /// One-based page number, matching pdfrx.
  final int initialPage;
  final ValueChanged<int>? onPageChanged;

  @override
  Widget build(BuildContext context) {
    return PdfViewer.file(
      filePath,
      initialPageNumber: initialPage,
      params: PdfViewerParams(
        onPageChanged: (pageNumber) {
          if (pageNumber != null) onPageChanged?.call(pageNumber);
        },
      ),
    );
  }
}
