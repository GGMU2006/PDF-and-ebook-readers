import 'package:domain/domain.dart';

/// Brush families supported by the first implementation.
enum BrushKind {
  pen('pen'),
  highlighter('highlighter');

  const BrushKind(this.wireName);

  final String wireName;

  static BrushKind fromWire(Object? value) {
    final text = value is String ? value : '';
    for (final kind in BrushKind.values) {
      if (kind.wireName == text) return kind;
    }
    throw FormatException('brush.kind must be "pen" or "highlighter"');
  }
}

/// Immutable brush parameters. Width is in PDF points.
final class Brush {
  Brush({
    required this.kind,
    required int argbColor,
    required this.widthPt,
    required this.opacity,
  }) : argbColor = argbColor & 0xFFFFFFFF {
    if (!widthPt.isFinite || widthPt <= 0) {
      throw FormatException('brush.widthPt must be positive and finite');
    }
    if (!opacity.isFinite || opacity < 0 || opacity > 1) {
      throw FormatException('brush.opacity must be within [0, 1]');
    }
  }

  factory Brush.pen({int argbColor = 0xFF1E1E1E, double widthPt = 1.8}) {
    return Brush(
      kind: BrushKind.pen,
      argbColor: argbColor,
      widthPt: widthPt,
      opacity: 1,
    );
  }

  factory Brush.highlighter({int argbColor = 0x80FFEB3B, double widthPt = 12}) {
    return Brush(
      kind: BrushKind.highlighter,
      argbColor: argbColor,
      widthPt: widthPt,
      opacity: 0.35,
    );
  }

  final BrushKind kind;
  final int argbColor;
  final double widthPt;
  final double opacity;

  static const Set<String> _allowedKeys = <String>{
    'kind',
    'colorArgb',
    'widthPt',
    'opacity',
  };

  Map<String, Object?> toJson() => <String, Object?>{
    'kind': kind.wireName,
    'colorArgb': argbToHex(argbColor),
    'widthPt': widthPt,
    'opacity': opacity,
  };

  static Brush fromJson(Object? value) {
    if (value is! Map) {
      throw FormatException('brush must be an object');
    }
    final json = <String, Object?>{};
    for (final entry in value.entries) {
      final key = entry.key;
      if (key is! String) throw FormatException('brush has a non-string key');
      json[key] = entry.value;
    }
    for (final key in json.keys) {
      if (!_allowedKeys.contains(key)) {
        throw FormatException('brush contains unknown field "$key"');
      }
    }
    final width = json['widthPt'];
    final opacity = json['opacity'];
    if (width is! num || opacity is! num) {
      throw FormatException('brush.widthPt and brush.opacity must be numbers');
    }
    return Brush(
      kind: BrushKind.fromWire(json['kind']),
      argbColor: parseArgbHex(json['colorArgb'], field: 'brush.colorArgb'),
      widthPt: width.toDouble(),
      opacity: opacity.toDouble(),
    );
  }
}
