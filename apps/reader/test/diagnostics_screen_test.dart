import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfreader/src/diagnostics_screen.dart';
import 'package:pdfreader/src/telemetry.dart';

void main() {
  testWidgets('diagnostics page exposes probe and report actions', (
    tester,
  ) async {
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: DiagnosticsScreen(telemetry: telemetry, autoProbe: false),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('G0 诊断'), findsOneWidget);
    expect(find.text('环境'), findsOneWidget);
    expect(find.text('输入与帧'), findsOneWidget);
    expect(find.text('PDF 探测'), findsOneWidget);
    expect(find.text('打开并渲染内置 PDF'), findsOneWidget);

    // The report actions are below the fold on the default 800x600 test
    // surface; scrolling also verifies the page is usable on small screens.
    await tester.scrollUntilVisible(find.text('复制 JSON'), 300);
    expect(find.text('复制 JSON'), findsOneWidget);
    expect(find.text('保存 JSON'), findsOneWidget);
  });
}
