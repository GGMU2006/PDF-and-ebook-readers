import 'geometry.dart';

/// A 2D affine transform:
///
/// ```text
/// x' = a * x + c * y + tx
/// y' = b * x + d * y + ty
/// ```
class Affine2D {
  const Affine2D({
    required this.a,
    required this.b,
    required this.c,
    required this.d,
    required this.tx,
    required this.ty,
  });

  const Affine2D.identity() : a = 1, b = 0, c = 0, d = 1, tx = 0, ty = 0;

  final double a;
  final double b;
  final double c;
  final double d;
  final double tx;
  final double ty;

  PdfPoint transform(PdfPoint point) {
    return PdfPoint(
      a * point.x + c * point.y + tx,
      b * point.x + d * point.y + ty,
    );
  }

  /// Returns a transform that applies this transform first, then [next].
  Affine2D then(Affine2D next) {
    return Affine2D(
      a: next.a * a + next.c * b,
      b: next.b * a + next.d * b,
      c: next.a * c + next.c * d,
      d: next.b * c + next.d * d,
      tx: next.a * tx + next.c * ty + next.tx,
      ty: next.b * tx + next.d * ty + next.ty,
    );
  }

  Affine2D get inverse {
    final determinant = a * d - b * c;
    if (determinant.abs() < 1e-12) {
      throw StateError(
        'Affine transform is not invertible (det=$determinant).',
      );
    }
    final ia = d / determinant;
    final ib = -b / determinant;
    final ic = -c / determinant;
    final id = a / determinant;
    return Affine2D(
      a: ia,
      b: ib,
      c: ic,
      d: id,
      tx: -(ia * tx + ic * ty),
      ty: -(ib * tx + id * ty),
    );
  }

  /// Transforms a rectangle into the axis-aligned bounding box of its corners.
  PdfRect transformRect(PdfRect rect) {
    final points = <PdfPoint>[
      transform(PdfPoint(rect.left, rect.bottom)),
      transform(PdfPoint(rect.right, rect.bottom)),
      transform(PdfPoint(rect.left, rect.top)),
      transform(PdfPoint(rect.right, rect.top)),
    ];
    var minX = points.first.x;
    var maxX = points.first.x;
    var minY = points.first.y;
    var maxY = points.first.y;
    for (final point in points.skip(1)) {
      if (point.x < minX) minX = point.x;
      if (point.x > maxX) maxX = point.x;
      if (point.y < minY) minY = point.y;
      if (point.y > maxY) maxY = point.y;
    }
    return PdfRect.fromLTRB(left: minX, bottom: minY, right: maxX, top: maxY);
  }

  @override
  String toString() => 'Affine2D(a: $a, b: $b, c: $c, d: $d, tx: $tx, ty: $ty)';
}
