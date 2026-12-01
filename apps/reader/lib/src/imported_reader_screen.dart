import 'dart:async';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reader_pdf/reader_pdf.dart';
import 'package:storage/storage.dart';

/// Read-only M1 viewer for imported PDFs with persisted reading position.
///
/// The pdfrx viewer is built once; page updates only touch a [ValueNotifier]
/// so a page change cannot recreate the document and reload the PDF.
class ImportedReaderScreen extends StatefulWidget {
  const ImportedReaderScreen({
    super.key,
    required this.entry,
    required this.initialPage,
    required this.repository,
  });

  final LibraryEntry entry;

  /// Zero-based page index.
  final int initialPage;
  final LibraryRepository repository;

  @override
  State<ImportedReaderScreen> createState() => _ImportedReaderScreenState();
}

class _ImportedReaderScreenState extends State<ImportedReaderScreen> {
  late final int _initialPage;
  late final ValueNotifier<int> _pageIndexNotifier;
  Timer? _saveTimer;

  @override
  void initState() {
    super.initState();
    _initialPage = widget.initialPage
        .clamp(0, widget.entry.pageCount - 1)
        .toInt();
    _pageIndexNotifier = ValueNotifier<int>(_initialPage);
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    if (_pageIndexNotifier.value != _initialPage) {
      unawaited(
        widget.repository.saveReadingState(
          widget.entry.versionId,
          _pageIndexNotifier.value,
        ),
      );
    }
    _pageIndexNotifier.dispose();
    super.dispose();
  }

  void _onPageChanged(int oneBasedPage) {
    if (!mounted) return;
    final pageIndex = (oneBasedPage - 1)
        .clamp(0, widget.entry.pageCount - 1)
        .toInt();
    if (pageIndex == _pageIndexNotifier.value) return;
    _pageIndexNotifier.value = pageIndex;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), () {
      unawaited(_save(pageIndex));
    });
  }

  Future<void> _save(int pageIndex) async {
    try {
      await widget.repository.saveReadingState(
        widget.entry.versionId,
        pageIndex,
      );
    } catch (error) {
      if (!mounted) return;
      final message = error is AppFailure
          ? '${error.code.code}: ${error.message}'
          : '$error';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('E_READING_STATE: $message')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final file = File(widget.entry.filePath);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entry.title),
        actions: <Widget>[
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: ValueListenableBuilder<int>(
                valueListenable: _pageIndexNotifier,
                builder: (context, pageIndex, child) =>
                    Text('${pageIndex + 1} / ${widget.entry.pageCount}'),
              ),
            ),
          ),
        ],
      ),
      body: !file.existsSync()
          ? _MissingFile(path: widget.entry.filePath)
          : PdfReaderView(
              filePath: widget.entry.filePath,
              initialPage: _initialPage + 1,
              onPageChanged: _onPageChanged,
            ),
    );
  }
}

class _MissingFile extends StatelessWidget {
  const _MissingFile({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.error_outline,
              size: 40,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            const Text('E_FILE_MISSING: 文档文件不存在'),
            const SizedBox(height: 8),
            SelectableText(path),
          ],
        ),
      ),
    );
  }
}
