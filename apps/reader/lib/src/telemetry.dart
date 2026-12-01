import 'dart:ui' show Offset;

import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:ink/ink.dart';

/// One pointer event kept for the G0 diagnostic report.
final class PointerLogEntry {
  const PointerLogEntry({
    required this.timestampMs,
    required this.phase,
    required this.kind,
    required this.accepted,
    required this.pressure,
    required this.tilt,
    required this.orientation,
    required this.buttons,
    required this.viewPoint,
    required this.pageIndex,
    this.pdfPoint,
  });

  final int timestampMs;
  final String phase;
  final String kind;
  final bool accepted;
  final double pressure;

  /// Flutter reports a single tilt angle in radians plus its orientation.
  final double tilt;
  final double orientation;
  final int buttons;
  final Offset viewPoint;
  final int pageIndex;
  final PdfPoint? pdfPoint;

  Map<String, Object?> toJson() => <String, Object?>{
    'timestampMs': timestampMs,
    'phase': phase,
    'kind': kind,
    'accepted': accepted,
    'pressure': pressure,
    'tiltRadians': tilt,
    'orientationRadians': orientation,
    'buttons': buttons,
    'viewX': viewPoint.dx,
    'viewY': viewPoint.dy,
    'pageIndex': pageIndex,
    if (pdfPoint != null) 'pdfX': pdfPoint!.x,
    if (pdfPoint != null) 'pdfY': pdfPoint!.y,
  };
}

/// Aggregated frame timings, in microseconds.
final class FrameStats {
  const FrameStats({
    required this.samples,
    this.buildP50Us,
    this.buildP95Us,
    this.rasterP50Us,
    this.rasterP95Us,
    this.totalP50Us,
    this.totalP95Us,
  });

  final int samples;
  final int? buildP50Us;
  final int? buildP95Us;
  final int? rasterP50Us;
  final int? rasterP95Us;
  final int? totalP50Us;
  final int? totalP95Us;

  Map<String, Object?> toJson() => <String, Object?>{
    'samples': samples,
    'buildP50Us': buildP50Us,
    'buildP95Us': buildP95Us,
    'rasterP50Us': rasterP50Us,
    'rasterP95Us': rasterP95Us,
    'totalP50Us': totalP50Us,
    'totalP95Us': totalP95Us,
  };
}

/// In-memory telemetry used by the G0 harness. Nothing here is persisted or
/// uploaded automatically; the diagnostics screen only copies/saves on an
/// explicit user action.
final class TelemetryRecorder extends ChangeNotifier {
  TelemetryRecorder();

  static const int _maxPointerEntries = 200;
  static const int _maxFrameTimings = 600;

  /// Move events are high frequency; keep every Nth move in the recent-event
  /// ring so down/up/cancel events are not evicted by a single long stroke.
  static const int _moveSampleEvery = 8;

  final Stopwatch _uptime = Stopwatch()..start();
  final List<PointerLogEntry> _pointers = <PointerLogEntry>[];
  final List<FrameTiming> _frames = <FrameTiming>[];
  final Map<String, int> _kindCounts = <String, int>{};
  final Map<String, int> _phaseCounts = <String, int>{};
  bool _frameCallbackAttached = false;
  int _pointerEventCount = 0;
  int _moveEventCount = 0;
  int _pressureSamples = 0;
  double _pressureMin = double.infinity;
  double _pressureMax = 0;
  int _tiltSamples = 0;
  int _strokeCount = 0;
  int _sampleCount = 0;
  int _maxSamplesInStroke = 0;
  int _lastStrokeSamples = 0;

  int get uptimeMs => _uptime.elapsedMilliseconds;

  void attachFrameTimings() {
    if (_frameCallbackAttached) return;
    _frameCallbackAttached = true;
    SchedulerBinding.instance.addTimingsCallback(_onFrameTimings);
  }

  void detachFrameTimings() {
    if (!_frameCallbackAttached) return;
    _frameCallbackAttached = false;
    SchedulerBinding.instance.removeTimingsCallback(_onFrameTimings);
  }

  void recordPointer(PointerLogEntry entry) {
    _pointerEventCount++;
    _kindCounts.update(entry.kind, (value) => value + 1, ifAbsent: () => 1);
    _phaseCounts.update(entry.phase, (value) => value + 1, ifAbsent: () => 1);

    // Only move samples represent pen pressure during an active stroke. Down
    // and up events may report zero/near-zero pressure; including them made
    // the first real-device report show a meaningless 0.0427 range.
    if (entry.accepted && entry.phase == 'move') {
      _pressureSamples++;
      if (entry.pressure < _pressureMin) _pressureMin = entry.pressure;
      if (entry.pressure > _pressureMax) _pressureMax = entry.pressure;
      if (entry.tilt != 0 || entry.orientation != 0) _tiltSamples++;
    }

    var record = true;
    if (entry.phase == 'move') {
      _moveEventCount++;
      record = _moveEventCount % _moveSampleEvery == 0;
    }
    if (!record) return;

    _pointers.add(entry);
    if (_pointers.length > _maxPointerEntries) {
      _pointers.removeAt(0);
    }
    notifyListeners();
  }

  void recordStroke(Stroke stroke) {
    _strokeCount++;
    _sampleCount += stroke.samples.length;
    _lastStrokeSamples = stroke.samples.length;
    if (stroke.samples.length > _maxSamplesInStroke) {
      _maxSamplesInStroke = stroke.samples.length;
    }
    notifyListeners();
  }

  void _onFrameTimings(List<FrameTiming> timings) {
    _frames.addAll(timings);
    if (_frames.length > _maxFrameTimings) {
      _frames.removeRange(0, _frames.length - _maxFrameTimings);
    }
    notifyListeners();
  }

  FrameStats frameStats() {
    if (_frames.isEmpty) return const FrameStats(samples: 0);
    final build = <int>[
      for (final frame in _frames) frame.buildDuration.inMicroseconds,
    ];
    final raster = <int>[
      for (final frame in _frames) frame.rasterDuration.inMicroseconds,
    ];
    final total = <int>[
      for (final frame in _frames) frame.totalSpan.inMicroseconds,
    ];
    build.sort();
    raster.sort();
    total.sort();
    return FrameStats(
      samples: _frames.length,
      buildP50Us: _percentile(build, 0.5),
      buildP95Us: _percentile(build, 0.95),
      rasterP50Us: _percentile(raster, 0.5),
      rasterP95Us: _percentile(raster, 0.95),
      totalP50Us: _percentile(total, 0.5),
      totalP95Us: _percentile(total, 0.95),
    );
  }

  Map<String, Object?> pointerStats() {
    return <String, Object?>{
      'entries': _pointerEventCount,
      'recordedEntries': _pointers.length,
      'moveSampleEvery': _moveSampleEvery,
      'byKind': Map<String, int>.unmodifiable(_kindCounts),
      'byPhase': Map<String, int>.unmodifiable(_phaseCounts),
      'pressureSamples': _pressureSamples,
      'pressureMin': _pressureSamples == 0 ? null : _pressureMin,
      'pressureMax': _pressureSamples == 0 ? null : _pressureMax,
      'tiltSamples': _tiltSamples,
    };
  }

  Map<String, Object?> inkStats() => <String, Object?>{
    'strokes': _strokeCount,
    'samples': _sampleCount,
    'lastStrokeSamples': _lastStrokeSamples,
    'maxSamplesInStroke': _maxSamplesInStroke,
  };

  List<PointerLogEntry> get recentPointers =>
      List<PointerLogEntry>.unmodifiable(_pointers);

  int get strokeCount => _strokeCount;

  Map<String, Object?> toJson() => <String, Object?>{
    'uptimeMs': uptimeMs,
    'pointer': pointerStats(),
    'ink': inkStats(),
    'frames': frameStats().toJson(),
    'recentPointers': <Map<String, Object?>>[
      for (final entry in _pointers) entry.toJson(),
    ],
  };

  @override
  void dispose() {
    detachFrameTimings();
    super.dispose();
  }
}

int? _percentile(List<int> sorted, double fraction) {
  if (sorted.isEmpty) return null;
  final index = ((sorted.length - 1) * fraction).round();
  return sorted[index];
}
