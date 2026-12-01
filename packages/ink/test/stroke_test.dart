import 'dart:convert';
import 'dart:io';

import 'package:domain/domain.dart';
import 'package:ink/ink.dart';
import 'package:test/test.dart';

File _contractFile(String relativePath) {
  var directory = Directory.current;
  for (var depth = 0; depth < 6; depth++) {
    final candidate = File(
      '${directory.path}${Platform.pathSeparator}contracts'
      '${Platform.pathSeparator}${relativePath.replaceAll('/', Platform.pathSeparator)}',
    );
    if (candidate.existsSync()) return candidate;
    final parent = directory.parent;
    if (parent.path == directory.path) break;
    directory = parent;
  }
  throw StateError('Could not find contracts/$relativePath');
}

Map<String, Object?> _readContractJson(String relativePath) {
  return jsonDecode(_contractFile(relativePath).readAsStringSync())
      as Map<String, Object?>;
}

Stroke _stroke({List<StrokeSample>? samples, Brush? brush, int pageIndex = 0}) {
  return Stroke(
    strokeId: '4d5e6f70-8a9b-4c0d-9e1f-2a3b4c5d6e7f',
    documentVersionId: '6f0c2f5e-8a4d-4f7b-9d3e-2b1a4c5d6e7f',
    pageIndex: pageIndex,
    brush: brush ?? Brush.pen(),
    samples:
        samples ??
        <StrokeSample>[
          StrokeSample(x: 10, y: 10, pressure: 0.5, relativeMs: 0),
          StrokeSample(x: 20, y: 10, pressure: 0.6, relativeMs: 8),
        ],
  );
}

void main() {
  test('parses and re-serializes the stroke contract example', () {
    final json = _readContractJson('examples/stroke.pen.json');
    final stroke = Stroke.fromJson(json);
    expect(stroke.brush.kind, BrushKind.pen);
    expect(stroke.samples, hasLength(3));
    expect(stroke.toJson(), equals(json));
  });

  test('rejects pressure outside [0, 1]', () {
    final json = _readContractJson(
      'examples/invalid/stroke-pressure-out-of-range.json',
    );
    expect(() => Stroke.fromJson(json), throwsFormatException);
  });

  test('rejects unknown fields and non-monotonic samples', () {
    final json = _readContractJson('examples/stroke.pen.json');
    final withUnknown = <String, Object?>{...json, 'unexpected': true};
    expect(() => Stroke.fromJson(withUnknown), throwsFormatException);

    expect(
      () => _stroke(
        samples: <StrokeSample>[
          StrokeSample(x: 0, y: 0, pressure: 0.5, relativeMs: 10),
          StrokeSample(x: 1, y: 1, pressure: 0.5, relativeMs: 5),
        ],
      ),
      throwsFormatException,
    );
  });

  test('bounds cover all samples', () {
    final stroke = _stroke(
      samples: <StrokeSample>[
        StrokeSample(x: 10, y: 20, pressure: 0.5, relativeMs: 0),
        StrokeSample(x: 30, y: 5, pressure: 0.5, relativeMs: 1),
        StrokeSample(x: -2, y: 40, pressure: 0.5, relativeMs: 2),
      ],
    );
    expect(stroke.bounds.left, -2);
    expect(stroke.bounds.bottom, 5);
    expect(stroke.bounds.right, 30);
    expect(stroke.bounds.top, 40);
  });

  test('hit testing uses stroke segments and brush width', () {
    final stroke = _stroke(
      brush: Brush.pen(widthPt: 2),
      samples: <StrokeSample>[
        StrokeSample(x: 0, y: 100, pressure: 0.5, relativeMs: 0),
        StrokeSample(x: 100, y: 100, pressure: 0.5, relativeMs: 10),
      ],
    );
    expect(stroke.hitTest(const PdfPoint(50, 102), tolerancePt: 3), isTrue);
    expect(stroke.hitTest(const PdfPoint(50, 120), tolerancePt: 3), isFalse);
    expect(stroke.hitTest(const PdfPoint(-10, 100), tolerancePt: 3), isFalse);
  });

  test('highlighter brushes carry alpha and width', () {
    final brush = Brush.highlighter();
    expect(brush.kind, BrushKind.highlighter);
    expect(brush.widthPt, greaterThan(Brush.pen().widthPt));
    expect(brush.opacity, lessThan(1));
    expect(brush.toJson()['colorArgb'], '#80FFEB3B');
  });

  test('newStrokeId produces a valid uuid', () {
    validateEntityId(newStrokeId());
  });
}
