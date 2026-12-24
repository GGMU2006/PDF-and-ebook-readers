import 'dart:async';
import 'dart:ui' as ui;

import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

import 'ink_controller.dart';
import 'page_canvas.dart';
import 'sample_loader.dart';
import 'telemetry.dart';

/// Reader screen for the bundled G0 fixture.
class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.loadDocument,
    required this.telemetry,
  });

  final Future<SampleDocument> Function() loadDocument;
  final TelemetryRecorder telemetry;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  SampleDocument? _document;
  InkController? _controller;
  AppFailure? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final document = await widget.loadDocument();
      if (!mounted) {
        await document.handle.dispose();
        return;
      }
      setState(() {
        _document = document;
        _controller = InkController(
          documentVersionId: document.manifest.documentVersionId,
          pageCount: document.manifest.pages.length,
          onStrokeCommitted: widget.telemetry.recordStroke,
        );
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is AppFailure
            ? error
            : AppFailure(FailureCode.pdfOpen, '$error', cause: error);
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    final document = _document;
    if (document != null) {
      unawaited(document.handle.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('G0 样本'), centerTitle: false),
      body: _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null) {
      return _LoadError(error: error, onRetry: _load);
    }
    final document = _document;
    final controller = _controller;
    if (document == null || controller == null) {
      return const Center(child: Text('没有可用的样本'));
    }
    final pageIndex = controller.currentPage;
    final page = document.manifest.page(pageIndex);
    return Column(
      children: <Widget>[
        ReaderInkToolbar(controller: controller),
        if (!document.geometryMatches)
          _GeometryWarning(checks: document.pageChecks),
        Expanded(
          child: PageCanvas(
            key: ValueKey<int>(pageIndex),
            pageIndex: pageIndex,
            pageSize: ui.Size(page.widthPt, page.heightPt),
            geometry: page.geometry,
            loadPageImage: (pixelWidth) =>
                _renderPageImage(document, pageIndex, pixelWidth),
            controller: controller,
            telemetry: widget.telemetry,
          ),
        ),
        ReaderPageBar(
          controller: controller,
          pageCount: document.manifest.pages.length,
          pageSize: ui.Size(page.widthPt, page.heightPt),
          onPageChanged: () => setState(() {}),
        ),
      ],
    );
  }

  Future<ui.Image> _renderPageImage(
    SampleDocument document,
    int pageIndex,
    int pixelWidth,
  ) async {
    final rendered = await document.handle.renderPage(
      pageIndex,
      pixelWidth: pixelWidth,
    );
    return rendered.image;
  }
}

class ReaderInkToolbar extends StatelessWidget {
  const ReaderInkToolbar({super.key, required this.controller});

  final InkController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Material(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                _ToolButton(
                  icon: Icons.edit,
                  label: '手写笔',
                  selected: controller.tool == InkTool.pen,
                  onPressed: () => controller.setTool(InkTool.pen),
                ),
                _ToolButton(
                  icon: Icons.border_color,
                  label: '荧光笔',
                  selected: controller.tool == InkTool.highlighter,
                  onPressed: () => controller.setTool(InkTool.highlighter),
                ),
                _ToolButton(
                  icon: Icons.auto_fix_normal,
                  label: '橡皮擦',
                  selected: controller.tool == InkTool.eraser,
                  onPressed: () => controller.setTool(InkTool.eraser),
                ),
                PopupMenuButton<InkPenPreset>(
                  tooltip: '画笔样式（${controller.penPreset.label}）',
                  initialValue: controller.penPreset,
                  onSelected: controller.setPenPreset,
                  itemBuilder: (context) => <PopupMenuEntry<InkPenPreset>>[
                    for (final preset in InkPenPreset.values)
                      PopupMenuItem<InkPenPreset>(
                        value: preset,
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: Color(preset.brush.argbColor),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(preset.label),
                          ],
                        ),
                      ),
                  ],
                  icon: const Icon(Icons.brush_outlined),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: '撤销',
                  onPressed: controller.canUndo ? controller.undo : null,
                  icon: const Icon(Icons.undo),
                ),
                IconButton(
                  tooltip: '重做',
                  onPressed: controller.canRedo ? controller.redo : null,
                  icon: const Icon(Icons.redo),
                ),
                IconButton(
                  tooltip: '清空本页',
                  onPressed: controller.totalStrokes == 0
                      ? null
                      : () => controller.clearPage(controller.currentPage),
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
                const SizedBox(width: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Text('仅手写笔'),
                    Switch(
                      value: controller.penOnly,
                      onChanged: controller.setPenOnly,
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                Text('笔迹 ${controller.totalStrokes}'),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: selected ? scheme.primaryContainer : null,
        foregroundColor: selected ? scheme.onPrimaryContainer : null,
      ),
    );
  }
}

class ReaderPageBar extends StatelessWidget {
  const ReaderPageBar({
    super.key,
    required this.controller,
    required this.pageCount,
    required this.pageSize,
    required this.onPageChanged,
  });

  final InkController controller;
  final int pageCount;
  final ui.Size pageSize;
  final VoidCallback onPageChanged;

  @override
  Widget build(BuildContext context) {
    final pageIndex = controller.currentPage;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            IconButton(
              tooltip: '上一页',
              onPressed: pageIndex == 0
                  ? null
                  : () {
                      controller.setCurrentPage(pageIndex - 1);
                      onPageChanged();
                    },
              icon: const Icon(Icons.chevron_left),
            ),
            Text('${pageIndex + 1} / $pageCount'),
            IconButton(
              tooltip: '下一页',
              onPressed: pageIndex == pageCount - 1
                  ? null
                  : () {
                      controller.setCurrentPage(pageIndex + 1);
                      onPageChanged();
                    },
              icon: const Icon(Icons.chevron_right),
            ),
            const SizedBox(width: 12),
            Text(
              '${pageSize.width.toStringAsFixed(1)} × '
              '${pageSize.height.toStringAsFixed(1)} pt',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _GeometryWarning extends StatelessWidget {
  const _GeometryWarning({required this.checks});

  final List<PdfPageCheck> checks;

  @override
  Widget build(BuildContext context) {
    final mismatches = checks.where((check) => !check.ok).toList();
    return Container(
      width: double.infinity,
      color: Theme.of(context).colorScheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Text(
        'E_GEOMETRY_MISMATCH: ${mismatches.length} 页的引擎尺寸/旋转与清单不一致，'
        '手写坐标可能错位。请导出诊断报告。',
        style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final AppFailure error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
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
              Text('无法打开样本', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              SelectableText(
                '${error.code.code}: ${error.message}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('重试')),
            ],
          ),
        ),
      ),
    );
  }
}
