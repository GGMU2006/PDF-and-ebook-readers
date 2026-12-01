import 'dart:math' as math;

import 'affine.dart';

/// A point in PDF user space (y grows upwards).
class PdfPoint {
  const PdfPoint(this.x, this.y);

  final double x;
  final double y;

  bool get isFinite => x.isFinite && y.isFinite;

  PdfPoint operator +(PdfPoint other) => PdfPoint(x + other.x, y + other.y);

  PdfPoint operator -(PdfPoint other) => PdfPoint(x - other.x, y - other.y);

  PdfPoint scaled(double factor) => PdfPoint(x * factor, y * factor);

  double distanceTo(PdfPoint other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return math.sqrt(dx * dx + dy * dy);
  }

  Map<String, Object?> toJson() => <String, Object?>{'x': x, 'y': y};

  static PdfPoint fromJson(Object? value, {String field = 'point'}) {
    if (value is! Map<String, Object?>) {
      throw FormatException('$field must be an object');
    }
    final x = value['x'];
    final y = value['y'];
    if (x is! num || y is! num) {
      throw FormatException('$field.x/y must be numbers');
    }
    final point = PdfPoint(x.toDouble(), y.toDouble());
    if (!point.isFinite) {
      throw FormatException('$field coordinates must be finite');
    }
    return point;
  }

  @override
  bool operator ==(Object other) =>
      other is PdfPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => 'PdfPoint($x, $y)';
}

/// Width and height in display points (or PDF user units).
class PdfSize {
  const PdfSize(this.width, this.height);

  final double width;
  final double height;

  @override
  String toString() => 'PdfSize($width, $height)';
}

/// An axis-aligned rectangle in PDF user space (y-up).
class PdfRect {
  factory PdfRect.fromLTRB({
    required double left,
    required double bottom,
    required double right,
    required double top,
  }) {
    if (!left.isFinite ||
        !bottom.isFinite ||
        !right.isFinite ||
        !top.isFinite) {
      throw FormatException('PdfRect coordinates must be finite');
    }
    if (right < left || top < bottom) {
      throw FormatException(
        'PdfRect requires right >= left and top >= bottom '
        '(got left=$left, bottom=$bottom, right=$right, top=$top)',
      );
    }
    return PdfRect._(left, bottom, right, top);
  }

  const PdfRect._(this.left, this.bottom, this.right, this.top);

  final double left;
  final double bottom;
  final double right;
  final double top;

  double get width => right - left;
  double get height => top - bottom;

  PdfPoint get bottomLeft => PdfPoint(left, bottom);
  PdfPoint get topRight => PdfPoint(right, top);

  bool contains(PdfPoint point, {double epsilon = 0}) {
    return point.x >= left - epsilon &&
        point.x <= right + epsilon &&
        point.y >= bottom - epsilon &&
        point.y <= top + epsilon;
  }

  PdfPoint clamp(PdfPoint point) {
    return PdfPoint(
      point.x.clamp(left, right).toDouble(),
      point.y.clamp(bottom, top).toDouble(),
    );
  }

  List<double> toJson() => <double>[left, bottom, right, top];

  static PdfRect fromJson(Object? value, {String field = 'rect'}) {
    if (value is! List || value.length != 4) {
      throw FormatException('$field must be a 4-element array');
    }
    final numbers = value
        .map((entry) {
          if (entry is! num) {
            throw FormatException('$field entries must be numbers');
          }
          return entry.toDouble();
        })
        .toList(growable: false);
    return PdfRect.fromLTRB(
      left: numbers[0],
      bottom: numbers[1],
      right: numbers[2],
      top: numbers[3],
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PdfRect &&
      other.left == left &&
      other.bottom == bottom &&
      other.right == right &&
      other.top == top;

  @override
  int get hashCode => Object.hash(left, bottom, right, top);

  @override
  String toString() => 'PdfRect($left, $bottom, $right, $top)';
}

/// A quadrilateral in PDF user space, used for per-line text quads.
class PdfQuad {
  factory PdfQuad(List<PdfPoint> points) {
    if (points.length != 4) {
      throw FormatException('PdfQuad requires exactly 4 points');
    }
    return PdfQuad._(points[0], points[1], points[2], points[3]);
  }

  const PdfQuad._(this.p0, this.p1, this.p2, this.p3);

  final PdfPoint p0;
  final PdfPoint p1;
  final PdfPoint p2;
  final PdfPoint p3;

  List<PdfPoint> get points => <PdfPoint>[p0, p1, p2, p3];

  PdfRect get bounds {
    final xs = <double>[p0.x, p1.x, p2.x, p3.x];
    final ys = <double>[p0.y, p1.y, p2.y, p3.y];
    return PdfRect.fromLTRB(
      left: xs.reduce(math.min),
      bottom: ys.reduce(math.min),
      right: xs.reduce(math.max),
      top: ys.reduce(math.max),
    );
  }

  List<Map<String, Object?>> toJson() => <Map<String, Object?>>[
    for (final point in points) point.toJson(),
  ];

  static PdfQuad fromJson(Object? value, {String field = 'quad'}) {
    if (value is! List || value.length != 4) {
      throw FormatException('$field must be a 4-element array');
    }
    return PdfQuad(<PdfPoint>[
      for (var index = 0; index < 4; index++)
        PdfPoint.fromJson(value[index], field: '$field[$index]'),
    ]);
  }
}

/// PDF page rotation (`/Rotate`), clockwise.
enum PageRotation {
  none(0),
  clockwise90(90),
  clockwise180(180),
  clockwise270(270);

  const PageRotation(this.degrees);

  final int degrees;

  static PageRotation fromDegrees(int degrees) {
    return switch (degrees) {
      0 => PageRotation.none,
      90 => PageRotation.clockwise90,
      180 => PageRotation.clockwise180,
      270 => PageRotation.clockwise270,
      _ => throw FormatException(
        'Page rotation must be 0, 90, 180 or 270 (got $degrees)',
      ),
    };
  }
}

/// Geometry needed to map between PDF user space and display space.
///
/// Persisted coordinates are always PDF user space. Display space has its
/// origin at the top-left corner of the visible CropBox, x to the right and y
/// downwards, in points.
class PageGeometry {
  factory PageGeometry({
    required PdfRect mediaBox,
    required PdfRect cropBox,
    PageRotation rotation = PageRotation.none,
    double userUnit = 1,
  }) {
    if (!userUnit.isFinite || userUnit <= 0) {
      throw FormatException('userUnit must be a positive finite number');
    }
    if (cropBox.width <= 0 || cropBox.height <= 0) {
      throw FormatException('cropBox must have a positive size');
    }
    return PageGeometry._(mediaBox, cropBox, rotation, userUnit);
  }

  const PageGeometry._(
    this.mediaBox,
    this.cropBox,
    this.rotation,
    this.userUnit,
  );

  factory PageGeometry.standard({
    required double width,
    required double height,
  }) {
    final box = PdfRect.fromLTRB(left: 0, bottom: 0, right: width, top: height);
    return PageGeometry(mediaBox: box, cropBox: box);
  }

  final PdfRect mediaBox;
  final PdfRect cropBox;
  final PageRotation rotation;
  final double userUnit;

  /// Visible page size in display points, after rotation and UserUnit scaling.
  PdfSize get displaySize {
    final width = cropBox.width * userUnit;
    final height = cropBox.height * userUnit;
    return switch (rotation) {
      PageRotation.none || PageRotation.clockwise180 => PdfSize(width, height),
      PageRotation.clockwise90 ||
      PageRotation.clockwise270 => PdfSize(height, width),
    };
  }

  /// PDF user space -> display space.
  Affine2D get userToDisplay {
    final unit = userUnit;
    final width = cropBox.width * unit;
    final height = cropBox.height * unit;
    return switch (rotation) {
      PageRotation.none => Affine2D(
        a: unit,
        b: 0,
        c: 0,
        d: -unit,
        tx: -unit * cropBox.left,
        ty: unit * cropBox.bottom + height,
      ),
      PageRotation.clockwise90 => Affine2D(
        a: 0,
        b: unit,
        c: unit,
        d: 0,
        tx: -unit * cropBox.bottom,
        ty: -unit * cropBox.left,
      ),
      PageRotation.clockwise180 => Affine2D(
        a: -unit,
        b: 0,
        c: 0,
        d: unit,
        tx: unit * cropBox.left + width,
        ty: -unit * cropBox.bottom,
      ),
      PageRotation.clockwise270 => Affine2D(
        a: 0,
        b: -unit,
        c: -unit,
        d: 0,
        tx: unit * cropBox.bottom + height,
        ty: unit * cropBox.left + width,
      ),
    };
  }

  /// Display space -> PDF user space.
  Affine2D get displayToUser => userToDisplay.inverse;

  PdfPoint toDisplay(PdfPoint userPoint) => userToDisplay.transform(userPoint);

  PdfPoint toUser(PdfPoint displayPoint) =>
      displayToUser.transform(displayPoint);

  /// Clamps a user-space point to the visible CropBox.
  PdfPoint clampToPage(PdfPoint userPoint) => cropBox.clamp(userPoint);
}
