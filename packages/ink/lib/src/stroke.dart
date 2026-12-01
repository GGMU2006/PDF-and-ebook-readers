import 'dart:math' as math;

import 'package:domain/domain.dart';

import 'brush.dart';

/// One raw pointer sample in PDF user space.
final class StrokeSample {
  StrokeSample({
    required this.x,
    required this.y,
    required this.pressure,
    required this.relativeMs,
    this.tiltX,
    this.tiltY,
  }) {
    if (!x.isFinite || !y.isFinite) {
      throw FormatException('stroke sample coordinates must be finite');
    }
    if (!pressure.isFinite || pressure < 0 || pressure > 1) {
      throw FormatException('stroke sample pressure must be within [0, 1]');
    }
    if (relativeMs < 0) {
      throw FormatException('stroke sample relativeMs must be >= 0');
    }
    if ((tiltX != null && !tiltX!.isFinite) ||
        (tiltY != null && !tiltY!.isFinite)) {
      throw FormatException('stroke sample tilt must be finite');
    }
  }

  final double x;
  final double y;
  final double pressure;
  final int relativeMs;
  final double? tiltX;
  final double? tiltY;

  PdfPoint get point => PdfPoint(x, y);

  Map<String, Object?> toJson() => <String, Object?>{
    'x': x,
    'y': y,
    'pressure': pressure,
    'relativeMs': relativeMs,
    if (tiltX != null) 'tiltX': tiltX,
    if (tiltY != null) 'tiltY': tiltY,
  };

  static StrokeSample fromJson(Object? value, {required String field}) {
    if (value is! Map) {
      throw FormatException('$field must be an object');
    }
    final json = <String, Object?>{};
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String) {
        throw FormatException('$field has a non-string key');
      }
      json[key] = entry.value;
    }
    const allowed = <String>{
      'x',
      'y',
      'pressure',
      'relativeMs',
      'tiltX',
      'tiltY',
    };
    for (final key in json.keys) {
      if (!allowed.contains(key)) {
        throw FormatException('$field contains unknown field "$key"');
      }
    }
    final x = json['x'];
    final y = json['y'];
    final pressure = json['pressure'];
    final relativeMs = json['relativeMs'];
    if (x is! num || y is! num || pressure is! num || relativeMs is! int) {
      throw FormatException(
        '$field requires numeric x, y, pressure and integer relativeMs',
      );
    }
    return StrokeSample(
      x: x.toDouble(),
      y: y.toDouble(),
      pressure: pressure.toDouble(),
      relativeMs: relativeMs,
      tiltX: _optionalNumber(json['tiltX'], '$field.tiltX'),
      tiltY: _optionalNumber(json['tiltY'], '$field.tiltY'),
    );
  }
}

/// One completed ink stroke.
final class Stroke {
  Stroke({
    required this.strokeId,
    required this.documentVersionId,
    required this.pageIndex,
    required this.brush,
    required List<StrokeSample> samples,
    this.formatVersion = ContractVersions.strokeFormatVersion,
  }) : samples = List<StrokeSample>.unmodifiable(samples) {
    validateEntityId(strokeId, field: 'strokeId');
    validateEntityId(documentVersionId, field: 'documentVersionId');
    if (pageIndex < 0) {
      throw FormatException('pageIndex must be >= 0');
    }
    if (formatVersion != ContractVersions.strokeFormatVersion) {
      throw FormatException(
        'Unsupported strokeFormatVersion $formatVersion '
        '(expected ${ContractVersions.strokeFormatVersion})',
      );
    }
    if (this.samples.length < 2) {
      throw FormatException('a stroke requires at least 2 samples');
    }
    var previousMs = -1;
    for (final sample in this.samples) {
      if (sample.relativeMs < previousMs) {
        throw FormatException('stroke sample relativeMs must not decrease');
      }
      previousMs = sample.relativeMs;
    }
  }

  static const Set<String> _allowedKeys = <String>{
    'formatVersion',
    'strokeId',
    'documentVersionId',
    'pageIndex',
    'brush',
    'samples',
  };

  final int formatVersion;
  final String strokeId;
  final String documentVersionId;
  final int pageIndex;
  final Brush brush;
  final List<StrokeSample> samples;

  PdfRect get bounds {
    var minX = samples.first.x;
    var maxX = samples.first.x;
    var minY = samples.first.y;
    var maxY = samples.first.y;
    for (final sample in samples.skip(1)) {
      if (sample.x < minX) minX = sample.x;
      if (sample.x > maxX) maxX = sample.x;
      if (sample.y < minY) minY = sample.y;
      if (sample.y > maxY) maxY = sample.y;
    }
    return PdfRect.fromLTRB(left: minX, bottom: minY, right: maxX, top: maxY);
  }

  /// True when [point] is close enough to any segment for erase hit testing.
  bool hitTest(PdfPoint point, {double tolerancePt = 3}) {
    if (!tolerancePt.isFinite || tolerancePt < 0) {
      throw ArgumentError.value(tolerancePt, 'tolerancePt', 'must be >= 0');
    }
    final effectiveTolerance = tolerancePt + brush.widthPt / 2;
    if (samples.length == 1) {
      return samples.first.point.distanceTo(point) <= effectiveTolerance;
    }
    for (var index = 0; index < samples.length - 1; index++) {
      final distance = _distanceToSegment(
        point,
        samples[index].point,
        samples[index + 1].point,
      );
      if (distance <= effectiveTolerance) return true;
    }
    return false;
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'formatVersion': formatVersion,
    'strokeId': strokeId,
    'documentVersionId': documentVersionId,
    'pageIndex': pageIndex,
    'brush': brush.toJson(),
    'samples': <Map<String, Object?>>[
      for (final sample in samples) sample.toJson(),
    ],
  };

  static Stroke fromJson(Object? value) {
    if (value is! Map) {
      throw FormatException('stroke must be an object');
    }
    final json = <String, Object?>{};
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String) throw FormatException('stroke has a non-string key');
      json[key] = entry.value;
    }
    for (final key in json.keys) {
      if (!_allowedKeys.contains(key)) {
        throw FormatException('stroke contains unknown field "$key"');
      }
    }
    final formatVersion = json['formatVersion'];
    final pageIndex = json['pageIndex'];
    final samplesValue = json['samples'];
    if (formatVersion is! int || pageIndex is! int || samplesValue is! List) {
      throw FormatException(
        'stroke requires integer formatVersion/pageIndex and a samples array',
      );
    }
    final samples = <StrokeSample>[
      for (var index = 0; index < samplesValue.length; index++)
        StrokeSample.fromJson(samplesValue[index], field: 'samples[$index]'),
    ];
    return Stroke(
      formatVersion: formatVersion,
      strokeId: _string(json['strokeId'], 'strokeId'),
      documentVersionId: _string(
        json['documentVersionId'],
        'documentVersionId',
      ),
      pageIndex: pageIndex,
      brush: Brush.fromJson(json['brush']),
      samples: samples,
    );
  }
}

double _distanceToSegment(PdfPoint point, PdfPoint start, PdfPoint end) {
  final dx = end.x - start.x;
  final dy = end.y - start.y;
  final lengthSquared = dx * dx + dy * dy;
  if (lengthSquared == 0) {
    return point.distanceTo(start);
  }
  final t =
      (((point.x - start.x) * dx + (point.y - start.y) * dy) / lengthSquared)
          .clamp(0.0, 1.0)
          .toDouble();
  final projected = PdfPoint(start.x + dx * t, start.y + dy * t);
  return point.distanceTo(projected);
}

String _string(Object? value, String field) {
  if (value is! String) throw FormatException('$field must be a string');
  return value;
}

double? _optionalNumber(Object? value, String field) {
  if (value == null) return null;
  if (value is! num || !value.isFinite) {
    throw FormatException('$field must be a finite number');
  }
  return value.toDouble();
}

/// Creates a new stroke id; kept here so callers do not need a UUID package.
String newStrokeId() => newEntityId();

/// Convenience for tests and callers that need the default pen width factor.
double pressureWidthFactor(double pressure) {
  final clamped = math.min(1.0, math.max(0.0, pressure));
  return 0.45 + 0.9 * clamped;
}
