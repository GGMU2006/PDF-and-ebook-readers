import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('PdfRect', () {
    test('stores LTRB and derives size', () {
      final rect = PdfRect.fromLTRB(left: 10, bottom: 20, right: 110, top: 220);
      expect(rect.width, 100);
      expect(rect.height, 200);
      expect(rect.toJson(), <double>[10, 20, 110, 220]);
    });

    test('rejects inverted rectangles', () {
      expect(
        () => PdfRect.fromLTRB(left: 10, bottom: 20, right: 5, top: 220),
        throwsFormatException,
      );
    });

    test('clamps points into the rectangle', () {
      final rect = PdfRect.fromLTRB(left: 0, bottom: 0, right: 10, top: 20);
      expect(rect.clamp(const PdfPoint(-5, 25)), const PdfPoint(0, 20));
      expect(rect.contains(const PdfPoint(10, 20)), isTrue);
      expect(rect.contains(const PdfPoint(10.1, 20)), isFalse);
    });
  });

  group('Affine2D', () {
    test('applies transform composition in order', () {
      const translate = Affine2D(a: 1, b: 0, c: 0, d: 1, tx: 10, ty: 20);
      const scale = Affine2D(a: 2, b: 0, c: 0, d: 3, tx: 0, ty: 0);
      final combined = translate.then(scale);
      expect(combined.transform(const PdfPoint(1, 1)), const PdfPoint(22, 63));
    });

    test('inverse round-trips points', () {
      const transform = Affine2D(a: 0, b: 1.5, c: -1.5, d: 0, tx: 12, ty: -7);
      final inverse = transform.inverse;
      final point = const PdfPoint(31.5, 99.25);
      final roundTrip = inverse.transform(transform.transform(point));
      expect(roundTrip.x, closeTo(point.x, 1e-9));
      expect(roundTrip.y, closeTo(point.y, 1e-9));
    });

    test('rejects singular matrices', () {
      const singular = Affine2D(a: 1, b: 2, c: 2, d: 4, tx: 0, ty: 0);
      expect(() => singular.inverse, throwsStateError);
    });
  });

  group('PageGeometry', () {
    final portrait = PageGeometry.standard(width: 595, height: 842);

    test('portrait display size and corner mapping', () {
      expect(portrait.displaySize.width, 595);
      expect(portrait.displaySize.height, 842);
      expect(portrait.toDisplay(const PdfPoint(0, 0)), const PdfPoint(0, 842));
      expect(portrait.toDisplay(const PdfPoint(0, 842)), const PdfPoint(0, 0));
      expect(
        portrait.toDisplay(const PdfPoint(595, 842)),
        const PdfPoint(595, 0),
      );
    });

    test('clockwise 90 rotates dimensions and corners', () {
      final geometry = PageGeometry(
        mediaBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 595, top: 842),
        cropBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 595, top: 842),
        rotation: PageRotation.clockwise90,
      );
      expect(geometry.displaySize.width, 842);
      expect(geometry.displaySize.height, 595);
      expect(geometry.toDisplay(const PdfPoint(0, 0)), const PdfPoint(0, 0));
      expect(
        geometry.toDisplay(const PdfPoint(0, 842)),
        const PdfPoint(842, 0),
      );
      expect(
        geometry.toDisplay(const PdfPoint(595, 0)),
        const PdfPoint(0, 595),
      );
      expect(
        geometry.toDisplay(const PdfPoint(595, 842)),
        const PdfPoint(842, 595),
      );
    });

    test('clockwise 180 flips both axes', () {
      final geometry = PageGeometry(
        mediaBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 595, top: 842),
        cropBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 595, top: 842),
        rotation: PageRotation.clockwise180,
      );
      expect(geometry.toDisplay(const PdfPoint(0, 0)), const PdfPoint(595, 0));
      expect(
        geometry.toDisplay(const PdfPoint(595, 842)),
        const PdfPoint(0, 842),
      );
      expect(geometry.toDisplay(const PdfPoint(595, 0)), const PdfPoint(0, 0));
    });

    test('clockwise 270 rotates dimensions and corners', () {
      final geometry = PageGeometry(
        mediaBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 595, top: 842),
        cropBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 595, top: 842),
        rotation: PageRotation.clockwise270,
      );
      expect(geometry.displaySize.width, 842);
      expect(geometry.displaySize.height, 595);
      expect(
        geometry.toDisplay(const PdfPoint(0, 0)),
        const PdfPoint(842, 595),
      );
      expect(
        geometry.toDisplay(const PdfPoint(0, 842)),
        const PdfPoint(0, 595),
      );
      expect(
        geometry.toDisplay(const PdfPoint(595, 0)),
        const PdfPoint(842, 0),
      );
      expect(
        geometry.toDisplay(const PdfPoint(595, 842)),
        const PdfPoint(0, 0),
      );
    });

    test('CropBox offset is removed from display coordinates', () {
      final geometry = PageGeometry(
        mediaBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 800, top: 1000),
        cropBox: PdfRect.fromLTRB(left: 100, bottom: 50, right: 700, top: 900),
      );
      expect(geometry.displaySize.width, 600);
      expect(geometry.displaySize.height, 850);
      expect(
        geometry.toDisplay(const PdfPoint(100, 50)),
        const PdfPoint(0, 850),
      );
      expect(
        geometry.toDisplay(const PdfPoint(700, 900)),
        const PdfPoint(600, 0),
      );
    });

    test('UserUnit scales display coordinates', () {
      final geometry = PageGeometry(
        mediaBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 300, top: 400),
        cropBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 300, top: 400),
        userUnit: 2,
      );
      expect(geometry.displaySize.width, 600);
      expect(geometry.displaySize.height, 800);
      expect(
        geometry.toDisplay(const PdfPoint(300, 400)),
        const PdfPoint(600, 0),
      );
    });

    test('display -> user round-trips for every rotation', () {
      for (final rotation in PageRotation.values) {
        final geometry = PageGeometry(
          mediaBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 595, top: 842),
          cropBox: PdfRect.fromLTRB(left: 20, bottom: 30, right: 575, top: 812),
          rotation: rotation,
          userUnit: 1.25,
        );
        final size = geometry.displaySize;
        final samples = <PdfPoint>[
          const PdfPoint(20, 30),
          const PdfPoint(575, 812),
          PdfPoint(size.width / 2, size.height / 2),
          PdfPoint(size.width * 0.13, size.height * 0.91),
        ];
        for (final displayPoint in samples) {
          final userPoint = geometry.toUser(displayPoint);
          final roundTrip = geometry.toDisplay(userPoint);
          expect(roundTrip.x, closeTo(displayPoint.x, 1e-9));
          expect(roundTrip.y, closeTo(displayPoint.y, 1e-9));
        }
      }
    });

    test('clamps points into CropBox', () {
      final geometry = PageGeometry(
        mediaBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 800, top: 1000),
        cropBox: PdfRect.fromLTRB(left: 100, bottom: 50, right: 700, top: 900),
      );
      expect(
        geometry.clampToPage(const PdfPoint(-10, 1000)),
        const PdfPoint(100, 900),
      );
    });

    test('rejects invalid userUnit', () {
      expect(
        () => PageGeometry(
          mediaBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 10, top: 10),
          cropBox: PdfRect.fromLTRB(left: 0, bottom: 0, right: 10, top: 10),
          userUnit: 0,
        ),
        throwsFormatException,
      );
    });
  });
}
