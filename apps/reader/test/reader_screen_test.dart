import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:domain/domain.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ink/ink.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfreader/src/fixture_manifest.dart';
import 'package:pdfreader/src/ink_controller.dart';
import 'package:pdfreader/src/page_canvas.dart';
import 'package:pdfreader/src/reader_screen.dart';
import 'package:pdfreader/src/sample_loader.dart';
import 'package:pdfreader/src/telemetry.dart';
import 'package:reader_pdf/reader_pdf.dart';

class _FakeHandle implements PdfDocumentHandle {
  _FakeHandle(this.manifest);

  final FixtureManifest manifest;
  var _disposed = false;

  @override
  int get pageCount => manifest.pages.length;

  @override
  PdfPageSize pageSize(int index) {
    final page = manifest.page(index);
    return PdfPageSize(
      widthPt: page.widthPt,
      heightPt: page.heightPt,
      rotation: page.rotation,
    );
  }

  @override
  Future<PdfRenderedPage> renderPage(
    int index, {
    required int pixelWidth,
  }) async {
    if (_disposed) throw StateError('handle disposed');
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawRect(
      const ui.Rect.fromLTWH(0, 0, 10, 10),
      ui.Paint()..color = const ui.Color(0xFF000000),
    );
    final image = await recorder.endRecording().toImage(200, 300);
    return PdfRenderedPage(image: image, pixelSize: const ui.Size(200, 300));
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
  }
}

FixtureManifest _loadManifest() {
  final file = File('assets/fixtures/g0-basic.manifest.json');
  return FixtureManifest.fromJson(jsonDecode(file.readAsStringSync()));
}

void main() {
  testWidgets('reader draws an ink stroke and updates undo state', (
    tester,
  ) async {
    final manifest = _loadManifest();
    final handle = _FakeHandle(manifest);
    final document = sampleDocumentFrom(handle, manifest);
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReaderScreen(
          loadDocument: () async => document,
          telemetry: telemetry,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('G0 样本'), findsOneWidget);
    expect(find.text('1 / 3'), findsOneWidget);
    expect(find.textContaining('595.0 × 842.0 pt'), findsWidgets);

    final canvas = find.byKey(PageCanvas.canvasKey);
    expect(canvas, findsOneWidget);
    final center = tester.getCenter(canvas);
    final gesture = await tester.startGesture(
      center,
      kind: PointerDeviceKind.stylus,
    );
    await gesture.moveBy(const Offset(40, 30));
    await gesture.moveBy(const Offset(20, 10));
    await gesture.up();
    await tester.pump();

    expect(find.text('笔迹 1'), findsOneWidget);
    await tester.tap(find.byTooltip('撤销'));
    await tester.pump();
    expect(find.text('笔迹 0'), findsOneWidget);
    await tester.tap(find.byTooltip('重做'));
    await tester.pump();
    expect(find.text('笔迹 1'), findsOneWidget);
  });

  testWidgets('page navigation switches the sample page', (tester) async {
    final manifest = _loadManifest();
    final handle = _FakeHandle(manifest);
    final document = sampleDocumentFrom(handle, manifest);
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReaderScreen(
          loadDocument: () async => document,
          telemetry: telemetry,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('下一页'));
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.textContaining('842.0 × 595.0 pt'), findsWidgets);
  });

  testWidgets('zoom controls change and reset the page zoom', (tester) async {
    final manifest = _loadManifest();
    final handle = _FakeHandle(manifest);
    final document = sampleDocumentFrom(handle, manifest);
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReaderScreen(
          loadDocument: () async => document,
          telemetry: telemetry,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('zoom-in')));
    await tester.pumpAndSettle();
    expect(find.text('125%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('zoom-out')));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('zoom-in')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('zoom-reset')));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('zoom keeps the page in view and recenters at fit', (
    tester,
  ) async {
    final manifest = _loadManifest();
    final handle = _FakeHandle(manifest);
    final document = sampleDocumentFrom(handle, manifest);
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReaderScreen(
          loadDocument: () async => document,
          telemetry: telemetry,
        ),
      ),
    );
    await tester.pumpAndSettle();

    dynamic pagePainter() =>
        tester
                .widget<CustomPaint>(
                  find.byKey(const ValueKey<String>('page-paint')),
                )
                .painter
            as dynamic;

    // Fit is the minimum zoom: extra blank margins never accumulate.
    await tester.tap(find.byKey(const ValueKey<String>('zoom-out')));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(pagePainter().zoom, 1);

    await tester.tap(find.byKey(const ValueKey<String>('zoom-in')));
    await tester.pumpAndSettle();
    expect(pagePainter().zoom, closeTo(1.25, 0.0001));

    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 850)),
    );
    final canvas = find.byKey(PageCanvas.canvasKey);
    final viewport = tester.getSize(canvas);
    final fit = PageFit.contain(
      viewport: viewport,
      pageSize: const ui.Size(595, 842),
      padding: 12,
    );
    final maxPanX = ((fit.renderedSize.width * 1.25 - viewport.width) / 2)
        .clamp(0.0, double.infinity)
        .toDouble();
    final maxPanY = ((fit.renderedSize.height * 1.25 - viewport.height) / 2)
        .clamp(0.0, double.infinity)
        .toDouble();

    // A huge one-finger drag stops at the page edge instead of escaping
    // the viewport.
    final gesture = await tester.startGesture(
      tester.getCenter(canvas),
      kind: PointerDeviceKind.touch,
    );
    await tester.pump();
    await gesture.moveBy(const Offset(3000, 3000));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
    final panned = pagePainter().pan as Offset;
    expect(panned.dx, closeTo(maxPanX, 0.01));
    expect(panned.dy, closeTo(maxPanY, 0.01));

    // Zooming back to fit recenters the page instead of leaving it off
    // screen.
    await tester.tap(find.byKey(const ValueKey<String>('zoom-out')));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(pagePainter().pan as Offset, Offset.zero);
  });

  testWidgets('pinch gesture zooms with two touch pointers', (tester) async {
    final manifest = _loadManifest();
    final handle = _FakeHandle(manifest);
    final document = sampleDocumentFrom(handle, manifest);
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReaderScreen(
          loadDocument: () async => document,
          telemetry: telemetry,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final canvas = find.byKey(PageCanvas.canvasKey);
    final center = tester.getCenter(canvas);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 850)),
    );
    final first = await tester.startGesture(
      center - const Offset(30, 0),
      pointer: 11,
      kind: PointerDeviceKind.touch,
    );
    final second = await tester.startGesture(
      center + const Offset(30, 0),
      pointer: 12,
      kind: PointerDeviceKind.touch,
    );
    await tester.pump();
    await first.moveBy(const Offset(-40, 0));
    await second.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(find.text('100%'), findsNothing);
    await first.up();
    await second.up();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('zoom-reset')));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
  });

  testWidgets('brush settings separate type, thickness and color', (
    tester,
  ) async {
    final manifest = _loadManifest();
    final handle = _FakeHandle(manifest);
    final document = sampleDocumentFrom(handle, manifest);
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReaderScreen(
          loadDocument: () async => document,
          telemetry: telemetry,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('画笔设置'));
    await tester.pumpAndSettle();

    expect(find.text('画笔种类'), findsOneWidget);
    expect(find.text('粗细'), findsOneWidget);
    expect(find.text('颜色'), findsOneWidget);
    expect(find.text('压力灵敏度'), findsNothing);
    expect(find.text('笔画稳定'), findsNothing);
    expect(find.text('出墨速度'), findsNothing);
    expect(find.text('钢笔'), findsOneWidget);

    await tester.tap(find.text('铅笔'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('蓝色'));
    await tester.pumpAndSettle();
    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, InkController.minPenWidthPt);
    expect(slider.max, InkController.maxPenWidthPt);
    await tester.tap(find.text('完成'));
    await tester.pumpAndSettle();
    expect(find.text('画笔设置'), findsNothing);
  });

  testWidgets('load failure shows an error code and retry', (tester) async {
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: ReaderScreen(
          loadDocument: () async =>
              throw const AppFailure(FailureCode.pdfOpen, 'boom'),
          telemetry: telemetry,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('E_PDF_OPEN'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
  });

  testWidgets('page ink is revealed only when the page image is ready', (
    tester,
  ) async {
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);
    final controller = InkController(
      documentVersionId: '6f0c2f5e-8a4d-4f7b-9d3e-2b1a4c5d6e7f',
      pageCount: 3,
    );
    addTearDown(controller.dispose);
    controller.restore(<int, List<Stroke>>{
      1: <Stroke>[
        Stroke(
          strokeId: '77777777-7777-4777-8777-777777777777',
          documentVersionId: '6f0c2f5e-8a4d-4f7b-9d3e-2b1a4c5d6e7f',
          pageIndex: 1,
          brush: Brush.pen(),
          samples: <StrokeSample>[
            StrokeSample(x: 100, y: 100, pressure: 0.5, relativeMs: 0),
            StrokeSample(x: 180, y: 160, pressure: 0.5, relativeMs: 10),
          ],
        ),
      ],
    });
    controller.setCurrentPage(1);

    final imageCompleter = Completer<ui.Image>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PageCanvas(
            pageIndex: 1,
            pageSize: const ui.Size(595, 842),
            geometry: PageGeometry.standard(width: 595, height: 842),
            loadPageImage: (_) => imageCompleter.future,
            controller: controller,
            telemetry: telemetry,
          ),
        ),
      ),
    );
    await tester.pump();

    dynamic painter() => tester
        .widget<CustomPaint>(find.byKey(const ValueKey<String>('page-paint')))
        .painter;
    expect(painter().showInk, isFalse);
    expect(painter().image, isNull);

    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawRect(
      const ui.Rect.fromLTWH(0, 0, 10, 10),
      ui.Paint()..color = const ui.Color(0xFFFFFFFF),
    );
    final image = await recorder.endRecording().toImage(10, 10);
    imageCompleter.complete(image);
    await tester.pump();
    await tester.pump();

    expect(painter().showInk, isTrue);
    expect(painter().image, isNotNull);
  });
}
