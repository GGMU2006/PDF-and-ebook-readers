import 'package:material_ui/material_ui.dart';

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

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      editingHighlighter ? '荧光笔设置' : '画笔设置',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: '关闭',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (!editingHighlighter) ...<Widget>[
                const SizedBox(height: 8),
                Text('画笔种类', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final type in InkPenType.values)
                      ChoiceChip(
                        label: Text(type.label),
                        selected: controller.penType == type,
                        onSelected: (_) => controller.setPenType(type),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 22),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text('粗细', style: theme.textTheme.titleMedium),
                  ),
                  Text(widthLabel, style: theme.textTheme.bodyMedium),
                ],
              ),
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
              const SizedBox(height: 14),
              Text('颜色', style: theme.textTheme.titleMedium),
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
              const SizedBox(height: 25),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text('完成'),
              ),
            ],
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
    final foreground =
        ThemeData.estimateBrightnessForColor(Color(entry.argb)) ==
            Brightness.dark
        ? Colors.white
        : Colors.black;
    return Tooltip(
      message: entry.name,
      child: Semantics(
        button: true,
        selected: selected,
        label: entry.name,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Color(entry.argb),
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.primary : scheme.outlineVariant,
                width: selected ? 3 : 1,
              ),
            ),
            child: selected
                ? Icon(Icons.check, color: foreground, size: 22)
                : null,
          ),
        ),
      ),
    );
  }
}
