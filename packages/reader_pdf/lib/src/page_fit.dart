import 'dart:ui';

/// Scale and offsets that map a PDF page's display size (points) into a
/// viewport (logical pixels) while preserving aspect ratio.
final class PageFit {
  const PageFit._({
    required this.scale,
    required this.left,
    required this.top,
    required this.pageSize,
  });

  /// Fits the whole page inside [viewport] with [padding] on each side.
  factory PageFit.contain({
    required Size viewport,
    required Size pageSize,
    double padding = 16,
  }) {
    if (viewport.width <= 0 ||
        viewport.height <= 0 ||
        pageSize.width <= 0 ||
        pageSize.height <= 0) {
      throw ArgumentError('viewport and pageSize must have positive sizes');
    }
    if (!padding.isFinite || padding < 0) {
      throw ArgumentError.value(padding, 'padding', 'must be >= 0');
    }
    final availableWidth = viewport.width - padding * 2;
    final availableHeight = viewport.height - padding * 2;
    if (availableWidth <= 0 || availableHeight <= 0) {
      throw ArgumentError('viewport is too small for the requested padding');
    }
    final scale =
        (availableWidth / pageSize.width) < (availableHeight / pageSize.height)
        ? availableWidth / pageSize.width
        : availableHeight / pageSize.height;
    final renderedWidth = pageSize.width * scale;
    final renderedHeight = pageSize.height * scale;
    return PageFit._(
      scale: scale,
      left: (viewport.width - renderedWidth) / 2,
      top: (viewport.height - renderedHeight) / 2,
      pageSize: pageSize,
    );
  }

  /// Logical pixels per PDF point.
  final double scale;

  /// Left edge of the rendered page in viewport logical pixels.
  final double left;

  /// Top edge of the rendered page in viewport logical pixels.
  final double top;

  /// Page size in display points (already rotated and UserUnit-scaled).
  final Size pageSize;

  Size get renderedSize =>
      Size(pageSize.width * scale, pageSize.height * scale);

  Rect get displayRect =>
      Rect.fromLTWH(left, top, renderedSize.width, renderedSize.height);

  /// Viewport logical pixels -> display points (top-left origin).
  Offset viewToDisplay(Offset viewPoint) {
    return Offset((viewPoint.dx - left) / scale, (viewPoint.dy - top) / scale);
  }

  /// Display points -> viewport logical pixels.
  Offset displayToView(Offset displayPoint) {
    return Offset(
      displayPoint.dx * scale + left,
      displayPoint.dy * scale + top,
    );
  }

  bool containsViewPoint(Offset viewPoint) {
    return displayRect.contains(viewPoint);
  }
}
