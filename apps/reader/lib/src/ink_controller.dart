import 'dart:collection';

import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:ink/ink.dart';

/// Tools exposed by the M0 reader toolbar.
enum InkTool { pen, highlighter, eraser }

/// Pen presets are still persisted as ordinary pen strokes (color/width/opacity
/// are already part of the stroke contract), so no stroke-format migration is
/// needed for adding new visual brush options.
enum InkPenPreset { fountain, fine, pencil, blue, red }

extension InkPenPresetInfo on InkPenPreset {
  String get label => switch (this) {
    InkPenPreset.fountain => '钢笔',
    InkPenPreset.fine => '细笔',
    InkPenPreset.pencil => '铅笔',
    InkPenPreset.blue => '蓝笔',
    InkPenPreset.red => '红笔',
  };

  Brush get brush => switch (this) {
    InkPenPreset.fountain => Brush.pen(),
    InkPenPreset.fine => Brush.pen(widthPt: 1.2),
    InkPenPreset.pencil => Brush(
      kind: BrushKind.pen,
      argbColor: 0xB84A4A4A,
      widthPt: 1.0,
      opacity: 0.7,
    ),
    InkPenPreset.blue => Brush.pen(argbColor: 0xFF1E5AA8, widthPt: 2.0),
    InkPenPreset.red => Brush.pen(argbColor: 0xFFC62828, widthPt: 2.0),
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
  InkPenPreset _penPreset = InkPenPreset.fountain;
  bool _penOnly = true;
  int _currentPage = 0;
  int? _activePage;
  Brush? _activeBrush;

  InkTool get tool => _tool;

  InkPenPreset get penPreset => _penPreset;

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

  void setPenPreset(InkPenPreset value) {
    if (_penPreset == value) return;
    if (isDrawing) cancelStroke();
    _penPreset = value;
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
    _activeBrush = _tool == InkTool.pen
        ? _penPreset.brush
        : Brush.highlighter();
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
