import 'dart:async';
import 'dart:ui' as ui;

import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'brush_settings_sheet.dart';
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
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final editingHighlighter = controller.tool == InkTool.highlighter;
        final activeColor = Color(
          (editingHighlighter
                  ? controller.highlighterColor
                  : controller.penColor) |
              0xFF000000,
        );
        final activeWidth = editingHighlighter
            ? controller.highlighterWidthPt
            : controller.penWidthPt;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(
              bottom: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.65),
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 9),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                _InkToolGroup(controller: controller),
                _BrushButton(
                  color: activeColor,
                  widthLabel: '${activeWidth.toStringAsFixed(1)} pt',
                  onPressed: () => showInkBrushSettings(context, controller),
                ),
                IconButton(
                  tooltip: '撤销',
                  onPressed: controller.canUndo ? controller.undo : null,
                  icon: const Icon(Icons.undo_rounded),
                ),
                IconButton(
                  tooltip: '重做',
                  onPressed: controller.canRedo ? controller.redo : null,
                  icon: const Icon(Icons.redo_rounded),
                ),
                IconButton(
                  tooltip: '清空本页',
                  onPressed: controller.totalStrokes == 0
                      ? null
                      : () => controller.clearPage(controller.currentPage),
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      '仅手写笔',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Switch(
                      value: controller.penOnly,
                      onChanged: controller.setPenOnly,
                    ),
                  ],
                ),
                Text(
                  '笔迹 ${controller.totalStrokes}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InkToolGroup extends StatelessWidget {
  const _InkToolGroup({required this.controller});

  final InkController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _InkToolButton(
            icon: Icons.edit_rounded,
            label: '手写笔',
            selected: controller.tool == InkTool.pen,
            onPressed: () => controller.setTool(InkTool.pen),
          ),
          _InkToolButton(
            icon: Icons.border_color_rounded,
            label: '荧光笔',
            selected: controller.tool == InkTool.highlighter,
            onPressed: () => controller.setTool(InkTool.highlighter),
          ),
          _InkToolButton(
            icon: Icons.auto_fix_normal_rounded,
            label: '橡皮擦',
            selected: controller.tool == InkTool.eraser,
            onPressed: () => controller.setTool(InkTool.eraser),
          ),
        ],
      ),
    );
  }
}

class _InkToolButton extends StatelessWidget {
  const _InkToolButton({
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final foreground = selected ? scheme.primary : scheme.onSurfaceVariant;
    final duration = AppMotion.scaled(context, AppMotion.fast);
    return Tooltip(
      message: label,
      child: AnimatedContainer(
        duration: duration,
        curve: AppMotion.easeOut,
        decoration: BoxDecoration(
          color: selected ? scheme.surfaceContainerLowest : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: scheme.shadow.withValues(alpha: 0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: 5),
                  AnimatedDefaultTextStyle(
                    duration: duration,
                    curve: AppMotion.easeOut,
                    style:
                        theme.textTheme.labelLarge?.copyWith(
                          fontSize: 13.5,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: foreground,
                        ) ??
                        TextStyle(color: foreground),
                    child: Text(label),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrushButton extends StatelessWidget {
  const _BrushButton({
    required this.color,
    required this.widthLabel,
    required this.onPressed,
  });

  final Color color;
  final String widthLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(12);
    return Tooltip(
      message: '画笔设置',
      child: Material(
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.8)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: scheme.outlineVariant.withValues(alpha: 0.9),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '画笔',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  widthLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final pageIndex = controller.currentPage;
    final progress = pageCount <= 0
        ? 0.0
        : ((pageIndex + 1) / pageCount).clamp(0.0, 1.0).toDouble();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.65)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 3,
                    backgroundColor: scheme.surfaceContainerHigh,
                    color: scheme.secondary,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 3, 12, 5),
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
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${pageIndex + 1} / $pageCount',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '下一页',
                    onPressed: pageIndex == pageCount - 1
                        ? null
                        : () {
                            controller.setCurrentPage(pageIndex + 1);
                            onPageChanged();
                          },
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${pageSize.width.toStringAsFixed(1)} × '
                    '${pageSize.height.toStringAsFixed(1)} pt',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.warning_amber_rounded,
              size: 18,
              color: scheme.onErrorContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'E_GEOMETRY_MISMATCH: ${mismatches.length} 页的引擎尺寸/旋转与清单不一致，'
                '手写坐标可能错位。请导出诊断报告。',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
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
