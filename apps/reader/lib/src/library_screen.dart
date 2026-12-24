import 'dart:async';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:reader_epub/reader_epub.dart';
import 'package:reader_pdf/reader_pdf.dart';
import 'package:share_plus/share_plus.dart';
import 'package:storage/storage.dart';

import 'book_cover_store.dart';
import 'diagnostics_screen.dart';
import 'epub_reader_screen.dart';
import 'imported_reader_screen.dart';
import 'pressable_surface.dart';
import 'reader_screen.dart';
import 'sample_loader.dart';
import 'telemetry.dart';

typedef LibraryRepositoryFactory = Future<LibraryRepository> Function();

/// M1 library: imported PDFs, reading positions, built-in G0 sample and
/// diagnostics. Imported PDFs open in a read-only viewer until native geometry
/// support enables ink on arbitrary documents.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({
    super.key,
    required this.telemetry,
    this.repositoryFactory,
    this.startupError,
  });

  final TelemetryRecorder telemetry;
  final LibraryRepositoryFactory? repositoryFactory;
  final Object? startupError;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  LibraryRepository? _repository;
  List<LibraryEntry> _entries = const <LibraryEntry>[];
  AppFailure? _error;
  bool _loading = true;
  bool _importing = false;
  bool _busy = false;
  final BookCoverStore _coverStore = BookCoverStore();
  final Map<String, File> _covers = <String, File>{};
  final Set<String> _coverRequests = <String>{};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    final repository = _repository;
    if (repository != null) {
      unawaited(repository.close());
    }
    super.dispose();
  }

  Future<List<LibraryEntry>> _entriesWithTitleRepair(
    LibraryRepository repository,
  ) async {
    var entries = await repository.listDocuments();
    var changed = false;
    for (final entry in entries) {
      if (!entry.isEpub) continue;
      final title = entry.title.trim();
      if (title.isNotEmpty && title != '未命名 EPUB') continue;
      try {
        final info = await inspectEpubFile(
          entry.filePath,
          fallbackTitle: entry.title,
        );
        final repaired = info.title.trim();
        if (repaired.isNotEmpty &&
            repaired != '未命名 EPUB' &&
            repaired != entry.title) {
          await repository.updateDocumentTitle(entry.documentId, repaired);
          changed = true;
        }
      } catch (_) {
        // Keep the existing placeholder title when the file cannot be read.
      }
    }
    if (changed) entries = await repository.listDocuments();
    return entries;
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    LibraryRepository? repository;
    try {
      repository =
          await (widget.repositoryFactory ??
              DriftLibraryRepository.openDefault)();
      final entries = await _entriesWithTitleRepair(repository);
      if (!mounted) {
        await repository.close();
        return;
      }
      setState(() {
        _repository = repository;
        _entries = entries;
        _loading = false;
      });
      unawaited(_warmCovers());
    } catch (error) {
      await repository?.close();
      if (!mounted) return;
      setState(() {
        _error = error is AppFailure
            ? error
            : const AppFailure(FailureCode.storage, '书库数据库初始化失败');
        _loading = false;
      });
    }
  }

  Future<void> _refresh() async {
    final repository = _repository;
    if (repository == null) return;
    try {
      final entries = await _entriesWithTitleRepair(repository);
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _error = null;
      });
      unawaited(_warmCovers());
    } catch (error) {
      _showFailure(
        error is AppFailure
            ? error
            : const AppFailure(FailureCode.storage, '刷新书库失败'),
      );
    }
  }

  Future<void> _importPdf() async {
    final repository = _repository;
    if (repository == null || _importing) return;
    setState(() => _importing = true);
    try {
      final picked = await openFile(
        acceptedTypeGroups: const <XTypeGroup>[
          XTypeGroup(
            label: 'PDF',
            extensions: <String>['pdf'],
            mimeTypes: <String>['application/pdf'],
          ),
        ],
      );
      if (picked == null) return;
      final source = File(picked.path);
      final geometries = await readPdfPageGeometries(source.path);
      final title = p.basenameWithoutExtension(picked.name).trim();
      await repository.importPdf(
        sourceFile: source,
        title: title.isEmpty ? '未命名 PDF' : title,
        pageCount: geometries.length,
        pageGeometries: geometries,
      );
      final entries = await repository.listDocuments();
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _error = null;
      });
      unawaited(_warmCovers());
      _showSnack('已导入《${title.isEmpty ? '未命名 PDF' : title}》');
    } on AppFailure catch (error) {
      if (mounted) _showFailure(error);
    } catch (error) {
      if (mounted) {
        _showFailure(
          AppFailure(FailureCode.storage, '导入失败：$error', cause: error),
        );
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _importEpub() async {
    final repository = _repository;
    if (repository == null || _importing) return;
    setState(() => _importing = true);
    try {
      final picked = await openFile(
        acceptedTypeGroups: const <XTypeGroup>[
          XTypeGroup(
            label: 'EPUB',
            extensions: <String>['epub'],
            mimeTypes: <String>['application/epub+zip'],
          ),
        ],
      );
      if (picked == null) return;
      final source = File(picked.path);
      final info = await inspectEpubFile(source.path);
      await repository.importEpub(
        sourceFile: source,
        title: info.title,
        spineCount: info.spineCount,
      );
      final entries = await repository.listDocuments();
      if (!mounted) return;
      setState(() {
        _entries = entries;
        _error = null;
      });
      unawaited(_warmCovers());
      _showSnack('已导入《${info.title}》');
    } on AppFailure catch (error) {
      if (mounted) _showFailure(error);
    } catch (error) {
      if (mounted) {
        _showFailure(
          AppFailure(
            FailureCode.invalidArgument,
            'EPUB 导入失败：$error',
            cause: error,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _openEntry(LibraryEntry entry) async {
    final repository = _repository;
    if (repository == null) return;
    if (entry.isEpub) {
      final state = await repository.epubStateFor(entry.versionId);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => EpubReaderScreen(
            entry: entry,
            repository: repository,
            initialState: state,
          ),
        ),
      );
      if (mounted) await _refresh();
      return;
    }
    final page = (await repository.lastPageFor(entry.versionId)) ?? 0;
    final initialPage = page.clamp(0, entry.pageCount - 1).toInt();
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ImportedReaderScreen(
          entry: entry,
          initialPage: initialPage,
          repository: repository,
          telemetry: widget.telemetry,
        ),
      ),
    );
    if (mounted) await _refresh();
  }

  /// Builds/warms real file covers in the background. Entries whose source
  /// has no usable cover stay on the typographic placeholder.
  Future<void> _warmCovers() async {
    final pending = <LibraryEntry>[];
    for (final entry in _entries) {
      if (_coverRequests.add(entry.versionId)) pending.add(entry);
    }
    for (final entry in pending) {
      if (!mounted) return;
      final cover = await _coverStore.coverFor(entry);
      if (!mounted) return;
      if (cover != null) {
        setState(() => _covers[entry.versionId] = cover);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showFailure(AppFailure failure) {
    _showSnack('${failure.code.code}: ${failure.message}');
  }

  void _openSample() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ReaderScreen(
          loadDocument: loadSampleDocument,
          telemetry: widget.telemetry,
        ),
      ),
    );
  }

  void _openDiagnostics() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => DiagnosticsScreen(telemetry: widget.telemetry),
      ),
    );
  }

  Future<void> _backupLibrary() async {
    final repository = _repository;
    if (repository == null || _busy) return;
    setState(() => _busy = true);
    try {
      final temp = await getTemporaryDirectory();
      final stamp = DateTime.now().toIso8601String().replaceAll(
        RegExp(r'[:.]'),
        '-',
      );
      final file = File(p.join(temp.path, 'pdfreader-backup-$stamp.zip'));
      await repository.createBackup(file);
      final saved = await FilePicker.saveFile(
        dialogTitle: '保存书库备份',
        fileName: p.basename(file.path),
        bytes: await file.readAsBytes(),
        mimeType: 'application/zip',
      );
      if (saved != null) {
        if (mounted) _showSnack('备份已保存');
        return;
      }
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile(file.path)],
          subject: 'PDF Reader 书库备份',
          text: 'PDF Reader 书库备份（数据库 + 导入 PDF）',
        ),
      );
      if (mounted) _showSnack('备份已生成，请在分享面板保存');
    } on AppFailure catch (error) {
      if (mounted) _showFailure(error);
    } catch (error) {
      if (mounted) {
        _showFailure(
          AppFailure(FailureCode.storage, '备份失败：$error', cause: error),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreLibrary() async {
    final repository = _repository;
    if (repository == null || _busy) return;
    try {
      final picked = await openFile(
        acceptedTypeGroups: const <XTypeGroup>[
          XTypeGroup(
            label: 'PDF Reader 备份',
            extensions: <String>['zip'],
            mimeTypes: <String>['application/zip'],
          ),
        ],
      );
      if (picked == null || !mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('恢复书库备份？'),
          content: const Text('备份中的文档会合并到当前书库；已有文档不会被删除。'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('恢复'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
      setState(() => _busy = true);
      final summary = await repository.restoreBackup(File(picked.path));
      await _refresh();
      if (mounted) {
        _showSnack(
          '恢复完成：新增 ${summary.documentsAdded} 本文档、'
          '${summary.filesAdded} 个文件',
        );
      }
    } on AppFailure catch (error) {
      if (mounted) _showFailure(error);
    } catch (error) {
      if (mounted) {
        _showFailure(
          AppFailure(FailureCode.storage, '恢复失败：$error', cause: error),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteEntry(LibraryEntry entry) async {
    final repository = _repository;
    if (repository == null || _busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('删除《${entry.title}》？'),
        content: const Text('会删除书库副本、页面几何、笔迹和阅读位置，无法撤销。建议先备份。'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await repository.deleteDocument(entry.documentId);
      await _refresh();
      if (mounted) _showSnack('已删除《${entry.title}》');
    } on AppFailure catch (error) {
      if (mounted) _showFailure(error);
    } catch (error) {
      if (mounted) {
        _showFailure(
          AppFailure(FailureCode.storage, '删除失败：$error', cause: error),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('书库'),
        actions: <Widget>[
          IconButton(
            tooltip: 'G0 诊断与报告',
            onPressed: _openDiagnostics,
            icon: const Icon(Icons.monitor_heart_outlined),
          ),
          PopupMenuButton<String>(
            tooltip: '书库操作',
            enabled: _repository != null && !_busy,
            onSelected: (value) {
              if (value == 'backup') {
                unawaited(_backupLibrary());
              } else if (value == 'restore') {
                unawaited(_restoreLibrary());
              }
            },
            itemBuilder: (context) => const <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'backup',
                child: _MenuAction(icon: Icons.backup_outlined, label: '备份书库'),
              ),
              PopupMenuItem<String>(
                value: 'restore',
                child: _MenuAction(icon: Icons.restore_outlined, label: '恢复备份'),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: _buildBody(context),
      backgroundColor: scheme.surface,
    );
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);
    final importEnabled = _repository != null && !_importing && !_busy;
    return RefreshIndicator(
      onRefresh: _refresh,
      color: theme.colorScheme.primary,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: <Widget>[
          if (widget.startupError != null) ...<Widget>[
            _StartupWarning(error: widget.startupError!),
            const SizedBox(height: 16),
          ],
          _LibraryActions(
            enabled: importEnabled,
            importing: _importing,
            onImportPdf: _importPdf,
            onImportEpub: _importEpub,
          ),
          if (_loading) ...<Widget>[
            const SizedBox(height: 120),
            const Center(child: CircularProgressIndicator()),
          ] else if (_error != null) ...<Widget>[
            _LibraryError(error: _error!, onRetry: _load),
          ] else
            ..._buildLibraryContent(context),
        ],
      ),
    );
  }

  List<Widget> _buildLibraryContent(BuildContext context) {
    return <Widget>[
      const SizedBox(height: 18),
      _SectionHeader(title: '我的书架', trailing: '${_entries.length} 本'),
      const SizedBox(height: 12),
      if (_entries.isEmpty)
        const _EmptyLibrary()
      else
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 860
                ? 3
                : constraints.maxWidth >= 540
                ? 2
                : 1;
            const gap = 14.0;
            final width =
                ((constraints.maxWidth - gap * (columns - 1)) / columns)
                    .floorToDouble();
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: <Widget>[
                for (final entry in _entries)
                  SizedBox(
                    width: width,
                    child: _BookCard(
                      key: ValueKey<String>('book-${entry.documentId}'),
                      entry: entry,
                      coverFile: _covers[entry.versionId],
                      onOpen: () => unawaited(_openEntry(entry)),
                      onDelete: () => unawaited(_deleteEntry(entry)),
                    ),
                  ),
              ],
            );
          },
        ),
      const SizedBox(height: 26),
      _SampleCard(onTap: _openSample),
      const SizedBox(height: 16),
      const _LocalDataNote(),
    ];
  }
}

class _LibraryActions extends StatelessWidget {
  const _LibraryActions({
    required this.enabled,
    required this.importing,
    required this.onImportPdf,
    required this.onImportEpub,
  });

  final bool enabled;
  final bool importing;
  final VoidCallback onImportPdf;
  final VoidCallback onImportEpub;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final leading = importing
        ? SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: scheme.primary,
            ),
          )
        : null;
    return Row(
      children: <Widget>[
        Expanded(
          child: FilledButton.icon(
            onPressed: enabled ? onImportPdf : null,
            icon: leading ?? const Icon(Icons.add_rounded, size: 20),
            label: const Text('导入 PDF'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Tooltip(
            message: '导入 EPUB',
            child: OutlinedButton.icon(
              onPressed: enabled ? onImportEpub : null,
              icon:
                  leading ?? const Icon(Icons.auto_stories_outlined, size: 20),
              label: const Text('导入 EPUB'),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.1,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            trailing,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.72),
        ),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_stories_rounded,
              size: 32,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '书库还是空的',
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Text(
              '导入一本 PDF 或 EPUB，开始你的下一段阅读。\n阅读进度与手写笔迹会留在本机。',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  const _BookCard({
    super.key,
    required this.entry,
    required this.coverFile,
    required this.onOpen,
    required this.onDelete,
  });

  final LibraryEntry entry;
  final File? coverFile;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  double get _progress {
    if (entry.isEpub) return entry.epubFraction.clamp(0.0, 1.0).toDouble();
    if (entry.pageCount <= 1) return entry.lastPageIndex > 0 ? 1 : 0;
    return (entry.lastPageIndex / (entry.pageCount - 1))
        .clamp(0.0, 1.0)
        .toDouble();
  }

  String get _meta {
    if (entry.isEpub) {
      return 'EPUB · 已读 ${(entry.epubFraction.clamp(0.0, 1.0) * 100).round()}% · '
          '${_formatDate(entry.updatedAt)}';
    }
    return '${entry.pageCount} 页 · '
        '读到第 ${entry.lastPageIndex + 1} 页 · '
        '${_formatDate(entry.updatedAt)}';
  }

  static String _formatDate(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PressableSurface(
      onTap: onOpen,
      padding: const EdgeInsets.fromLTRB(14, 13, 4, 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _BookCover(entry: entry, coverFile: coverFile),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  entry.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.28,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 10),
                ExcludeSemantics(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: LinearProgressIndicator(
                      value: _progress,
                      minHeight: 3,
                      backgroundColor: scheme.surfaceContainerHigh,
                      color: entry.isEpub ? scheme.secondary : scheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 2),
          PopupMenuButton<String>(
            tooltip: '文档操作',
            padding: EdgeInsets.zero,
            iconSize: 22,
            icon: Icon(
              Icons.more_horiz_rounded,
              color: scheme.onSurfaceVariant,
            ),
            onSelected: (value) {
              if (value == 'delete') onDelete();
            },
            itemBuilder: (context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'delete',
                height: 48,
                child: _MenuAction(
                  icon: Icons.delete_outline_rounded,
                  label: '删除',
                  color: scheme.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BookPalette {
  const _BookPalette(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

const List<_BookPalette> _coverPalettes = <_BookPalette>[
  _BookPalette(Color(0xFF2F4B57), Color(0xFFF4EAD8)),
  _BookPalette(Color(0xFF8D4B33), Color(0xFFFBEFDF)),
  _BookPalette(Color(0xFF4E5D45), Color(0xFFF3EAD8)),
  _BookPalette(Color(0xFF6A5634), Color(0xFFF9EDD5)),
  _BookPalette(Color(0xFF52455F), Color(0xFFF6E9EF)),
];

_BookPalette _paletteForTitle(String title) {
  var hash = 0;
  for (final rune in title.runes) {
    hash = (hash * 31 + rune) & 0x7fffffff;
  }
  return _coverPalettes[hash % _coverPalettes.length];
}

String _initialFromTitle(String title) {
  for (final rune in title.trim().runes) {
    final isDigit = rune >= 0x30 && rune <= 0x39;
    final isUpper = rune >= 0x41 && rune <= 0x5A;
    final isLower = rune >= 0x61 && rune <= 0x7A;
    final isCjk = rune >= 0x3400 && rune <= 0x9FFF;
    if (isDigit || isUpper || isLower || isCjk) {
      return String.fromCharCode(rune).toUpperCase();
    }
  }
  return '书';
}

class _BookCover extends StatelessWidget {
  const _BookCover({required this.entry, this.coverFile});

  final LibraryEntry entry;
  final File? coverFile;

  Widget _placeholder() {
    return _GeneratedBookCover(entry: entry);
  }

  @override
  Widget build(BuildContext context) {
    final palette = _paletteForTitle(entry.title);
    return ExcludeSemantics(
      child: Container(
        width: 54,
        height: 70,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(11),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: palette.background.withValues(alpha: 0.22),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: coverFile == null
              ? _placeholder()
              : Image.file(
                  coverFile!,
                  fit: BoxFit.cover,
                  cacheWidth: 280,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                  frameBuilder:
                      (context, child, frame, wasSynchronouslyLoaded) {
                        if (wasSynchronouslyLoaded || frame != null) {
                          return child;
                        }
                        return _placeholder();
                      },
                  errorBuilder: (context, error, stackTrace) => _placeholder(),
                ),
        ),
      ),
    );
  }
}

class _GeneratedBookCover extends StatelessWidget {
  const _GeneratedBookCover({required this.entry});

  final LibraryEntry entry;

  @override
  Widget build(BuildContext context) {
    final palette = _paletteForTitle(entry.title);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            palette.background,
            Color.lerp(palette.background, Colors.black, 0.16)!,
          ],
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 5,
            child: ColoredBox(
              color: palette.foreground.withValues(alpha: 0.18),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 5, right: 4, bottom: 10),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _initialFromTitle(entry.title),
                  style: TextStyle(
                    color: palette.foreground,
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 6,
            bottom: 6,
            child: Text(
              entry.isEpub ? 'EPUB' : 'PDF',
              style: TextStyle(
                color: palette.foreground.withValues(alpha: 0.72),
                fontSize: 7.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SampleCard extends StatelessWidget {
  const _SampleCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PressableSurface(
      onTap: onTap,
      borderRadius: 20,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Row(
        children: <Widget>[
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.menu_book_rounded,
              size: 22,
              color: scheme.onSecondaryContainer,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '内置 G0 PDF 样本',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '3 页（竖版 / 横版 / 旋转 90°）· 手写、橡皮、撤销与坐标诊断',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_rounded,
            size: 20,
            color: scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _LocalDataNote extends StatelessWidget {
  const _LocalDataNote();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(
          Icons.lock_outline_rounded,
          size: 14,
          color: scheme.onSurfaceVariant.withValues(alpha: 0.8),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            '本地优先 · 离线可用 · 阅读进度与笔迹自动保存',
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant.withValues(alpha: 0.86),
            ),
          ),
        ),
      ],
    );
  }
}

class _StartupWarning extends StatelessWidget {
  const _StartupWarning({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(18),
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
              'E_PLUGIN_UNAVAILABLE: PDF 引擎初始化失败。\n$error',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onErrorContainer,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LibraryError extends StatelessWidget {
  const _LibraryError({required this.error, required this.onRetry});

  final AppFailure error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 64, 16, 32),
      child: Column(
        children: <Widget>[
          Icon(Icons.error_outline_rounded, size: 36, color: scheme.error),
          const SizedBox(height: 12),
          Text(
            '${error.code.code}: ${error.message}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('重试')),
        ],
      ),
    );
  }
}

class _MenuAction extends StatelessWidget {
  const _MenuAction({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = color ?? theme.colorScheme.onSurface;
    return Row(
      children: <Widget>[
        Icon(icon, size: 20, color: foreground),
        const SizedBox(width: 12),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(color: foreground),
        ),
      ],
    );
  }
}
