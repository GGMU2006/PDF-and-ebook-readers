import 'dart:collection';

import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:ink/ink.dart';

/// Tools exposed by the M0 reader toolbar.
enum InkTool { pen, highlighter, eraser }

/// Pen types are still persisted as ordinary pen strokes (color/width/opacity
/// are already part of the stroke contract), so no stroke-format migration is
/// needed for adding new visual brush options.
enum InkPenType { fountain, pencil, ballpoint, marker }

extension InkPenTypeInfo on InkPenType {
  String get label => switch (this) {
    InkPenType.fountain => '钢笔',
    InkPenType.pencil => '铅笔',
    InkPenType.ballpoint => '圆珠笔',
    InkPenType.marker => '马克笔',
  };

  double get opacity => switch (this) {
    InkPenType.fountain => 1,
    InkPenType.pencil => 0.65,
    InkPenType.ballpoint => 1,
    InkPenType.marker => 0.88,
  };
}

/// Per-page ink state, undo/redo commands and the active stroke preview.
///
/// Coordinates are always PDF user space; the widget layer converts from
/// viewport pixels before calling this controller.
final class InkController extends ChangeNotifier {
  InkController({
    required this.documentVersionId,
    required this.pageCount,
    this.onStrokeCommitted,
    this.onStrokesChanged,
  }) {
    if (pageCount <= 0) {
      throw ArgumentError.value(pageCount, 'pageCount', 'must be > 0');
    }
    validateEntityId(documentVersionId, field: 'documentVersionId');
  }

  final String documentVersionId;
  final int pageCount;
  final void Function(Stroke stroke)? onStrokeCommitted;

  /// Called after any persistent change (add/erase/clear/undo/redo).
  /// Loading restored strokes must not call this.
  final void Function(int pageIndex, List<Stroke> strokes)? onStrokesChanged;

  static const int _maxUndoDepth = 200;

  final Map<int, List<Stroke>> _strokesByPage = <int, List<Stroke>>{};
  final List<_Edit> _undoStack = <_Edit>[];
  final List<_Edit> _redoStack = <_Edit>[];
  final List<StrokeSample> _activeSamples = <StrokeSample>[];
  final Stopwatch _activeClock = Stopwatch();

  InkTool _tool = InkTool.pen;
  InkPenType _penType = InkPenType.fountain;
  int _penColor = 0xFF1E1E1E;
  double _penWidthPt = 1.8;
  int _highlighterColor = 0xFFFFEB3B;
  double _highlighterWidthPt = 12;
  bool _penOnly = true;
  int _currentPage = 0;
  int? _activePage;
  Brush? _activeBrush;

  static const double minPenWidthPt = 0.5;
  static const double maxPenWidthPt = 12;
  static const double minHighlighterWidthPt = 4;
  static const double maxHighlighterWidthPt = 24;

  InkTool get tool => _tool;

  InkPenType get penType => _penType;

  int get penColor => _penColor;

  double get penWidthPt => _penWidthPt;

  int get highlighterColor => _highlighterColor;

  double get highlighterWidthPt => _highlighterWidthPt;

  Brush get penBrush => Brush(
    kind: BrushKind.pen,
    argbColor: _penColor,
    widthPt: _penWidthPt,
    opacity: _penType.opacity,
  );

  Brush get highlighterBrush => Brush(
    kind: BrushKind.highlighter,
    argbColor: (_highlighterColor & 0xFFFFFF) | 0x80000000,
    widthPt: _highlighterWidthPt,
    opacity: 0.35,
  );

  bool get penOnly => _penOnly;

  int get currentPage => _currentPage;

  bool get canUndo => _undoStack.isNotEmpty;

  bool get canRedo => _redoStack.isNotEmpty;

  bool get isDrawing => _activePage != null;

  int? get activePageIndex => _activePage;

  Brush? get activeBrush => _activeBrush;

  UnmodifiableListView<StrokeSample> get activeSamples =>
      UnmodifiableListView<StrokeSample>(_activeSamples);

  int get totalStrokes =>
      _strokesByPage.values.fold(0, (sum, strokes) => sum + strokes.length);

  List<Stroke> strokesForPage(int pageIndex) {
    final strokes = _strokesByPage[pageIndex];
    return strokes == null
        ? const <Stroke>[]
        : UnmodifiableListView<Stroke>(strokes);
  }

  /// Replaces all in-memory strokes with persisted rows. Does not notify
  /// [onStrokesChanged]; use only during initial load/migration.
  void restore(Map<int, List<Stroke>> strokesByPage) {
    _strokesByPage.clear();
    _undoStack.clear();
    _redoStack.clear();
    _clearActive();
    for (final entry in strokesByPage.entries) {
      _checkPage(entry.key);
      for (final stroke in entry.value) {
        if (stroke.documentVersionId != documentVersionId) {
          throw FormatException('stroke documentVersionId does not match');
        }
        if (stroke.pageIndex != entry.key) {
          throw FormatException('stroke pageIndex does not match its row');
        }
      }
      _strokesByPage[entry.key] = List<Stroke>.of(entry.value);
    }
    notifyListeners();
  }

  void setTool(InkTool value) {
    if (_tool == value) return;
    cancelStroke();
    _tool = value;
    notifyListeners();
  }

  void setPenType(InkPenType value) {
    if (_penType == value) return;
    if (isDrawing) cancelStroke();
    _penType = value;
    notifyListeners();
  }

  void setPenColor(int argbColor) {
    final color = (argbColor | 0xFF000000) & 0xFFFFFFFF;
    if (_penColor == color) return;
    if (isDrawing) cancelStroke();
    _penColor = color;
    notifyListeners();
  }

  void setPenWidth(double widthPt) {
    if (!widthPt.isFinite) return;
    final width = widthPt.clamp(minPenWidthPt, maxPenWidthPt).toDouble();
    if (_penWidthPt == width) return;
    if (isDrawing) cancelStroke();
    _penWidthPt = width;
    notifyListeners();
  }

  void setHighlighterColor(int argbColor) {
    final color = argbColor & 0xFFFFFF;
    if (_highlighterColor == color) return;
    if (isDrawing) cancelStroke();
    _highlighterColor = color;
    notifyListeners();
  }

  void setHighlighterWidth(double widthPt) {
    if (!widthPt.isFinite) return;
    final width = widthPt
        .clamp(minHighlighterWidthPt, maxHighlighterWidthPt)
        .toDouble();
    if (_highlighterWidthPt == width) return;
    if (isDrawing) cancelStroke();
    _highlighterWidthPt = width;
    notifyListeners();
  }

  void setPenOnly(bool value) {
    if (_penOnly == value) return;
    if (isDrawing) cancelStroke();
    _penOnly = value;
    notifyListeners();
  }

  void setCurrentPage(int pageIndex) {
    _checkPage(pageIndex);
    if (pageIndex == _currentPage) return;
    cancelStroke();
    _currentPage = pageIndex;
    notifyListeners();
  }

  void beginStroke({
    required int pageIndex,
    required PdfPoint point,
    required double pressure,
    double? tiltX,
    double? tiltY,
  }) {
    _checkPage(pageIndex);
    if (_tool == InkTool.eraser) {
      throw StateError('beginStroke cannot be used with the eraser tool');
    }
    if (isDrawing) cancelStroke();
    _activePage = pageIndex;
    _activeBrush = _tool == InkTool.pen ? penBrush : highlighterBrush;
    _activeSamples
      ..clear()
      ..add(
        StrokeSample(
          x: point.x,
          y: point.y,
          pressure: _normalizePressure(pressure),
          relativeMs: 0,
          tiltX: tiltX,
          tiltY: tiltY,
        ),
      );
    _activeClock
      ..reset()
      ..start();
    notifyListeners();
  }

  void appendSample({
    required PdfPoint point,
    required double pressure,
    double? tiltX,
    double? tiltY,
  }) {
    if (!isDrawing) return;
    final lastMs = _activeSamples.isEmpty ? 0 : _activeSamples.last.relativeMs;
    var relativeMs = _activeClock.elapsedMilliseconds;
    if (relativeMs < lastMs) relativeMs = lastMs;
    _activeSamples.add(
      StrokeSample(
        x: point.x,
        y: point.y,
        pressure: _normalizePressure(pressure),
        relativeMs: relativeMs,
        tiltX: tiltX,
        tiltY: tiltY,
      ),
    );
    notifyListeners();
  }

  void endStroke() {
    final pageIndex = _activePage;
    final brush = _activeBrush;
    if (pageIndex == null || brush == null || _activeSamples.isEmpty) {
      cancelStroke();
      return;
    }
    if (_activeSamples.length == 1) {
      final point = _activeSamples.single;
      _activeSamples.add(
        StrokeSample(
          x: point.x,
          y: point.y,
          pressure: point.pressure,
          relativeMs: point.relativeMs + 1,
          tiltX: point.tiltX,
          tiltY: point.tiltY,
        ),
      );
    }
    final stroke = Stroke(
      strokeId: newStrokeId(),
      documentVersionId: documentVersionId,
      pageIndex: pageIndex,
      brush: brush,
      samples: List<StrokeSample>.of(_activeSamples),
    );
    _strokesByPage.putIfAbsent(pageIndex, () => <Stroke>[]).add(stroke);
    _pushEdit(_AddStrokeEdit(pageIndex, stroke));
    onStrokeCommitted?.call(stroke);
    _clearActive();
    _notifyStrokesChanged(pageIndex);
    notifyListeners();
  }

  void cancelStroke() {
    if (!isDrawing && _activeSamples.isEmpty) return;
    _clearActive();
    notifyListeners();
  }

  bool eraseAt(int pageIndex, PdfPoint point, {double tolerancePt = 4}) {
    _checkPage(pageIndex);
    final strokes = _strokesByPage[pageIndex];
    if (strokes == null || strokes.isEmpty) return false;
    for (var index = strokes.length - 1; index >= 0; index--) {
      final stroke = strokes[index];
      if (stroke.hitTest(point, tolerancePt: tolerancePt)) {
        strokes.removeAt(index);
        _pushEdit(_RemoveStrokesEdit(pageIndex, <Stroke>[stroke]));
        _notifyStrokesChanged(pageIndex);
        notifyListeners();
        return true;
      }
    }
    return false;
  }

  void clearPage(int pageIndex) {
    _checkPage(pageIndex);
    final strokes = _strokesByPage[pageIndex];
    if (strokes == null || strokes.isEmpty) return;
    final removed = List<Stroke>.of(strokes);
    strokes.clear();
    _pushEdit(_RemoveStrokesEdit(pageIndex, removed));
    _notifyStrokesChanged(pageIndex);
    notifyListeners();
  }

  void undo() {
    if (_undoStack.isEmpty) return;
    if (isDrawing) cancelStroke();
    final edit = _undoStack.removeLast();
    edit.undo(_strokesByPage);
    _redoStack.add(edit);
    _notifyStrokesChanged(edit.pageIndex);
    notifyListeners();
  }

  void redo() {
    if (_redoStack.isEmpty) return;
    if (isDrawing) cancelStroke();
    final edit = _redoStack.removeLast();
    edit.redo(_strokesByPage);
    _undoStack.add(edit);
    _notifyStrokesChanged(edit.pageIndex);
    notifyListeners();
  }

  void _notifyStrokesChanged(int pageIndex) {
    onStrokesChanged?.call(
      pageIndex,
      List<Stroke>.of(_strokesByPage[pageIndex] ?? const <Stroke>[]),
    );
  }

  void _pushEdit(_Edit edit) {
    _undoStack.add(edit);
    if (_undoStack.length > _maxUndoDepth) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void _clearActive() {
    _activeClock.stop();
    _activeSamples.clear();
    _activeBrush = null;
    _activePage = null;
  }

  void _checkPage(int pageIndex) {
    if (pageIndex < 0 || pageIndex >= pageCount) {
      throw RangeError.range(pageIndex, 0, pageCount - 1, 'pageIndex');
    }
  }

  double _normalizePressure(double value) {
    if (!value.isFinite) return 0.5;
    return value.clamp(0.0, 1.0).toDouble();
  }
}

sealed class _Edit {
  const _Edit(this.pageIndex);

  final int pageIndex;

  void undo(Map<int, List<Stroke>> strokes);

  void redo(Map<int, List<Stroke>> strokes);

  List<Stroke> _listFor(Map<int, List<Stroke>> strokes) {
    return strokes.putIfAbsent(pageIndex, () => <Stroke>[]);
  }
}

final class _AddStrokeEdit extends _Edit {
  const _AddStrokeEdit(super.pageIndex, this.stroke);

  final Stroke stroke;

  @override
  void undo(Map<int, List<Stroke>> strokes) {
    strokes[pageIndex]?.removeWhere(
      (entry) => entry.strokeId == stroke.strokeId,
    );
  }

  @override
  void redo(Map<int, List<Stroke>> strokes) {
    _listFor(strokes).add(stroke);
  }
}

final class _RemoveStrokesEdit extends _Edit {
  const _RemoveStrokesEdit(super.pageIndex, this.strokes);

  final List<Stroke> strokes;

  @override
  void undo(Map<int, List<Stroke>> target) {
    _listFor(target).addAll(strokes);
  }

  @override
  void redo(Map<int, List<Stroke>> target) {
    final ids = strokes.map((stroke) => stroke.strokeId).toSet();
    target[pageIndex]?.removeWhere((stroke) => ids.contains(stroke.strokeId));
  }
}
