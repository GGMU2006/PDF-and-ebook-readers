import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:reader_epub/reader_epub.dart';
import 'package:reader_pdf/reader_pdf.dart';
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

sealed class _EpubExportSignal {
  const _EpubExportSignal();
}

final class _EpubExportPageSignal extends _EpubExportSignal {
  const _EpubExportPageSignal(this.page);

  final EpubPdfExportPage page;
}

final class _EpubExportDoneSignal extends _EpubExportSignal {
  const _EpubExportDoneSignal();
}

final class _EpubExportRestoredSignal extends _EpubExportSignal {
  const _EpubExportRestoredSignal();
}

final class _EpubExportCancelSignal extends _EpubExportSignal {
  const _EpubExportCancelSignal();
}

final class _EpubExportErrorSignal extends _EpubExportSignal {
  const _EpubExportErrorSignal(this.message);

  final String message;
}

enum _EpubPdfExportScope { section, book }

enum _EpubPdfExportQuality {
  standard(
    maxWidth: 1240,
    jpegQuality: 80,
    label: '标准',
    detail: '1240 px/页，体积更小，推荐整本书',
  ),
  high(
    maxWidth: null,
    jpegQuality: 86,
    label: '高清',
    detail: '原始屏幕分辨率，适合当前章节或需要放大的页面',
  );

  const _EpubPdfExportQuality({
    required this.maxWidth,
    required this.jpegQuality,
    required this.label,
    required this.detail,
  });

  final int? maxWidth;
  final int jpegQuality;
  final String label;
  final String detail;
}

final class _EpubPdfExportOptions {
  const _EpubPdfExportOptions({required this.scope, required this.quality});

  final _EpubPdfExportScope scope;
  final _EpubPdfExportQuality quality;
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
  final Queue<_EpubExportSignal> _exportSignals = Queue<_EpubExportSignal>();
  Completer<void>? _exportSignalWaiter;
  bool _exporting = false;
  bool _exportCancelRequested = false;
  bool _exportFinalizing = false;
  int _exportPageCount = 0;
  double _exportFraction = 0;
  String _exportStatus = '';
  _EpubPdfExportQuality _exportQuality = _EpubPdfExportQuality.standard;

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

  void _onPdfExportPage(EpubPdfExportPage page) {
    _pushExportSignal(_EpubExportPageSignal(page));
  }

  void _onPdfExportDone() {
    _pushExportSignal(const _EpubExportDoneSignal());
  }

  void _onPdfExportRestored() {
    _pushExportSignal(const _EpubExportRestoredSignal());
  }

  void _pushExportSignal(_EpubExportSignal signal) {
    if (!_exporting) return;
    _exportSignals.add(signal);
    final waiter = _exportSignalWaiter;
    _exportSignalWaiter = null;
    if (waiter != null && !waiter.isCompleted) waiter.complete();
  }

  Future<_EpubExportSignal> _takeExportSignal() async {
    while (_exportSignals.isEmpty) {
      final waiter = Completer<void>();
      _exportSignalWaiter = waiter;
      await waiter.future.timeout(const Duration(seconds: 30));
    }
    return _exportSignals.removeFirst();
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
    if (_exporting) return;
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
    if (_exporting) {
      _pushExportSignal(_EpubExportErrorSignal(message));
      return;
    }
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

  Future<void> _exportPdf() async {
    if (_exporting || _loading || !_annotationsLoaded) return;
    final view = _viewKey.currentState;
    if (view == null || view.androidWebViewIdentifier == null) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('当前设备不支持 EPUB→PDF 导出')));
      }
      return;
    }
    final themeLabel = _themeLabels[_theme] ?? _theme;
    final chapterLabel = _tocLabel.trim();
    var quality = _exportQuality;
    final confirmed = await showDialog<_EpubPdfExportOptions>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('生成手写版 PDF'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '将按当前字号 ${(_fontScale * 100).round()}%、$themeLabel 主题，把当前章节或整本 EPUB 生成为固定分页 PDF 并加入书库。\n\n'
                  '${chapterLabel.isEmpty ? '' : '当前章节：$chapterLabel\n\n'}'
                  '生成后可在书库打开这份 PDF，像现有 PDF 一样手写、保存并导出带笔记 PDF。原 EPUB 和文字批注会保留。\n\n'
                  'PDF 为页面图像型：保持当前排版，但文字不可选择或搜索。整本生成需要逐页截图，书较长时会花较长时间；建议整本用标准清晰度，单章或需放大时用高清。',
                ),
                const SizedBox(height: 18),
                Text(
                  '导出清晰度',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final option in _EpubPdfExportQuality.values)
                      ChoiceChip(
                        label: Text(option.label),
                        selected: quality == option,
                        shape: const StadiumBorder(),
                        onSelected: (_) {
                          setDialogState(() => quality = option);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  quality.detail,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                _EpubPdfExportOptions(
                  scope: _EpubPdfExportScope.section,
                  quality: quality,
                ),
              ),
              child: const Text('当前章节'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                _EpubPdfExportOptions(
                  scope: _EpubPdfExportScope.book,
                  quality: quality,
                ),
              ),
              child: const Text('整本书'),
            ),
          ],
        ),
      ),
    );
    if (confirmed == null || !mounted) return;
    _exportQuality = confirmed.quality;
    final title =
        confirmed.scope == _EpubPdfExportScope.section &&
            chapterLabel.isNotEmpty
        ? '${widget.entry.title} · $chapterLabel（手写版）'
        : '${widget.entry.title}（手写版）';
    await _runPdfExport(confirmed.scope, confirmed.quality, title);
  }

  Future<void> _finishPdfExportAndWait(EpubReaderViewState view) async {
    await view.finishPdfExport();
    while (true) {
      final signal = await _takeExportSignal();
      if (signal is _EpubExportRestoredSignal) return;
    }
  }

  Future<void> _runPdfExport(
    _EpubPdfExportScope scope,
    _EpubPdfExportQuality quality,
    String title,
  ) async {
    final view = _viewKey.currentState;
    if (view == null) return;
    final backupCfi = _cfi;
    final backupFraction = _fraction;
    final backupTocLabel = _tocLabel;
    final tempRoot = await getTemporaryDirectory();
    final exportDir = await Directory(
      '${tempRoot.path}/epub-export-${DateTime.now().microsecondsSinceEpoch}',
    ).create(recursive: true);
    final images = <String>[];
    _exportSignals.clear();
    _exportSignalWaiter = null;
    _exportCancelRequested = false;
    _exportPageCount = 0;
    _exportFraction = 0;
    setState(() {
      _exporting = true;
      _exportStatus = '正在准备 EPUB 页面…';
      _selection = null;
    });
    var began = false;
    var restored = false;
    var cancelled = false;
    var exportedPages = 0;
    String? failure;
    try {
      await view.clearSelection();
      await view.beginPdfExport(
        scope == _EpubPdfExportScope.section ? 'section' : 'all',
      );
      began = true;
      while (true) {
        final signal = await _takeExportSignal();
        if (signal is _EpubExportCancelSignal || _exportCancelRequested) {
          cancelled = true;
          break;
        }
        if (signal is _EpubExportErrorSignal) {
          throw StateError(signal.message);
        }
        if (signal is _EpubExportDoneSignal) break;
        if (signal is _EpubExportPageSignal) {
          final page = signal.page;
          if (!mounted) {
            cancelled = true;
            break;
          }
          final imagePath =
              '${exportDir.path}/page-${_exportPageCount.toString().padLeft(4, '0')}.jpg';
          setState(() {
            _exportStatus = '正在生成第 ${_exportPageCount + 1} 页…';
            _exportFraction = page.fraction.clamp(0.0, 1.0).toDouble();
          });
          await const MethodChannel('com.ggmu2006.pdfreader/epub_print')
              .invokeMapMethod<String, Object?>(
                'captureWebView',
                <String, Object?>{
                  'webViewId': view.androidWebViewIdentifier,
                  'outputPath': imagePath,
                  'quality': quality.jpegQuality,
                  'maxWidth': quality.maxWidth,
                },
              );
          if (!mounted) {
            cancelled = true;
            break;
          }
          images.add(imagePath);
          _exportPageCount++;
          setState(() {
            _exportFraction = page.fraction.clamp(0.0, 1.0).toDouble();
            _exportStatus = '正在生成第 $_exportPageCount 页…';
          });
          await view.advancePdfExport();
        }
      }
      if (!cancelled) {
        setState(() {
          _exportFinalizing = true;
          _exportStatus = '正在完成 EPUB 页面…';
        });
      }
      await _finishPdfExportAndWait(view);
      restored = true;
      if (_exportCancelRequested) cancelled = true;
      if (!cancelled) {
        if (images.isEmpty) throw StateError('没有生成任何页面');
        setState(() {
          _exportStatus = '正在封装 PDF…';
          _exportFraction = 1;
        });
        final pdfPath = '${exportDir.path}/epub-export.pdf';
        final pageCount = await writeJpegPagesPdf(
          imagePaths: images,
          outputPath: pdfPath,
        );
        exportedPages = pageCount;
        setState(() => _exportStatus = '正在加入书库…');
        final geometries = await readPdfPageGeometries(pdfPath);
        final imported = await widget.repository.importPdf(
          sourceFile: File(pdfPath),
          title: title,
          pageCount: pageCount,
          pageGeometries: geometries,
        );
        debugPrint(
          'EPUB_EXPORT ${imported.documentId} $pageCount pages '
          'quality=${quality.name}',
        );
      }
    } catch (error) {
      failure = '$error';
    } finally {
      if (began && !restored) {
        try {
          await _finishPdfExportAndWait(view);
        } catch (_) {
          // Best effort: the export itself already failed.
        }
      }
      if (mounted) {
        setState(() {
          _exporting = false;
          _exportCancelRequested = false;
          _exportFinalizing = false;
          _exportStatus = '';
          _exportFraction = 0;
          _exportPageCount = 0;
          _cfi = backupCfi;
          _fraction = backupFraction;
          _tocLabel = backupTocLabel;
        });
      }
      _exportSignals.clear();
      _exportSignalWaiter = null;
      try {
        await exportDir.delete(recursive: true);
      } catch (_) {}
      _queueSave();
    }
    if (!mounted) return;
    if (failure != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('E_EPUB_EXPORT: $failure')));
      return;
    }
    if (cancelled) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已取消导出')));
      return;
    }
    final goLibrary = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('已生成手写版 PDF'),
        content: Text(
          '《$title》已加入书库，共 $exportedPages 页（${quality.label}清晰度）。\n\n'
          '可在书库打开这份 PDF，用现有手写功能记笔记，再使用“导出”生成带笔记 PDF。原 EPUB 和文字批注保留。\n\n'
          'PDF 是页面图像型，文字不可选择或搜索。',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('留在此处'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('回书库查看'),
          ),
        ],
      ),
    );
    if (goLibrary == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _cancelPdfExport() {
    if (!_exporting || _exportCancelRequested) return;
    setState(() => _exportCancelRequested = true);
    _pushExportSignal(const _EpubExportCancelSignal());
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
    return PopScope(
      canPop: !_exporting,
      child: Scaffold(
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
                onPressed: _annotationsLoaded && !_exporting
                    ? _openAnnotations
                    : null,
                icon: const Icon(Icons.sticky_note_2_outlined, size: 18),
                label: const Text('批注'),
              ),
            ),
            Tooltip(
              message: '目录',
              child: TextButton.icon(
                onPressed: _toc.isEmpty || _exporting ? null : _openToc,
                icon: const Icon(Icons.toc_rounded, size: 18),
                label: const Text('目录'),
              ),
            ),
            Tooltip(
              message: '显示设置',
              child: TextButton.icon(
                onPressed: _exporting ? null : _openDisplaySettings,
                icon: const Icon(Icons.text_fields_rounded, size: 18),
                label: const Text('显示'),
              ),
            ),
            Tooltip(
              message: '导出为 PDF（可手写版）',
              child: TextButton.icon(
                onPressed: _loading || _exporting
                    ? null
                    : () => unawaited(_exportPdf()),
                icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                label: const Text('导出'),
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
                onPdfExportPage: _onPdfExportPage,
                onPdfExportDone: _onPdfExportDone,
                onPdfExportRestored: _onPdfExportRestored,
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
            if (_exporting)
              Positioned.fill(
                child: _EpubExportOverlay(
                  status: _exportStatus,
                  pageCount: _exportPageCount,
                  fraction: _exportFraction,
                  cancelling: _exportCancelRequested,
                  finalizing: _exportFinalizing,
                  onCancel: _cancelPdfExport,
                ),
              ),
          ],
        ),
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

class _EpubExportOverlay extends StatelessWidget {
  const _EpubExportOverlay({
    required this.status,
    required this.pageCount,
    required this.fraction,
    required this.cancelling,
    required this.finalizing,
    required this.onCancel,
  });

  final String status;
  final int pageCount;
  final double fraction;
  final bool cancelling;
  final bool finalizing;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = (fraction.clamp(0.0, 1.0) * 100).round();
    return Stack(
      children: <Widget>[
        const ModalBarrier(dismissible: false, color: Color(0x8A211C17)),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: scheme.surface,
              elevation: 12,
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 22, 24, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.picture_as_pdf_outlined,
                      size: 32,
                      color: scheme.primary,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '正在生成手写版 PDF',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      status,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: fraction.clamp(0.0, 1.0).toDouble(),
                        minHeight: 5,
                        backgroundColor: scheme.surfaceContainerHigh,
                        color: scheme.secondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '已生成 $pageCount 页 · $percent%',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '按当前字号与主题逐页生成图像型 PDF；书较长时需要一些时间。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton(
                      onPressed: cancelling || finalizing ? null : onCancel,
                      child: Text(
                        finalizing
                            ? '正在完成 PDF…'
                            : cancelling
                            ? '正在取消…'
                            : '取消生成',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
