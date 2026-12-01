import 'package:flutter_test/flutter_test.dart';
import 'package:pdfreader/src/app.dart';
import 'package:pdfreader/src/telemetry.dart';
import 'package:storage/storage.dart';

import 'fake_library_repository.dart';

void main() {
  testWidgets('library exposes sample, import and diagnostics entry points', (
    tester,
  ) async {
    final telemetry = TelemetryRecorder();
    final repository = FakeLibraryRepository();
    addTearDown(telemetry.dispose);
    await tester.pumpWidget(
      ReaderApp(
        telemetry: telemetry,
        libraryRepositoryFactory: () async => repository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('书库'), findsOneWidget);
    expect(find.text('内置 G0 PDF 样本'), findsOneWidget);
    expect(find.text('导入 PDF'), findsOneWidget);
    expect(find.byTooltip('G0 诊断与报告'), findsOneWidget);
    expect(find.text('书库还是空的'), findsOneWidget);
  });

  testWidgets('library lists an imported document with reading position', (
    tester,
  ) async {
    final telemetry = TelemetryRecorder();
    final repository = FakeLibraryRepository(
      entries: <LibraryEntry>[
        testEntry(title: 'Linear Algebra', pageCount: 42, lastPageIndex: 6),
      ],
    );
    addTearDown(telemetry.dispose);
    await tester.pumpWidget(
      ReaderApp(
        telemetry: telemetry,
        libraryRepositoryFactory: () async => repository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Linear Algebra'), findsOneWidget);
    expect(find.textContaining('42 页'), findsOneWidget);
    expect(find.textContaining('读到第 7 页'), findsOneWidget);
  });

  testWidgets('startup error is shown without crashing', (tester) async {
    final telemetry = TelemetryRecorder();
    final repository = FakeLibraryRepository();
    addTearDown(telemetry.dispose);
    await tester.pumpWidget(
      ReaderApp(
        telemetry: telemetry,
        libraryRepositoryFactory: () async => repository,
        startupError: StateError('engine unavailable'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('E_PLUGIN_UNAVAILABLE'), findsOneWidget);
  });
}
