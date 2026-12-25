import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:domain/domain.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:ink/ink.dart';
import 'package:material_ui/material_ui.dart';
import 'package:reader_pdf/reader_pdf.dart';

import 'app_theme.dart';
import 'ink_controller.dart';
import 'telemetry.dart';

/// Pointer readout shown at the bottom of the page canvas.
final class PointerReadout {
  const PointerReadout({
    required this.pdfPoint,
    required this.pressure,
    required this.kind,
    required this.strokeCount,
    required this.pageIndex,
  });

  final PdfPoint pdfPoint;
  final double pressure;
  final PointerDeviceKind kind;
  final int strokeCount;
  final int pageIndex;
}

/// Renders one PDF page with an interactive ink layer.
class PageCanvas extends StatefulWidget {
  const PageCanvas({
    super.key,
    required this.pageIndex,
    required this.pageSize,
    required this.geometry,
    required this.loadPageImage,
    required this.controller,
    required this.telemetry,
  });

  static const Key canvasKey = ValueKey<String>('g0-page-canvas');

  final int pageIndex;

  /// Expected display size in points (from the fixture manifest).
  final ui.Size pageSize;
  final PageGeometry geometry;

  /// Loads a page bitmap at approximately [pixelWidth] pixels wide.
  final Future<ui.Image> Function(int pixelWidth) loadPageImage;
  final InkController controller;
  final TelemetryRecorder telemetry;

  @override
  State<PageCanvas> createState() => _PageCanvasState();
}

class _PageCanvasState extends State<PageCanvas> {
  final ValueNotifier<PointerReadout?> _readout =
      ValueNotifier<PointerReadout?>(null);

  ui.Image? _image;
  int? _imagePage;
  int? _requestedPixelWidth;
  bool _loading = false;
  String? _imageError;
  PageFit? _fit;
  Size _viewport = Size.zero;
  Offset _viewportCenter = Offset.zero;
  double _zoom = 1;
  Offset _pan = Offset.zero;
  static const double _minZoom = 1;
  static const double _maxZoom = 5;
  double _zoomAtGestureStart = 1;
  Offset _panAtGestureStart = Offset.zero;
  Offset _focalAtGestureStart = Offset.zero;
  bool _lastPenOnly = true;
  final Stopwatch _sinceOpen = Stopwatch();
  bool _suppressGesture = false;

  int? _activePointer;
  PointerDeviceKind? _activeKind;
  bool _stylusInFlight = false;

  @override
  void initState() {
    super.initState();
    _lastPenOnly = widget.controller.penOnly;
    _sinceOpen.start();
    widget.controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (!mounted) return;
    if (_lastPenOnly == widget.controller.penOnly) return;
    _lastPenOnly = widget.controller.penOnly;
    setState(() {});
  }

  @override
  void didUpdateWidget(PageCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      _lastPenOnly = widget.controller.penOnly;
      widget.controller.addListener(_onControllerChanged);
    }
    if (oldWidget.pageIndex != widget.pageIndex) {
      _activePointer = null;
      _activeKind = null;
      _stylusInFlight = false;
      _image?.dispose();
      _image = null;
      _imagePage = null;
      _requestedPixelWidth = null;
      _imageError = null;
      _loading = false;
      _readout.value = null;
      _zoom = 1;
      _pan = Offset.zero;
      _sinceOpen
        ..reset()
        ..start();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _image?.dispose();
    _readout.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        final PageFit fit;
        try {
          fit = PageFit.contain(
            viewport: viewport,
            pageSize: widget.pageSize,
            padding: 12,
          );
        } on ArgumentError {
          return const Center(child: Text('视口过小'));
        }
        _fit = fit;
        _viewport = viewport;
        _viewportCenter = Offset(viewport.width / 2, viewport.height / 2);
        _zoom = _zoom.clamp(_minZoom, _maxZoom).toDouble();
        _pan = _constrainPan(_pan, fit, viewport, _zoom);
        _maybeRequestImage(fit, context);

        final canvas = Listener(
          key: PageCanvas.canvasKey,
          behavior: HitTestBehavior.opaque,
          onPointerDown: _onPointerDown,
          onPointerMove: _onPointerMove,
          onPointerUp: _onPointerUp,
          onPointerCancel: _onPointerCancel,
          onPointerSignal: _onPointerSignal,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              CustomPaint(
                key: const ValueKey<String>('page-paint'),
                painter: _PagePainter(
                  image: _image,
                  fit: fit,
                  geometry: widget.geometry,
                  controller: widget.controller,
                  pageIndex: widget.pageIndex,
                  zoom: _zoom,
                  pan: _pan,
                  viewportCenter: _viewportCenter,
                  showInk: _image != null && _imagePage == widget.pageIndex,
                ),
              ),
              if (_loading && _image == null)
                const Center(child: CircularProgressIndicator()),
              if (_imageError != null)
                _ErrorOverlay(
                  message: _imageError!,
                  onRetry: () {
                    setState(() {
                      _imageError = null;
                      _requestedPixelWidth = null;
                    });
                  },
                ),
              Positioned(
                left: 12,
                bottom: 12,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: ValueListenableBuilder<PointerReadout?>(
                    valueListenable: _readout,
                    builder: (context, value, child) {
                      if (value == null) return const SizedBox.shrink();
                      final point = value.pdfPoint;
                      return _ReadoutText(
                        text:
                            'PDF ${point.x.toStringAsFixed(1)}, '
                            '${point.y.toStringAsFixed(1)} pt · '
                            'p=${value.pressure.toStringAsFixed(2)} · '
                            '${value.kind.name} · 笔迹 ${value.strokeCount}',
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
        Widget interactive = canvas;
        if (widget.controller.penOnly) {
          interactive = GestureDetector(
            behavior: HitTestBehavior.opaque,
            supportedDevices: const <PointerDeviceKind>{
              PointerDeviceKind.touch,
              PointerDeviceKind.mouse,
            },
            onScaleStart: _onScaleStart,
            onScaleUpdate: _onScaleUpdate,
            onScaleEnd: _onScaleEnd,
            child: canvas,
          );
        }
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            interactive,
            Positioned(
              top: 8,
              right: 8,
              child: _ZoomControls(
                zoom: _zoom,
                onZoomIn: () => _zoomAround(
                  _viewportCenter,
                  (_zoom * 1.25).clamp(_minZoom, _maxZoom).toDouble(),
                ),
                onZoomOut: () => _zoomAround(
                  _viewportCenter,
                  (_zoom / 1.25).clamp(_minZoom, _maxZoom).toDouble(),
                ),
                onReset: () => _zoomAround(_viewportCenter, 1),
              ),
            ),
          ],
        );
      },
    );
  }

  void _maybeRequestImage(PageFit fit, BuildContext context) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final targetWidth = (fit.renderedSize.width * devicePixelRatio * _zoom)
        .round()
        .clamp(1, 4096);
    final needsImage =
        _imageError == null &&
        (_image == null ||
            _imagePage != widget.pageIndex ||
            _requestedPixelWidth == null ||
            (_requestedPixelWidth! - targetWidth).abs() > 64);
    if (!needsImage || _loading) return;
    _loading = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_loadImage(targetWidth));
    });
  }

  Future<void> _loadImage(int pixelWidth) async {
    final pageAtRequest = widget.pageIndex;
    try {
      final image = await widget.loadPageImage(pixelWidth);
      if (!mounted || pageAtRequest != widget.pageIndex) {
        image.dispose();
        return;
      }
      setState(() {
        _image?.dispose();
        _image = image;
        _imagePage = pageAtRequest;
        _requestedPixelWidth = pixelWidth;
        _imageError = null;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _imageError = error is AppFailure
            ? '${error.code.code}: ${error.message}'
            : '$error';
        _loading = false;
        _requestedPixelWidth = null;
      });
    }
  }

  void _onScaleStart(ScaleStartDetails details) {
    // The tap that opens a document can still be delivered to the new
    // route's gesture arena on some Android builds. Ignore that opening
    // gesture so a normal open never changes zoom unexpectedly.
    _suppressGesture = _sinceOpen.elapsedMilliseconds < 800;
    _zoomAtGestureStart = _zoom;
    _panAtGestureStart = _pan;
    _focalAtGestureStart = details.localFocalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (_suppressGesture) return;
    final focal = details.localFocalPoint;
    // Single-finger gestures only pan. ScaleGestureRecognizer's `scale` is
    // not meaningful for a single pointer and can be < 1 for a plain tap;
    // only apply scale once a real pinch has at least two pointers.
    final gestureScale = details.pointerCount >= 2 ? details.scale : 1.0;
    final newZoom = (_zoomAtGestureStart * gestureScale)
        .clamp(_minZoom, _maxZoom)
        .toDouble();
    final baseAtStart =
        _viewportCenter +
        (_focalAtGestureStart - _viewportCenter - _panAtGestureStart) /
            _zoomAtGestureStart;
    setState(() {
      _zoom = newZoom;
      final nextPan =
          focal - _viewportCenter - (baseAtStart - _viewportCenter) * newZoom;
      final fit = _fit;
      _pan = fit == null
          ? nextPan
          : _constrainPan(nextPan, fit, _viewport, newZoom);
    });
  }

  void _onScaleEnd(ScaleEndDetails details) {
    _suppressGesture = false;
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    final factor = event.scrollDelta.dy < 0 ? 1.12 : 1 / 1.12;
    _zoomAround(
      event.localPosition,
      (_zoom * factor).clamp(_minZoom, _maxZoom).toDouble(),
    );
  }

  Offset _viewToBase(Offset viewPoint, {double? zoom, Offset? pan}) {
    final z = zoom ?? _zoom;
    final offset = pan ?? _pan;
    return _viewportCenter + (viewPoint - _viewportCenter - offset) / z;
  }

  bool _insidePage(Offset viewPoint) {
    final fit = _fit;
    return fit != null && fit.containsViewPoint(_viewToBase(viewPoint));
  }

  /// Keep the visible page in the viewport.
  ///
  /// When the zoomed page is smaller than the viewport on an axis it is
  /// centered on that axis. Once it fills the viewport, panning stops with
  /// the page edge at the viewport edge — the same bounded feel as a notes
  /// app, instead of allowing the page to be dragged off screen. This also
  /// means zooming back out naturally returns the page to the center.
  Offset _constrainPan(Offset pan, PageFit fit, Size viewport, double zoom) {
    final pageWidth = fit.renderedSize.width * zoom;
    final pageHeight = fit.renderedSize.height * zoom;
    final maxX = math.max(0.0, (pageWidth - viewport.width) / 2);
    final maxY = math.max(0.0, (pageHeight - viewport.height) / 2);
    return Offset(
      pan.dx.clamp(-maxX, maxX).toDouble(),
      pan.dy.clamp(-maxY, maxY).toDouble(),
    );
  }

  void _zoomAround(Offset focalPoint, double newZoom) {
    final zoom = newZoom.clamp(_minZoom, _maxZoom).toDouble();
    final base = _viewToBase(focalPoint);
    final nextPan =
        focalPoint - _viewportCenter - (base - _viewportCenter) * zoom;
    final fit = _fit;
    setState(() {
      _zoom = zoom;
      _pan = fit == null
          ? nextPan
          : _constrainPan(nextPan, fit, _viewport, zoom);
    });
  }

  void _onPointerDown(PointerDownEvent event) {
    final fit = _fit;
    if (fit == null) return;
    final isStylus =
        event.kind == PointerDeviceKind.stylus ||
        event.kind == PointerDeviceKind.invertedStylus;
    final inside = _insidePage(event.localPosition);
    final pdfPoint = inside ? _toPdf(event.localPosition, fit) : null;
    final rejection = _rejectionReason(event, isStylus);
    _logPointer(
      phase: 'down',
      event: event,
      accepted: rejection == null && inside,
      pdfPoint: pdfPoint,
    );
    if (rejection != null || !inside || pdfPoint == null) return;
    if (_activePointer != null) return;
    if (isStylus) _stylusInFlight = true;

    if (widget.controller.tool == InkTool.eraser) {
      _activePointer = event.pointer;
      _activeKind = event.kind;
      widget.controller.eraseAt(widget.pageIndex, pdfPoint);
      _updateReadout(pdfPoint, event);
      return;
    }

    _activePointer = event.pointer;
    _activeKind = event.kind;
    widget.controller.beginStroke(
      pageIndex: widget.pageIndex,
      point: pdfPoint,
      pressure: event.pressure,
      tiltX: _tiltX(event),
      tiltY: _tiltY(event),
    );
    _updateReadout(pdfPoint, event);
  }

  void _onPointerMove(PointerMoveEvent event) {
    final fit = _fit;
    if (fit == null) return;
    if (event.pointer != _activePointer) return;
    final inside = _insidePage(event.localPosition);
    final pdfPoint = inside ? _toPdf(event.localPosition, fit) : null;
    _logPointer(
      phase: 'move',
      event: event,
      accepted: inside,
      pdfPoint: pdfPoint,
    );
    if (pdfPoint == null) return;
    if (widget.controller.tool == InkTool.eraser) {
      widget.controller.eraseAt(widget.pageIndex, pdfPoint);
    } else if (widget.controller.isDrawing) {
      widget.controller.appendSample(
        point: pdfPoint,
        pressure: event.pressure,
        tiltX: _tiltX(event),
        tiltY: _tiltY(event),
      );
    }
    _updateReadout(pdfPoint, event);
  }

  void _onPointerUp(PointerUpEvent event) {
    _finishPointer(event, cancelled: false);
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _finishPointer(event, cancelled: true);
  }

  void _finishPointer(PointerEvent event, {required bool cancelled}) {
    if (event.pointer != _activePointer) return;
    _logPointer(
      phase: cancelled ? 'cancel' : 'up',
      event: event,
      accepted: true,
      pdfPoint: null,
    );
    if (widget.controller.tool != InkTool.eraser) {
      if (cancelled) {
        widget.controller.cancelStroke();
      } else {
        widget.controller.endStroke();
      }
    }
    if (_activeKind == PointerDeviceKind.stylus ||
        _activeKind == PointerDeviceKind.invertedStylus) {
      _stylusInFlight = false;
    }
    _activePointer = null;
    _activeKind = null;
    _readout.value = null;
  }

  String? _rejectionReason(PointerDownEvent event, bool isStylus) {
    final allowed =
        isStylus ||
        event.kind == PointerDeviceKind.touch ||
        event.kind == PointerDeviceKind.mouse;
    if (!allowed) return 'device';
    if (!isStylus && widget.controller.penOnly) return 'pen-only';
    if (!isStylus && _stylusInFlight) return 'palm';
    return null;
  }

  PdfPoint _toPdf(Offset localPosition, PageFit fit) {
    final base = _viewToBase(localPosition);
    final display = fit.viewToDisplay(base);
    final user = widget.geometry.toUser(PdfPoint(display.dx, display.dy));
    return widget.geometry.clampToPage(user);
  }

  void _updateReadout(PdfPoint point, PointerEvent event) {
    _readout.value = PointerReadout(
      pdfPoint: point,
      pressure: event.pressure,
      kind: event.kind,
      strokeCount: widget.controller.totalStrokes,
      pageIndex: widget.pageIndex,
    );
  }

  void _logPointer({
    required String phase,
    required PointerEvent event,
    required bool accepted,
    required PdfPoint? pdfPoint,
  }) {
    widget.telemetry.recordPointer(
      PointerLogEntry(
        timestampMs: widget.telemetry.uptimeMs,
        phase: phase,
        kind: event.kind.name,
        accepted: accepted,
        pressure: event.pressure,
        tilt: event.tilt,
        orientation: event.orientation,
        buttons: event.buttons,
        viewPoint: event.localPosition,
        pageIndex: widget.pageIndex,
        pdfPoint: pdfPoint,
      ),
    );
  }

  double _tiltX(PointerEvent event) {
    return event.tilt * math.cos(event.orientation);
  }

  double _tiltY(PointerEvent event) {
    return event.tilt * math.sin(event.orientation);
  }
}

class _ReadoutText extends StatelessWidget {
  const _ReadoutText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.inverseSurface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onInverseSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorOverlay extends StatelessWidget {
  const _ErrorOverlay({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  Icons.error_outline,
                  color: Theme.of(context).colorScheme.error,
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text('页面渲染失败', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(onPressed: onRetry, child: const Text('重试')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PagePainter extends CustomPainter {
  _PagePainter({
    required this.image,
    required this.fit,
    required this.geometry,
    required this.controller,
    required this.pageIndex,
    required this.zoom,
    required this.pan,
    required this.viewportCenter,
    required this.showInk,
  }) : super(repaint: controller);

  final ui.Image? image;
  final PageFit fit;
  final PageGeometry geometry;
  final InkController controller;
  final int pageIndex;
  final double zoom;
  final Offset pan;
  final Offset viewportCenter;
  final bool showInk;

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = ReaderPalette.readerCanvas;
    canvas.drawRect(Offset.zero & size, background);
    canvas.clipRect(Offset.zero & size);

    canvas.save();
    canvas.translate(viewportCenter.dx + pan.dx, viewportCenter.dy + pan.dy);
    canvas.scale(zoom);
    canvas.translate(-viewportCenter.dx, -viewportCenter.dy);

    final pageRect = fit.displayRect;
    final shadow = Paint()
      ..color = const Color(0x2B211C17)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawRect(pageRect.shift(const Offset(0, 4)), shadow);

    final pageBackground = Paint()..color = ReaderPalette.readerPage;
    canvas.drawRect(pageRect, pageBackground);
    if (image != null) {
      canvas.drawImageRect(
        image!,
        Rect.fromLTWH(0, 0, image!.width.toDouble(), image!.height.toDouble()),
        pageRect,
        Paint()..filterQuality = FilterQuality.medium,
      );
    }

    // A page switch creates a fresh canvas state. The old page image is gone,
    // so paint the saved/active ink only after the new page image is available;
    // otherwise ink briefly floats over a blank page before the page appears.
    if (showInk) {
      canvas.save();
      canvas.clipRect(pageRect);
      for (final stroke in controller.strokesForPage(pageIndex)) {
        _paintSamples(canvas, stroke.brush, stroke.samples);
      }
      if (controller.activePageIndex == pageIndex) {
        _paintSamples(
          canvas,
          controller.activeBrush ?? Brush.pen(),
          controller.activeSamples,
        );
      }
      canvas.restore();
    }

    canvas.drawRect(
      pageRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x1F211C17),
    );
    canvas.restore();
  }

  void _paintSamples(Canvas canvas, Brush brush, List<StrokeSample> samples) {
    if (samples.isEmpty) return;
    final baseColor = Color(brush.argbColor);
    final alpha = (brush.opacity * ((brush.argbColor >> 24) & 0xFF) / 255)
        .clamp(0.0, 1.0)
        .toDouble();
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = baseColor.withValues(alpha: alpha)
      ..isAntiAlias = true;
    if (samples.length == 1) {
      final point = _viewPoint(samples.single.point);
      paint.style = PaintingStyle.fill;
      canvas.drawCircle(
        point,
        math.max(0.5, brush.widthPt * fit.scale / 2),
        paint,
      );
      return;
    }
    for (var index = 1; index < samples.length; index++) {
      final previous = samples[index - 1];
      final current = samples[index];
      final pressure = (previous.pressure + current.pressure) / 2;
      paint.strokeWidth = math.max(
        0.5,
        brush.widthPt * pressureWidthFactor(pressure) * fit.scale,
      );
      canvas.drawLine(
        _viewPoint(previous.point),
        _viewPoint(current.point),
        paint,
      );
    }
  }

  Offset _viewPoint(PdfPoint userPoint) {
    final display = geometry.toDisplay(userPoint);
    return fit.displayToView(Offset(display.x, display.y));
  }

  @override
  bool shouldRepaint(covariant _PagePainter oldDelegate) {
    return oldDelegate.image != image ||
        oldDelegate.fit.scale != fit.scale ||
        oldDelegate.fit.left != fit.left ||
        oldDelegate.fit.top != fit.top ||
        oldDelegate.zoom != zoom ||
        oldDelegate.pan != pan ||
        oldDelegate.viewportCenter != viewportCenter ||
        oldDelegate.showInk != showInk ||
        oldDelegate.pageIndex != pageIndex;
  }
}

class _ZoomControls extends StatelessWidget {
  const _ZoomControls({
    required this.zoom,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
  });

  final double zoom;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final radius = BorderRadius.circular(18);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.09),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.75),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            IconButton(
              key: const ValueKey<String>('zoom-in'),
              tooltip: '放大',
              onPressed: onZoomIn,
              icon: const Icon(Icons.add_rounded),
            ),
            Text(
              '${(zoom * 100).round()}%',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            IconButton(
              key: const ValueKey<String>('zoom-out'),
              tooltip: '缩小',
              onPressed: onZoomOut,
              icon: const Icon(Icons.remove_rounded),
            ),
            Divider(
              height: 1,
              indent: 10,
              endIndent: 10,
              color: scheme.outlineVariant.withValues(alpha: 0.7),
            ),
            IconButton(
              key: const ValueKey<String>('zoom-reset'),
              tooltip: '适应页面',
              onPressed: onReset,
              icon: const Icon(Icons.fit_screen_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
