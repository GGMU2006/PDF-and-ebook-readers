import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:reader_epub/reader_epub.dart';
import 'package:storage/storage.dart';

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
      builder: (context) {
        return SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 560),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '目录',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: '关闭',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                ),
                if (items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, 32),
                    child: Text('这本书没有可用目录'),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return ListTile(
                          contentPadding: EdgeInsets.only(
                            left: 20 + item.depth * 18.0,
                            right: 20,
                          ),
                          title: Text(
                            item.label.isEmpty ? '未命名章节' : item.label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          enabled: item.href.isNotEmpty,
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
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '显示设置',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: '关闭',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '字号',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text('${(_fontScale * 100).round()}%'),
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
                    const SizedBox(height: 8),
                    Text('主题', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      children: <Widget>[
                        for (final entry in _themeLabels.entries)
                          ChoiceChip(
                            label: Text(entry.value),
                            selected: _theme == entry.key,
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
                    const SizedBox(height: 20),
                    OutlinedButton(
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
    final percent = (_fraction.clamp(0.0, 1.0) * 100).round();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.entry.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: <Widget>[
          IconButton(
            tooltip: '目录',
            onPressed: _toc.isEmpty ? null : _openToc,
            icon: const Icon(Icons.list_alt_outlined),
          ),
          IconButton(
            tooltip: '显示设置',
            onPressed: _openDisplaySettings,
            icon: const Icon(Icons.text_fields_outlined),
          ),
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
            const ColoredBox(
              color: Color(0xCCFFFFFF),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('正在打开 EPUB…'),
                  ],
                ),
              ),
            ),
          if (_error != null)
            Positioned(
              left: 12,
              right: 12,
              top: 12,
              child: Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    '无法显示 EPUB：$_error',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Material(
                color: Theme.of(context).colorScheme.surface
                    .withValues(alpha: 0.94),
                elevation: 1,
                child: Row(
                  children: <Widget>[
                    IconButton(
                      tooltip: '上一页',
                      onPressed: _loading
                          ? null
                          : () => unawaited(
                              _viewKey.currentState?.prev() ??
                                  Future<void>.value(),
                            ),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            _tocLabel.isEmpty
                                ? '已读 $percent%'
                                : '$_tocLabel · $percent%',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: '下一页',
                      onPressed: _loading
                          ? null
                          : () => unawaited(
                              _viewKey.currentState?.next() ??
                                  Future<void>.value(),
                            ),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
