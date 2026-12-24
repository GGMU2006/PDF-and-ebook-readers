import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:reader_epub/reader_epub.dart';
import 'package:storage/storage.dart';

import 'app_theme.dart';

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
          EpubReaderView(
            key: _viewKey,
            epubPath: widget.entry.filePath,
            initialCfi: _initialCfi,
            initialFontScale: _initialFontScale,
            initialTheme: _initialTheme,
            onRelocate: _onRelocate,
            onToc: _onToc,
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
