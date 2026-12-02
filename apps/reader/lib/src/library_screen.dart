import 'dart:async';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:reader_pdf/reader_pdf.dart';
import 'package:storage/storage.dart';

import 'diagnostics_screen.dart';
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
      final entries = await repository.listDocuments();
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
      final entries = await repository.listDocuments();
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

  Future<void> _openEntry(LibraryEntry entry) async {
    final repository = _repository;
    if (repository == null) return;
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
          IconButton(
            tooltip: '导入 PDF',
            onPressed: _repository == null || _importing ? null : _importPdf,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      floatingActionButton: _repository == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _importing ? null : _importPdf,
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
                    const Text('导入一个 PDF 开始阅读；阅读位置会自动保存。'),
                  ],
                ),
              ),
            )
          else
            ..._entries.map(
              (entry) => Card(
                child: ListTile(
                  leading: const Icon(Icons.picture_as_pdf_outlined),
                  title: Text(entry.title),
                  subtitle: Text(
                    '${entry.pageCount} 页 · '
                    '读到第 ${entry.lastPageIndex + 1} 页 · '
                    '${_formatDate(entry.updatedAt)}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openEntry(entry),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'M1：导入 PDF 以只读视图打开并恢复阅读位置；'
            '手写仅对内置样本开放，任意 PDF 的原生几何支持在下一阶段。',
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
