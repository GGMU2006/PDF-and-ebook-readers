import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:reader_epub/reader_epub.dart';
import 'package:storage/storage.dart';

import 'app_theme.dart';

const List<_EpubHighlightChoice> _highlightColors = <_EpubHighlightChoice>[
  _EpubHighlightChoice(label: '金黄', argb: 0xFFF3D36B),
  _EpubHighlightChoice(label: '草绿', argb: 0xFF9BD39A),
  _EpubHighlightChoice(label: '天蓝', argb: 0xFF9BC4EF),
  _EpubHighlightChoice(label: '玫瑰', argb: 0xFFE6A1AA),
];

final class _EpubHighlightChoice {
  const _EpubHighlightChoice({required this.argb, required this.label});

  final int argb;
  final String label;
}

/// Reflowable EPUB reader backed by the bundled foliate-js runtime.
class EpubReaderScreen extends StatefulWidget {
  const EpubReaderScreen({
    super.key,
    required this.entry,
    required this.repository,
    this.initialState,
  });

  final LibraryEntry entry;
  final LibraryRepository repository;
  final EpubReadingState? initialState;

  @override
  State<EpubReaderScreen> createState() => _EpubReaderScreenState();
}

class _EpubReaderScreenState extends State<EpubReaderScreen> {
  final GlobalKey<EpubReaderViewState> _viewKey =
      GlobalKey<EpubReaderViewState>();

  late final String? _initialCfi = widget.initialState?.cfi;
  late final double _initialFontScale = widget.initialState?.fontScale ?? 1;
  late final String _initialTheme = widget.initialState?.theme ?? 'light';

  String _cfi = '';
  double _fraction = 0;
  String _tocLabel = '';
  double _fontScale = 1;
  String _theme = 'light';
  List<EpubTocItem> _toc = const <EpubTocItem>[];
  List<EpubTextAnnotation> _annotations = const <EpubTextAnnotation>[];
  bool _annotationsLoaded = false;
  EpubReaderSelection? _selection;
  int _lastHighlightColor = 0xFFF3D36B;
  bool _annotationSheetOpen = false;
  bool _annotationActionBusy = false;
  bool _loading = true;
  String? _error;
  Future<void> _saveQueue = Future<void>.value();

  static const Map<String, String> _themeLabels = <String, String>{
    'light': '浅色',
    'sepia': '羊皮纸',
    'dark': '深色',
  };

  @override
  void initState() {
    super.initState();
    _cfi = _initialCfi ?? '';
    _fontScale = _initialFontScale;
    _theme = _initialTheme;
    _fraction = widget.initialState?.fraction ?? 0;
    unawaited(_loadAnnotations());
  }

  Future<void> _loadAnnotations() async {
    try {
      final annotations = await widget.repository.epubTextAnnotationsFor(
        widget.entry.versionId,
      );
      if (!mounted) return;
      setState(() {
        _annotations = annotations;
        _annotationsLoaded = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _annotationsLoaded = true);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('E_EPUB_ANNOTATIONS: $error')));
    }
  }

  EpubReaderAnnotation _readerAnnotation(EpubTextAnnotation annotation) {
    return EpubReaderAnnotation(
      id: annotation.id,
      cfi: annotation.cfiRange,
      colorArgb: annotation.colorArgb,
    );
  }

  void _onSelection(EpubReaderSelection selection) {
    if (!mounted) return;
    setState(() => _selection = selection);
  }

  void _onSelectionCleared() {
    if (!mounted || _selection == null) return;
    setState(() => _selection = null);
  }

  void _onAnnotationTap(String id) {
    EpubTextAnnotation? annotation;
    for (final candidate in _annotations) {
      if (candidate.id == id) {
        annotation = candidate;
        break;
      }
    }
    if (annotation != null) {
      unawaited(_openAnnotationEditor(existing: annotation));
    }
  }

  Future<void> _closeSelection() async {
    if (!mounted) return;
    setState(() => _selection = null);
    await _viewKey.currentState?.clearSelection();
  }

  Future<void> _quickHighlight() async {
    final selection = _selection;
    if (selection == null || _annotationActionBusy) return;
    for (final annotation in _annotations) {
      if (annotation.cfiRange == selection.cfi) {
        await _openAnnotationEditor(existing: annotation);
        return;
      }
    }
    _annotationActionBusy = true;
    try {
      final saved = await widget.repository.addEpubTextAnnotation(
        documentVersionId: widget.entry.versionId,
        spineHref: selection.spineHref,
        cfiRange: selection.cfi,
        exactQuote: selection.quote,
        prefix: selection.prefix.isEmpty ? null : selection.prefix,
        suffix: selection.suffix.isEmpty ? null : selection.suffix,
        colorArgb: _lastHighlightColor,
      );
      if (!mounted) return;
      setState(() {
        _annotations = <EpubTextAnnotation>[..._annotations, saved];
        _selection = null;
      });
      await _viewKey.currentState?.addAnnotation(_readerAnnotation(saved));
      await _viewKey.currentState?.clearSelection();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已添加高亮')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('E_EPUB_ANNOTATION: $error')));
    } finally {
      _annotationActionBusy = false;
    }
  }

  Future<void> _openAnnotationEditor({
    EpubReaderSelection? selection,
    EpubTextAnnotation? existing,
  }) async {
    if (_annotationSheetOpen || (selection == null && existing == null)) return;
    _annotationSheetOpen = true;
    final sourceQuote = existing?.exactQuote ?? selection!.quote;
    final noteController = TextEditingController(text: existing?.note ?? '');
    var chosenColor = existing?.colorArgb ?? _lastHighlightColor;
    var saving = false;
    String? sheetError;

    try {
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        sheetAnimationStyle: AppMotion.sheet(context),
        builder: (sheetContext) {
          return StatefulBuilder(
            builder: (sheetBodyContext, setSheetState) {
              final theme = Theme.of(sheetBodyContext);
              final scheme = theme.colorScheme;

              Future<void> save() async {
                if (saving) return;
                setSheetState(() {
                  saving = true;
                  sheetError = null;
                });
                final note = noteController.text.trim();
                try {
                  final EpubTextAnnotation saved;
                  if (existing == null) {
                    final selected = selection!;
                    saved = await widget.repository.addEpubTextAnnotation(
                      documentVersionId: widget.entry.versionId,
                      spineHref: selected.spineHref,
                      cfiRange: selected.cfi,
                      exactQuote: selected.quote,
                      prefix: selected.prefix.isEmpty ? null : selected.prefix,
                      suffix: selected.suffix.isEmpty ? null : selected.suffix,
                      colorArgb: chosenColor,
                      note: note.isEmpty ? null : note,
                    );
                    if (!mounted) return;
                    setState(() {
                      _annotations = <EpubTextAnnotation>[
                        ..._annotations,
                        saved,
                      ];
                      _selection = null;
                      _lastHighlightColor = chosenColor;
                    });
                    await _viewKey.currentState?.addAnnotation(
                      _readerAnnotation(saved),
                    );
                  } else {
                    saved = await widget.repository.updateEpubTextAnnotation(
                      annotationId: existing.id,
                      colorArgb: chosenColor,
                      note: note.isEmpty ? null : note,
                    );
                    if (!mounted) return;
                    setState(() {
                      _annotations = <EpubTextAnnotation>[
                        for (final annotation in _annotations)
                          annotation.id == saved.id ? saved : annotation,
                      ];
                      _lastHighlightColor = chosenColor;
                    });
                    await _viewKey.currentState?.updateAnnotation(
                      _readerAnnotation(saved),
                    );
                  }
                  await _viewKey.currentState?.clearSelection();
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(existing == null ? '已保存高亮批注' : '批注已更新'),
                    ),
                  );
                } catch (error) {
                  if (!sheetContext.mounted) return;
                  setSheetState(() {
                    saving = false;
                    sheetError = '保存失败：$error';
                  });
                }
              }

              Future<void> remove() async {
                if (existing == null || saving) return;
                setSheetState(() {
                  saving = true;
                  sheetError = null;
                });
                try {
                  await widget.repository.deleteEpubTextAnnotation(existing.id);
                  if (!mounted) return;
                  setState(() {
                    _annotations = <EpubTextAnnotation>[
                      for (final annotation in _annotations)
                        if (annotation.id != existing.id) annotation,
                    ];
                  });
                  await _viewKey.currentState?.removeAnnotation(existing.id);
                  await _viewKey.currentState?.clearSelection();
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                  if (!mounted) return;
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text('已删除批注')));
                } catch (error) {
                  if (!sheetContext.mounted) return;
                  setSheetState(() {
                    saving = false;
                    sheetError = '删除失败：$error';
                  });
                }
              }

              return SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    0,
                    24,
                    20 + MediaQuery.viewInsetsOf(sheetBodyContext).bottom,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                existing == null ? '添加高亮批注' : '编辑批注',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: '关闭',
                              onPressed: saving
                                  ? null
                                  : () => Navigator.pop(sheetContext),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                            child: Text(
                              '“$sourceQuote”',
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          '高亮颜色',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: <Widget>[
                            for (final option in _highlightColors)
                              Tooltip(
                                message: option.label,
                                child: Semantics(
                                  button: true,
                                  selected: chosenColor == option.argb,
                                  label: '高亮颜色：${option.label}',
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: saving
                                        ? null
                                        : () => setSheetState(
                                            () => chosenColor = option.argb,
                                          ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(4),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Container(
                                            width: 44,
                                            height: 44,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: Color(option.argb),
                                              border: Border.all(
                                                color:
                                                    chosenColor == option.argb
                                                    ? scheme.primary
                                                    : scheme.outlineVariant,
                                                width:
                                                    chosenColor == option.argb
                                                    ? 3
                                                    : 1,
                                              ),
                                            ),
                                            child: chosenColor == option.argb
                                                ? Icon(
                                                    Icons.check_rounded,
                                                    color: scheme.onSurface,
                                                    size: 20,
                                                  )
                                                : null,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            option.label,
                                            style: theme.textTheme.labelSmall
                                                ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          '批注（可选）',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: scheme.onSurfaceVariant,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: noteController,
                          enabled: !saving,
                          minLines: 2,
                          maxLines: 4,
                          maxLength: 2000,
                          textInputAction: TextInputAction.newline,
                          decoration: InputDecoration(
                            hintText: '写下你的想法（可选）',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        if (sheetError != null) ...<Widget>[
                          const SizedBox(height: 8),
                          Text(
                            sheetError!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.error,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            if (existing != null)
                              TextButton.icon(
                                onPressed: saving
                                    ? null
                                    : () => unawaited(remove()),
                                icon: const Icon(Icons.delete_outline_rounded),
                                label: const Text('删除'),
                              ),
                            const Spacer(),
                            TextButton(
                              onPressed: saving
                                  ? null
                                  : () => Navigator.pop(sheetContext),
                              child: const Text('取消'),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: saving
                                  ? null
                                  : () => unawaited(save()),
                              child: saving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text('保存'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    } finally {
      _annotationSheetOpen = false;
      noteController.dispose();
    }
  }

  Future<void> _openAnnotations() async {
    if (_annotationSheetOpen) return;
    _annotationSheetOpen = true;
    EpubTextAnnotation? editAfterClose;
    try {
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        sheetAnimationStyle: AppMotion.sheet(context),
        builder: (sheetContext) {
          final theme = Theme.of(sheetContext);
          final scheme = theme.colorScheme;
          return SafeArea(
            top: false,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 580),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 16, 6),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '批注',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${_annotations.length} 条',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: '关闭',
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  if (_annotations.isEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
                      child: Column(
                        children: <Widget>[
                          Icon(
                            Icons.sticky_note_2_outlined,
                            size: 32,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 10),
                          const Text('还没有批注'),
                          const SizedBox(height: 6),
                          Text(
                            '长按正文选择文字，即可高亮或写下批注。',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        padding: const EdgeInsets.only(bottom: 12),
                        itemCount: _annotations.length,
                        separatorBuilder: (_, _) => Divider(
                          height: 1,
                          indent: 24,
                          endIndent: 24,
                          color: scheme.outlineVariant.withValues(alpha: 0.5),
                        ),
                        itemBuilder: (context, index) {
                          final annotation = _annotations[index];
                          return ListTile(
                            contentPadding: const EdgeInsets.fromLTRB(
                              20,
                              8,
                              8,
                              8,
                            ),
                            onTap: () {
                              Navigator.pop(sheetContext);
                              unawaited(
                                _viewKey.currentState?.goToCfi(
                                      annotation.cfiRange,
                                    ) ??
                                    Future<void>.value(),
                              );
                            },
                            leading: Container(
                              width: 6,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Color(annotation.colorArgb),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                            title: Text(
                              '“${annotation.exactQuote}”',
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: annotation.hasNote
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      annotation.note!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                  )
                                : null,
                            trailing: IconButton(
                              tooltip: '编辑批注',
                              onPressed: () {
                                editAfterClose = annotation;
                                Navigator.pop(sheetContext);
                              },
                              icon: const Icon(Icons.edit_outlined, size: 20),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    } finally {
      _annotationSheetOpen = false;
    }
    if (!mounted || editAfterClose == null) return;
    await _openAnnotationEditor(existing: editAfterClose);
  }

  void _onRelocate(String cfi, double fraction, String tocLabel) {
    if (cfi.isNotEmpty) _cfi = cfi;
    _fraction = fraction.clamp(0.0, 1.0).toDouble();
    _tocLabel = tocLabel;
    if (mounted) setState(() {});
    _queueSave();
  }

  void _onToc(List<EpubTocItem> items) {
    if (!mounted) return;
    setState(() => _toc = items);
  }

  void _onReady() {
    if (mounted) setState(() => _loading = false);
  }

  void _onError(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _loading = false;
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('E_EPUB: $message')));
  }

  void _queueSave() {
    final cfi = _cfi;
    if (cfi.isEmpty) return;
    final fraction = _fraction;
    final fontScale = _fontScale;
    final theme = _theme;
    _saveQueue = _saveQueue.then((_) async {
      try {
        await widget.repository.saveEpubState(
          documentVersionId: widget.entry.versionId,
          cfi: cfi,
          fraction: fraction,
          fontScale: fontScale,
          theme: theme,
        );
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('E_EPUB_STATE: $error')));
        }
      }
    });
  }

  Future<void> _openToc() async {
    final items = _toc;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      sheetAnimationStyle: AppMotion.sheet(context),
      builder: (context) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 16, 6),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '目录',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '${items.length} 项',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: '关闭',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 8, 24, 32),
                    child: Text('这本书没有可用目录'),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(bottom: 12),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return ListTile(
                          contentPadding: EdgeInsets.only(
                            left: 24 + item.depth * 18.0,
                            right: 18,
                          ),
                          title: Text(
                            item.label.isEmpty ? '未命名章节' : item.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          enabled: item.href.isNotEmpty,
                          trailing: item.href.isEmpty
                              ? null
                              : Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: scheme.onSurfaceVariant,
                                ),
                          onTap: item.href.isEmpty
                              ? null
                              : () {
                                  Navigator.pop(context);
                                  unawaited(
                                    _viewKey.currentState?.goToHref(
                                          item.href,
                                        ) ??
                                        Future<void>.value(),
                                  );
                                },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openDisplaySettings() async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: AppMotion.sheet(context),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '显示设置',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: '关闭',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        const Expanded(child: _EpubSettingsLabel('字号')),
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
                            '${(_fontScale * 100).round()}%',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _fontScale,
                      min: 0.8,
                      max: 1.6,
                      divisions: 16,
                      label: '${(_fontScale * 100).round()}%',
                      onChanged: (value) {
                        setState(() => _fontScale = value);
                        setSheetState(() {});
                        unawaited(
                          _viewKey.currentState?.setFontScale(value) ??
                              Future<void>.value(),
                        );
                        _queueSave();
                      },
                    ),
                    const SizedBox(height: 14),
                    const _EpubSettingsLabel('主题'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: <Widget>[
                        for (final entry in _themeLabels.entries)
                          ChoiceChip(
                            label: Text(entry.value),
                            selected: _theme == entry.key,
                            shape: const StadiumBorder(),
                            side: BorderSide(
                              color: scheme.outlineVariant.withValues(
                                alpha: 0.85,
                              ),
                            ),
                            onSelected: (_) {
                              setState(() => _theme = entry.key);
                              setSheetState(() {});
                              unawaited(
                                _viewKey.currentState?.setTheme(entry.key) ??
                                    Future<void>.value(),
                              );
                              _queueSave();
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('完成'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (_fraction.clamp(0.0, 1.0) * 100).round();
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
              'EPUB · 可重排版',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          Tooltip(
            message: '批注',
            child: TextButton.icon(
              onPressed: _annotationsLoaded ? _openAnnotations : null,
              icon: const Icon(Icons.sticky_note_2_outlined, size: 18),
              label: const Text('批注'),
            ),
          ),
          Tooltip(
            message: '目录',
            child: TextButton.icon(
              onPressed: _toc.isEmpty ? null : _openToc,
              icon: const Icon(Icons.toc_rounded, size: 18),
              label: const Text('目录'),
            ),
          ),
          Tooltip(
            message: '显示设置',
            child: TextButton.icon(
              onPressed: _openDisplaySettings,
              icon: const Icon(Icons.text_fields_rounded, size: 18),
              label: const Text('显示'),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (_annotationsLoaded)
            EpubReaderView(
              key: _viewKey,
              epubPath: widget.entry.filePath,
              initialCfi: _initialCfi,
              initialFontScale: _initialFontScale,
              initialTheme: _initialTheme,
              initialAnnotations: <EpubReaderAnnotation>[
                for (final annotation in _annotations)
                  _readerAnnotation(annotation),
              ],
              onRelocate: _onRelocate,
              onToc: _onToc,
              onSelection: _onSelection,
              onSelectionCleared: _onSelectionCleared,
              onAnnotationTap: _onAnnotationTap,
              onReady: _onReady,
              onError: _onError,
            ),
          if (_loading)
            ColoredBox(
              color: scheme.surface.withValues(alpha: 0.93),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    CircularProgressIndicator(),
                    const SizedBox(height: 12),
                    Text(
                      '正在打开 EPUB…',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_error != null)
            Positioned(
              left: 16,
              right: 16,
              top: 12,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline_rounded,
                      size: 20,
                      color: scheme.onErrorContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '无法显示 EPUB：$_error',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onErrorContainer,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _EpubBottomBar(
              label: _tocLabel.isEmpty
                  ? '已读 $percent%'
                  : '$_tocLabel · $percent%',
              progress: _fraction.clamp(0.0, 1.0).toDouble(),
              onPrev: _loading
                  ? null
                  : () => unawaited(
                      _viewKey.currentState?.prev() ?? Future<void>.value(),
                    ),
              onNext: _loading
                  ? null
                  : () => unawaited(
                      _viewKey.currentState?.next() ?? Future<void>.value(),
                    ),
            ),
          ),
          if (_selection != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: MediaQuery.paddingOf(context).bottom + 82,
              child: _EpubSelectionBar(
                selection: _selection!,
                onHighlight: _quickHighlight,
                onComment: () =>
                    unawaited(_openAnnotationEditor(selection: _selection)),
                onDismiss: () => unawaited(_closeSelection()),
              ),
            ),
        ],
      ),
    );
  }
}

class _EpubSettingsLabel extends StatelessWidget {
  const _EpubSettingsLabel(this.text);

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

class _EpubBottomBar extends StatelessWidget {
  const _EpubBottomBar({
    required this.label,
    required this.progress,
    required this.onPrev,
    required this.onNext,
  });

  final String label;
  final double progress;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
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
              padding: const EdgeInsets.fromLTRB(8, 2, 8, 4),
              child: Row(
                children: <Widget>[
                  IconButton(
                    tooltip: '上一页',
                    onPressed: onPrev,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '下一页',
                    onPressed: onNext,
                    icon: const Icon(Icons.chevron_right_rounded),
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

class _EpubSelectionBar extends StatelessWidget {
  const _EpubSelectionBar({
    required this.selection,
    required this.onHighlight,
    required this.onComment,
    required this.onDismiss,
  });

  final EpubReaderSelection selection;
  final VoidCallback onHighlight;
  final VoidCallback onComment;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainerHigh,
      elevation: 8,
      shadowColor: scheme.shadow.withValues(alpha: 0.22),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 6, 6),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '“${selection.quote}”',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              onPressed: onHighlight,
              icon: const Icon(Icons.format_color_fill_rounded, size: 18),
              label: const Text('高亮'),
            ),
            const SizedBox(width: 2),
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              onPressed: onComment,
              icon: const Icon(Icons.edit_note_rounded, size: 18),
              label: const Text('批注'),
            ),
            IconButton(
              tooltip: '取消选择',
              onPressed: onDismiss,
              icon: const Icon(Icons.close_rounded, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}
