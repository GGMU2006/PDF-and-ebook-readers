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

import 'diagnostics_screen.dart';
import 'epub_reader_screen.dart';
import 'imported_reader_screen.dart';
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
                child: ListTile(
                  leading: Icon(Icons.backup_outlined),
                  title: Text('备份书库'),
                ),
              ),
              PopupMenuItem<String>(
                value: 'restore',
                child: ListTile(
                  leading: Icon(Icons.restore_outlined),
                  title: Text('恢复备份'),
                ),
              ),
            ],
          ),
          IconButton(
            tooltip: '导入 EPUB',
            onPressed: _repository == null || _importing || _busy
                ? null
                : _importEpub,
            icon: const Icon(Icons.auto_stories_outlined),
          ),
          IconButton(
            tooltip: '导入 PDF',
            onPressed: _repository == null || _importing || _busy
                ? null
                : _importPdf,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      floatingActionButton: _repository == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _importing || _busy ? null : _importPdf,
              icon: _importing
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.file_open_outlined),
              label: Text(_importing ? '导入中…' : '导入 PDF'),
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
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: <Widget>[
          if (widget.startupError != null)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'E_PLUGIN_UNAVAILABLE: PDF 引擎初始化失败。\n'
                  '${widget.startupError}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('内置 G0 PDF 样本'),
              subtitle: const Text('3 页（竖版 / 横版 / 旋转 90°）· 手写、橡皮、撤销与坐标诊断'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _openSample,
            ),
          ),
          const SizedBox(height: 8),
          if (_entries.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: <Widget>[
                    Icon(
                      Icons.library_books_outlined,
                      size: 40,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '书库还是空的',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    const Text('导入一个 PDF 或 EPUB 开始阅读；阅读位置会自动保存。'),
                  ],
                ),
              ),
            )
          else
            ..._entries.map(
              (entry) => Card(
                child: ListTile(
                  leading: Icon(
                    entry.isEpub
                        ? Icons.auto_stories_outlined
                        : Icons.picture_as_pdf_outlined,
                  ),
                  title: Text(entry.title),
                  subtitle: Text(
                    entry.isEpub
                        ? 'EPUB · 已读 ${(entry.epubFraction.clamp(0.0, 1.0) * 100).round()}% · '
                              '${_formatDate(entry.updatedAt)}'
                        : '${entry.pageCount} 页 · '
                              '读到第 ${entry.lastPageIndex + 1} 页 · '
                              '${_formatDate(entry.updatedAt)}',
                  ),
                  trailing: PopupMenuButton<String>(
                    tooltip: '文档操作',
                    onSelected: (value) {
                      if (value == 'delete') {
                        unawaited(_deleteEntry(entry));
                      }
                    },
                    itemBuilder: (context) => const <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(Icons.delete_outline),
                          title: Text('删除'),
                        ),
                      ),
                    ],
                  ),
                  onTap: () => _openEntry(entry),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            '支持 PDF 与无加密 EPUB：PDF 手写笔迹按页持久化，EPUB 阅读位置用 CFI 保存；'
            '书库可备份/恢复，删除文档会同时清理私有副本。',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime value) {
    final local = value.toLocal();
    String two(int number) => number.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)}';
  }
}
