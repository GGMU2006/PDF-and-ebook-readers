import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:reader_pdf/reader_pdf.dart';

void main() {
  test('contain fits a portrait page inside a landscape viewport', () {
    final fit = PageFit.contain(
      viewport: const Size(1000, 800),
      pageSize: const Size(500, 1000),
      padding: 16,
    );
    expect(fit.scale, closeTo(0.768, 1e-9));
    expect(fit.renderedSize.width, closeTo(384, 1e-9));
    expect(fit.renderedSize.height, closeTo(768, 1e-9));
    expect(fit.left, closeTo(308, 1e-9));
    expect(fit.top, closeTo(16, 1e-9));
  });

  test('view and display coordinates round-trip', () {
    final fit = PageFit.contain(
      viewport: const Size(800, 1000),
      pageSize: const Size(600, 900),
      padding: 20,
    );
    const viewPoint = Offset(321.5, 456.25);
    final display = fit.viewToDisplay(viewPoint);
    final roundTrip = fit.displayToView(display);
    expect(roundTrip.dx, closeTo(viewPoint.dx, 1e-9));
    expect(roundTrip.dy, closeTo(viewPoint.dy, 1e-9));
    expect(fit.containsViewPoint(viewPoint), isTrue);
    expect(fit.containsViewPoint(const Offset(0, 0)), isFalse);
  });

  test('rejects invalid sizes and padding', () {
    expect(
      () =>
          PageFit.contain(viewport: Size.zero, pageSize: const Size(100, 100)),
      throwsArgumentError,
    );
    expect(
      () => PageFit.contain(
        viewport: const Size(100, 100),
        pageSize: const Size(100, 100),
        padding: 60,
      ),
      throwsArgumentError,
    );
  });
}
