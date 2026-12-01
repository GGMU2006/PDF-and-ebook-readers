import 'package:flutter_test/flutter_test.dart';
import 'package:pdfreader/src/app.dart';
import 'package:pdfreader/src/app_info.dart';
import 'package:pdfreader/src/telemetry.dart';

void main() {
  testWidgets('home screen exposes the sample and diagnostics entry points', (
    tester,
  ) async {
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);
    await tester.pumpWidget(ReaderApp(telemetry: telemetry));
    await tester.pump();

    expect(find.text('PDF Reader'), findsOneWidget);
    expect(find.text('打开内置 PDF 样本'), findsOneWidget);
    expect(find.text('G0 诊断与报告'), findsOneWidget);
    expect(find.textContaining('M0 · G0 harness'), findsOneWidget);
    expect(find.textContaining(appVersion), findsOneWidget);
  });

  testWidgets('startup error is shown without crashing', (tester) async {
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);
    await tester.pumpWidget(
      ReaderApp(
        telemetry: telemetry,
        startupError: StateError('engine unavailable'),
      ),
    );
    await tester.pump();
    expect(find.textContaining('E_PLUGIN_UNAVAILABLE'), findsOneWidget);
  });
}
