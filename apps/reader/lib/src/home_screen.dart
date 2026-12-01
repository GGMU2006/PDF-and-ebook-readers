import 'package:material_ui/material_ui.dart';

import 'app_info.dart';
import 'diagnostics_screen.dart';
import 'reader_screen.dart';
import 'sample_loader.dart';
import 'telemetry.dart';

/// Home entry point for the M0 G0 harness.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.telemetry, this.startupError});

  final TelemetryRecorder telemetry;
  final Object? startupError;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(appDisplayName), centerTitle: false),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (startupError != null)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'E_PLUGIN_UNAVAILABLE: PDF 引擎初始化失败。\n'
                  '$startupError',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                ),
              ),
            ),
          _HeaderCard(),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('打开内置 PDF 样本'),
              subtitle: const Text('3 页（竖版 / 横版 / 旋转 90°）· 压感手写与坐标核对'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => ReaderScreen(
                      loadDocument: loadSampleDocument,
                      telemetry: telemetry,
                    ),
                  ),
                );
              },
            ),
          ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.monitor_heart_outlined),
              title: const Text('G0 诊断与报告'),
              subtitle: const Text('环境、压感/指针、帧耗时、PDF 探测'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) =>
                        DiagnosticsScreen(telemetry: telemetry),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('M0 范围', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const Text(
                    '本轮只验证 PDF 阅读、压感手写与坐标/诊断链路。'
                    '不导入外部书籍、不持久化笔记、不提供 PDF 导出、'
                    '不包含 EPUB/AI/Windows/浏览器插件。'
                    '笔记与诊断数据都留在本机，AI 未接入。',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(appPhase, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text('版本 $appVersion'),
            const SizedBox(height: 8),
            const Text(
              '在平板上用真实手写笔打开内置样本，完成书写、擦除、撤销，'
              '并在诊断页运行 PDF 探测后复制报告。',
            ),
          ],
        ),
      ),
    );
  }
}
