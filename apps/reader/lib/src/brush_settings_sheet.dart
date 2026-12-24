import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'ink_controller.dart';

/// Opens the brush settings sheet for the active pen family. Only brush type
/// (for pens), thickness and color are exposed; no pressure/stabilizer knobs.
Future<void> showInkBrushSettings(
  BuildContext context,
  InkController controller,
) {
  final editingHighlighter = controller.tool == InkTool.highlighter;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    sheetAnimationStyle: AppMotion.sheet(context),
    builder: (context) {
      return AnimatedBuilder(
        animation: controller,
        builder: (context, child) => _BrushSettingsBody(
          controller: controller,
          editingHighlighter: editingHighlighter,
        ),
      );
    },
  );
}

class _PaletteColor {
  const _PaletteColor(this.name, this.argb);

  final String name;
  final int argb;
}

const List<_PaletteColor> _brushColors = <_PaletteColor>[
  _PaletteColor('黑色', 0xFF1E1E1E),
  _PaletteColor('灰色', 0xFF6B6B6B),
  _PaletteColor('红色', 0xFFC62828),
  _PaletteColor('橙色', 0xFFE67E22),
  _PaletteColor('金色', 0xFFFFEB3B),
  _PaletteColor('绿色', 0xFF2E7D32),
  _PaletteColor('蓝色', 0xFF1E5AA8),
  _PaletteColor('紫色', 0xFF6A1B9A),
];

class _BrushSettingsBody extends StatelessWidget {
  const _BrushSettingsBody({
    required this.controller,
    required this.editingHighlighter,
  });

  final InkController controller;
  final bool editingHighlighter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = editingHighlighter
        ? controller.highlighterColor & 0xFFFFFF
        : controller.penColor & 0xFFFFFF;
    final width = editingHighlighter
        ? controller.highlighterWidthPt
        : controller.penWidthPt;
    final minWidth = editingHighlighter
        ? InkController.minHighlighterWidthPt
        : InkController.minPenWidthPt;
    final maxWidth = editingHighlighter
        ? InkController.maxHighlighterWidthPt
        : InkController.maxPenWidthPt;
    final divisions = editingHighlighter ? 20 : 23;
    final widthLabel =
        '${width.toStringAsFixed(1)} pt · '
        '${(width * 25.4 / 72).toStringAsFixed(2)} mm';
    final previewOpacity = editingHighlighter
        ? 0.42
        : controller.penType.opacity;

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            editingHighlighter ? '荧光笔设置' : '画笔设置',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            editingHighlighter
                                ? '调整荧光笔的粗细与颜色'
                                : '调整笔触的粗细、颜色与笔型',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: '关闭',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _BrushPreview(
                  color: Color(color | 0xFF000000),
                  widthPt: width,
                  opacity: previewOpacity,
                ),
                if (!editingHighlighter) ...<Widget>[
                  const SizedBox(height: 22),
                  const _SettingsLabel('画笔种类'),
                  const SizedBox(height: 10),
                  _PenTypePicker(controller: controller),
                ],
                const SizedBox(height: 22),
                Row(
                  children: <Widget>[
                    const _SettingsLabel('粗细'),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        widthLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Slider(
                  value: width.clamp(minWidth, maxWidth).toDouble(),
                  min: minWidth,
                  max: maxWidth,
                  divisions: divisions,
                  label: widthLabel,
                  onChanged: editingHighlighter
                      ? controller.setHighlighterWidth
                      : controller.setPenWidth,
                ),
                const SizedBox(height: 12),
                const _SettingsLabel('颜色'),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 14,
                  runSpacing: 12,
                  children: <Widget>[
                    for (final entry in _brushColors)
                      _ColorSwatch(
                        entry: entry,
                        selected: color == (entry.argb & 0xFFFFFF),
                        onTap: () {
                          if (editingHighlighter) {
                            controller.setHighlighterColor(entry.argb);
                          } else {
                            controller.setPenColor(entry.argb);
                          }
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('完成'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsLabel extends StatelessWidget {
  const _SettingsLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: theme.textTheme.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: theme.colorScheme.onSurfaceVariant,
        letterSpacing: 0.2,
      ),
    );
  }
}

class _BrushPreview extends StatelessWidget {
  const _BrushPreview({
    required this.color,
    required this.widthPt,
    required this.opacity,
  });

  final Color color;
  final double widthPt;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: 58,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.72),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: CustomPaint(
        painter: _BrushPreviewPainter(
          color: color.withValues(alpha: opacity),
          strokeWidth: widthPt.clamp(0.8, 24.0).toDouble(),
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _BrushPreviewPainter extends CustomPainter {
  const _BrushPreviewPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * 0.62)
      ..cubicTo(w * 0.22, h * 0.05, w * 0.42, h * 0.95, w * 0.68, h * 0.5)
      ..cubicTo(w * 0.8, h * 0.27, w * 0.9, h * 0.33, w, h * 0.4);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = strokeWidth
      ..color = color
      ..isAntiAlias = true;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BrushPreviewPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}

class _PenTypePicker extends StatelessWidget {
  const _PenTypePicker({required this.controller});

  final InkController controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 520 ? 4 : 2;
        const gap = 10.0;
        final tileWidth =
            ((constraints.maxWidth - gap * (columns - 1)) / columns)
                .floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            for (final type in InkPenType.values)
              SizedBox(
                width: tileWidth,
                child: _PenTypeTile(
                  type: type,
                  selected: controller.penType == type,
                  onTap: () => controller.setPenType(type),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PenTypeTile extends StatelessWidget {
  const _PenTypeTile({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  final InkPenType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final duration = AppMotion.scaled(context, AppMotion.fast);
    final foreground = selected ? scheme.onPrimaryContainer : scheme.onSurface;
    return AnimatedContainer(
      duration: duration,
      curve: AppMotion.easeOut,
      decoration: BoxDecoration(
        color: selected ? scheme.primaryContainer : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected
              ? scheme.primary.withValues(alpha: 0.55)
              : scheme.outlineVariant.withValues(alpha: 0.78),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 18,
                  height: 2,
                  decoration: BoxDecoration(
                    color: foreground.withValues(alpha: type.opacity),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  type.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: foreground,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
                if (selected) ...<Widget>[
                  const SizedBox(width: 4),
                  Icon(Icons.check_rounded, size: 16, color: foreground),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.entry,
    required this.selected,
    required this.onTap,
  });

  final _PaletteColor entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = Color(entry.argb);
    final duration = AppMotion.scaled(context, AppMotion.fast);
    final foreground =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Tooltip(
      message: entry.name,
      child: Semantics(
        button: true,
        selected: selected,
        label: entry.name,
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.easeOut,
          width: 48,
          height: 48,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          child: Material(
            color: color,
            shape: CircleBorder(
              side: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.65),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: selected
                  ? Icon(Icons.check_rounded, color: foreground, size: 20)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
