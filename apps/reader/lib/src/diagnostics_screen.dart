import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:material_ui/material_ui.dart';

import 'diagnostics_report.dart';
import 'telemetry.dart';

/// G0 evidence collection: environment, pointer/frame telemetry, PDF probe and
/// an explicitly-user-triggered JSON report.
class DiagnosticsScreen extends StatefulWidget {
  const DiagnosticsScreen({
    super.key,
    required this.telemetry,
    this.autoProbe = true,
  });

  final TelemetryRecorder telemetry;

  /// Runs the bundled-PDF probe once when the page opens. Tests disable it.
  final bool autoProbe;

  @override
  State<DiagnosticsScreen> createState() => _DiagnosticsScreenState();
}

class _DiagnosticsScreenState extends State<DiagnosticsScreen> {
  EnvironmentInfo? _environment;
  bool _environmentLoading = true;
  PdfProbeResult? _probe;
  bool _probeRunning = false;
  bool _saving = false;
  String? _savedPath;

  @override
  void initState() {
    super.initState();
    unawaited(_loadEnvironment());
    if (widget.autoProbe) {
      unawaited(_runProbe());
    }
  }

  Future<void> _loadEnvironment() async {
    try {
      final environment = await EnvironmentInfo.collect();
      if (!mounted) return;
      setState(() {
        _environment = environment;
        _environmentLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _environment = EnvironmentInfo(<String, Object?>{'error': '$error'});
        _environmentLoading = false;
      });
    }
  }

  Future<void> _runProbe() async {
    setState(() => _probeRunning = true);
    final result = await runPdfProbe();
    if (!mounted) return;
    setState(() {
      _probe = result;
      _probeRunning = false;
    });
  }

  Future<void> _copyReport() async {
    final json = _reportJson(context);
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    _showSnack('诊断报告已复制到剪贴板');
  }

  Future<void> _saveReport() async {
    setState(() => _saving = true);
    try {
      final path = await saveDiagnosticsReport(_reportJson(context));
      if (!mounted) return;
      setState(() => _savedPath = path);
      _showSnack('已保存：$path');
    } on AppFailure catch (error) {
      if (!mounted) return;
      _showSnack('${error.code.code}: ${error.message}');
    } catch (error) {
      if (!mounted) return;
      _showSnack('E_DIAG_SAVE: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _reportJson(BuildContext context) {
    return encodeDiagnosticsReport(
      buildDiagnosticsReport(
        telemetry: widget.telemetry,
        environment: _environment,
        probe: _probe,
        uiMetrics: _uiMetrics(context),
      ),
    );
  }

  Map<String, Object?> _uiMetrics(BuildContext context) {
    final media = MediaQuery.of(context);
    final view = View.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    return <String, Object?>{
      'screenLogicalWidth': media.size.width,
      'screenLogicalHeight': media.size.height,
      'devicePixelRatio': media.devicePixelRatio,
      'textScale': textScaler.scale(16) / 16,
      'displayRefreshRate': view.display.refreshRate,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('G0 诊断')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          _Section(
            title: '环境',
            child: _environmentLoading
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: LinearProgressIndicator(),
                  )
                : _KvList(values: _environment?.values ?? const {}),
          ),
          _Section(
            title: '输入与帧',
            child: AnimatedBuilder(
              animation: widget.telemetry,
              builder: (context, child) =>
                  _TelemetrySummary(telemetry: widget.telemetry),
            ),
          ),
          _Section(
            title: 'PDF 探测',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FilledButton.icon(
                  onPressed: _probeRunning ? null : _runProbe,
                  icon: _probeRunning
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.science_outlined),
                  label: const Text('打开并渲染内置 PDF'),
                ),
                const SizedBox(height: 8),
                if (_probe == null)
                  const Text('进入本页会自动运行一次；也可手动重新运行。结果只保存在本机；不会联网上传。')
                else
                  _ProbeSummary(result: _probe!),
              ],
            ),
          ),
          _Section(
            title: '报告',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  '报告包含环境、指针统计、帧耗时与 PDF 探测结果；'
                  '不包含正文、密钥或文件路径。仅在你点击时复制/保存。',
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    FilledButton.tonalIcon(
                      onPressed: _copyReport,
                      icon: const Icon(Icons.copy_all_outlined),
                      label: const Text('复制 JSON'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _saving ? null : _saveReport,
                      icon: const Icon(Icons.save_alt_outlined),
                      label: Text(_saving ? '保存中…' : '保存 JSON'),
                    ),
                  ],
                ),
                if (_savedPath != null) ...<Widget>[
                  const SizedBox(height: 8),
                  SelectableText('已保存：$_savedPath'),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _KvList extends StatelessWidget {
  const _KvList({required this.values});

  final Map<String, Object?> values;

  @override
  Widget build(BuildContext context) {
    final entries = values.entries
        .where((entry) => entry.value != null)
        .toList(growable: false);
    if (entries.isEmpty) return const Text('没有可用信息');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text('${entry.key}: ${entry.value}'),
          ),
      ],
    );
  }
}

class _TelemetrySummary extends StatelessWidget {
  const _TelemetrySummary({required this.telemetry});

  final TelemetryRecorder telemetry;

  @override
  Widget build(BuildContext context) {
    final pointer = telemetry.pointerStats();
    final frames = telemetry.frameStats();
    final ink = telemetry.inkStats();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('笔迹数：${ink['strokes']} · 采样点：${ink['samples']}'),
        Text('指针事件：${pointer['entries']} · 倾斜样本：${pointer['tiltSamples']}'),
        Text(
          '压感范围：${pointer['pressureMin'] ?? '—'} – '
          '${pointer['pressureMax'] ?? '—'}',
        ),
        Text(
          '帧耗时 p95：build ${frames.buildP95Us ?? '—'} µs · '
          'raster ${frames.rasterP95Us ?? '—'} µs · '
          'total ${frames.totalP95Us ?? '—'} µs（${frames.samples} 帧）',
        ),
      ],
    );
  }
}

class _ProbeSummary extends StatelessWidget {
  const _ProbeSummary({required this.result});

  final PdfProbeResult result;

  @override
  Widget build(BuildContext context) {
    if (result.error != null) {
      return SelectableText('失败：${result.error}');
    }
    final mismatches = result.pageChecks.where((check) => !check.ok).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          '页数 ${result.pageCount} · 打开 ${result.openMs} ms · '
          '渲染 ${result.renderMs} ms（${result.renderPixelWidth}px 宽）',
        ),
        Text(
          mismatches == 0
              ? '引擎尺寸/旋转与样本清单一致'
              : 'E_GEOMETRY_MISMATCH：$mismatches 页不一致',
        ),
      ],
    );
  }
}
