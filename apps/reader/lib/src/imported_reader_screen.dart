import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:domain/domain.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ink/ink.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:reader_pdf/reader_pdf.dart';
import 'package:share_plus/share_plus.dart';
import 'package:storage/storage.dart';

import 'ink_controller.dart';
import 'page_canvas.dart';
import 'reader_screen.dart' show ReaderInkToolbar, ReaderPageBar;
import 'telemetry.dart';

/// Ink-enabled reader for imported PDFs using native PDF page geometry.
///
/// Strokes are in-memory for this milestone; reading position is persisted.
class ImportedReaderScreen extends StatefulWidget {
  const ImportedReaderScreen({
    super.key,
    required this.entry,
    required this.initialPage,
    required this.repository,
    required this.telemetry,
  });

  final LibraryEntry entry;

  /// Zero-based page index.
  final int initialPage;
  final LibraryRepository repository;
  final TelemetryRecorder telemetry;

  @override
  State<ImportedReaderScreen> createState() => _ImportedReaderScreenState();
}

class _ImportedReaderScreenState extends State<ImportedReaderScreen> {
  PdfDocumentHandle? _handle;
  List<PageGeometry> _geometries = const <PageGeometry>[];
  InkController? _controller;
  AppFailure? _error;
  bool _loading = true;
  bool _exporting = false;
  Future<void> _persistQueue = Future<void>.value();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _controller?.dispose();
    final handle = _handle;
    if (handle != null) {
      unawaited(handle.dispose());
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    PdfDocumentHandle? handle;
    try {
      var geometries = await widget.repository.pageGeometriesFor(
        widget.entry.versionId,
      );
      if (geometries.length != widget.entry.pageCount) {
        geometries = await readPdfPageGeometries(widget.entry.filePath);
        if (geometries.length != widget.entry.pageCount) {
          throw const AppFailure(FailureCode.pdfOpen, 'PDF 页数与书库记录不一致');
        }
        await widget.repository.savePageGeometries(
          widget.entry.versionId,
          geometries,
        );
      }
      handle = await PdfrxDocumentHandle.openFile(widget.entry.filePath);
      for (var index = 0; index < geometries.length; index++) {
        final geometry = geometries[index];
        if ((geometry.userUnit - 1).abs() > 0.001) {
          throw AppFailure(
            FailureCode.pdfRender,
            '第 ${index + 1} 页 UserUnit=${geometry.userUnit.toStringAsFixed(3)}，'
            '当前渲染链路暂不支持非 1 的 UserUnit',
          );
        }
        final engine = handle.pageSize(index);
        final display = geometry.displaySize;
        if ((engine.widthPt - display.width).abs() > 0.5 ||
            (engine.heightPt - display.height).abs() > 0.5) {
          throw AppFailure(
            FailureCode.pdfRender,
            '第 ${index + 1} 页原生几何与渲染尺寸不一致，'
            '为避免错位暂不开放手写',
          );
        }
      }
      if (!mounted) {
        await handle.dispose();
        return;
      }
      final savedStrokes = await widget.repository.strokesForVersion(
        widget.entry.versionId,
      );
      final controller =
          InkController(
              documentVersionId: widget.entry.versionId,
              pageCount: geometries.length,
              onStrokeCommitted: widget.telemetry.recordStroke,
              onStrokesChanged: _onStrokesChanged,
            )
            ..restore(savedStrokes)
            ..setCurrentPage(
              widget.initialPage.clamp(0, geometries.length - 1).toInt(),
            );
      setState(() {
        _handle = handle;
        _geometries = geometries;
        _controller = controller;
        _loading = false;
      });
    } catch (error) {
      await handle?.dispose();
      if (!mounted) return;
      setState(() {
        _error = error is AppFailure
            ? error
            : AppFailure(FailureCode.pdfOpen, '$error', cause: error);
        _loading = false;
      });
    }
  }

  void _onPageChanged() {
    final controller = _controller;
    if (controller == null) return;
    setState(() {});
    unawaited(_saveReadingState(controller.currentPage));
  }

  void _onStrokesChanged(int pageIndex, List<Stroke> strokes) {
    final snapshot = List<Stroke>.of(strokes);
    _persistQueue = _persistQueue
        .then(
          (_) => widget.repository.replacePageStrokes(
            widget.entry.versionId,
            pageIndex,
            snapshot,
          ),
        )
        .catchError((Object error) {
          if (!mounted) return;
          final message = error is AppFailure
              ? '${error.code.code}: ${error.message}'
              : '$error';
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('E_STROKE_SAVE: $message')));
        });
  }

  Future<void> _saveReadingState(int pageIndex) async {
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

  Future<void> _exportPdf() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      await _persistQueue;
      final strokes = await widget.repository.strokesForVersion(
        widget.entry.versionId,
      );
      final temp = await getTemporaryDirectory();
      final stamp = DateTime.now().toIso8601String().replaceAll(
        RegExp(r'[:.]'),
        '-',
      );
      final output = File(p.join(temp.path, 'pdfreader-notes-$stamp.pdf'));
      await const PdfExportService().export(
        sourcePdfPath: widget.entry.filePath,
        outputPdfPath: output.path,
        strokesByPage: strokes,
      );
      final saved = await FilePicker.saveFile(
        dialogTitle: '导出带笔记 PDF',
        fileName: p.basename(output.path),
        bytes: await output.readAsBytes(),
        mimeType: 'application/pdf',
      );
      if (!mounted) return;
      if (saved != null) {
        _showSnack('带笔记 PDF 已导出');
      } else {
        await SharePlus.instance.share(
          ShareParams(
            files: <XFile>[XFile(output.path)],
            subject: 'PDF Reader 带笔记导出',
            text: 'PDF Reader 带笔记 PDF',
          ),
        );
      }
    } on AppFailure catch (error) {
      if (mounted) _showSnack('${error.code.code}: ${error.message}');
    } catch (error) {
      if (mounted) _showSnack('E_EXPORT: $error');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<ui.Image> _renderPageImage(int pageIndex, int pixelWidth) async {
    final handle = _handle;
    if (handle == null) throw StateError('document not loaded');
    final rendered = await handle.renderPage(pageIndex, pixelWidth: pixelWidth);
    return rendered.image;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              widget.entry.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'PDF · ${widget.entry.pageCount} 页',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: _exporting
                ? const SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                : Tooltip(
                    message: '导出带笔记 PDF',
                    child: TextButton.icon(
                      onPressed: _exportPdf,
                      icon: const Icon(Icons.ios_share_rounded, size: 18),
                      label: const Text('导出'),
                    ),
                  ),
          ),
        ],
      ),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('${error.code.code}: ${error.message}'),
              const SizedBox(height: 12),
              FilledButton(onPressed: _load, child: const Text('重试')),
            ],
          ),
        ),
      );
    }
    final controller = _controller;
    final handle = _handle;
    if (controller == null || handle == null || _geometries.isEmpty) {
      return const Center(child: Text('文档未就绪'));
    }
    final pageIndex = controller.currentPage;
    final geometry = _geometries[pageIndex];
    final pageSize = geometry.displaySize;
    return Column(
      children: <Widget>[
        ReaderInkToolbar(controller: controller),
        Expanded(
          child: PageCanvas(
            key: ValueKey<int>(pageIndex),
            pageIndex: pageIndex,
            pageSize: ui.Size(pageSize.width, pageSize.height),
            geometry: geometry,
            loadPageImage: (pixelWidth) =>
                _renderPageImage(pageIndex, pixelWidth),
            controller: controller,
            telemetry: widget.telemetry,
          ),
        ),
        ReaderPageBar(
          controller: controller,
          pageCount: _geometries.length,
          pageSize: ui.Size(pageSize.width, pageSize.height),
          onPageChanged: _onPageChanged,
        ),
      ],
    );
  }
}
