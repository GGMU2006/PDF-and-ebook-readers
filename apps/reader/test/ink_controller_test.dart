import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ink/ink.dart';
import 'package:pdfreader/src/ink_controller.dart';

const String _documentVersionId = '6f0c2f5e-8a4d-4f7b-9d3e-2b1a4c5d6e7f';

InkController _controller({
  void Function(Stroke)? onStroke,
  void Function(int, List<Stroke>)? onStrokesChanged,
}) {
  return InkController(
    documentVersionId: _documentVersionId,
    pageCount: 3,
    onStrokeCommitted: onStroke,
    onStrokesChanged: onStrokesChanged,
  );
}

void _draw(InkController controller, int pageIndex) {
  controller.beginStroke(
    pageIndex: pageIndex,
    point: const PdfPoint(100, 100),
    pressure: 0.5,
  );
  controller.appendSample(point: const PdfPoint(120, 110), pressure: 0.7);
  controller.endStroke();
}

void main() {
  test('commits a stroke with samples and calls the callback', () {
    Stroke? committed;
    final controller = _controller(onStroke: (stroke) => committed = stroke);
    _draw(controller, 0);
    expect(controller.totalStrokes, 1);
    final stroke = controller.strokesForPage(0).single;
    expect(stroke.samples, hasLength(2));
    expect(committed?.strokeId, stroke.strokeId);
    expect(stroke.documentVersionId, _documentVersionId);
  });

  test('a tap becomes a two-sample dot', () {
    final controller = _controller();
    controller.beginStroke(
      pageIndex: 0,
      point: const PdfPoint(10, 20),
      pressure: 0.4,
    );
    controller.endStroke();
    expect(controller.strokesForPage(0).single.samples, hasLength(2));
  });

  test('undo/redo works per page and does not affect another page', () {
    final controller = _controller();
    _draw(controller, 0);
    _draw(controller, 1);
    expect(controller.totalStrokes, 2);

    controller.undo();
    expect(controller.strokesForPage(1), isEmpty);
    expect(controller.strokesForPage(0), hasLength(1));

    controller.undo();
    expect(controller.totalStrokes, 0);

    controller.redo();
    controller.redo();
    expect(controller.strokesForPage(0), hasLength(1));
    expect(controller.strokesForPage(1), hasLength(1));
  });

  test('new edit clears the redo stack', () {
    final controller = _controller();
    _draw(controller, 0);
    controller.undo();
    expect(controller.canRedo, isTrue);
    _draw(controller, 0);
    expect(controller.canRedo, isFalse);
  });

  test('eraser removes the topmost hit stroke and undo restores it', () {
    final controller = _controller();
    _draw(controller, 0);
    expect(controller.eraseAt(0, const PdfPoint(1000, 1000)), isFalse);
    expect(controller.eraseAt(0, const PdfPoint(110, 105)), isTrue);
    expect(controller.strokesForPage(0), isEmpty);
    controller.undo();
    expect(controller.strokesForPage(0), hasLength(1));
  });

  test('clear page is undoable', () {
    final controller = _controller();
    _draw(controller, 0);
    _draw(controller, 1);
    controller.clearPage(0);
    expect(controller.strokesForPage(0), isEmpty);
    expect(controller.strokesForPage(1), hasLength(1));
    controller.undo();
    expect(controller.strokesForPage(0), hasLength(1));
  });

  test('changing page cancels the active stroke', () {
    final controller = _controller();
    controller.beginStroke(
      pageIndex: 0,
      point: const PdfPoint(1, 2),
      pressure: 0.5,
    );
    expect(controller.isDrawing, isTrue);
    controller.setCurrentPage(1);
    expect(controller.isDrawing, isFalse);
    expect(controller.totalStrokes, 0);
    expect(controller.currentPage, 1);
  });

  test('pen-only and tool state are settable', () {
    final controller = _controller();
    expect(controller.penOnly, isTrue);
    controller.setPenOnly(false);
    expect(controller.penOnly, isFalse);
    controller.setTool(InkTool.highlighter);
    expect(controller.tool, InkTool.highlighter);
    _draw(controller, 0);
    expect(
      controller.strokesForPage(0).single.brush.kind,
      BrushKind.highlighter,
    );
  });

  test('reports persisted changes for add, erase, clear, undo and redo', () {
    final changes = <List<Stroke>>[];
    final controller = _controller(
      onStrokesChanged: (pageIndex, strokes) {
        expect(pageIndex, 0);
        changes.add(List<Stroke>.of(strokes));
      },
    );
    _draw(controller, 0);
    expect(changes.last, hasLength(1));

    expect(controller.eraseAt(0, const PdfPoint(100, 100)), isTrue);
    expect(changes.last, isEmpty);

    controller.undo();
    expect(changes.last, hasLength(1));
    controller.redo();
    expect(changes.last, isEmpty);

    controller.undo();
    controller.clearPage(0);
    expect(changes.last, isEmpty);
    expect(changes, hasLength(6));
  });

  test('restore loads strokes without emitting a change', () {
    final changes = <List<Stroke>>[];
    final controller = _controller(
      onStrokesChanged: (_, strokes) => changes.add(strokes),
    );
    final stroke = Stroke(
      strokeId: '77777777-7777-4777-8777-777777777777',
      documentVersionId: _documentVersionId,
      pageIndex: 1,
      brush: Brush.pen(),
      samples: <StrokeSample>[
        StrokeSample(x: 1, y: 2, pressure: 0.5, relativeMs: 0),
        StrokeSample(x: 3, y: 4, pressure: 0.6, relativeMs: 5),
      ],
    );
    controller.restore(<int, List<Stroke>>{
      1: <Stroke>[stroke],
    });
    expect(controller.strokesForPage(1), hasLength(1));
    expect(changes, isEmpty);
  });

  test('pen type, width and color are independent brush controls', () {
    final controller = _controller();
    expect(controller.penType, InkPenType.fountain);
    expect(controller.penWidthPt, 1.8);
    expect(controller.penColor, 0xFF1E1E1E);

    controller
      ..setPenColor(0xFF1E5AA8)
      ..setPenWidth(4)
      ..setPenType(InkPenType.pencil);
    _draw(controller, 0);
    final pencil = controller.strokesForPage(0).single.brush;
    expect(pencil.kind, BrushKind.pen);
    expect(pencil.argbColor, 0xFF1E5AA8);
    expect(pencil.widthPt, 4.0);
    expect(pencil.opacity, 0.65);

    controller.setPenType(InkPenType.marker);
    expect(controller.penType, InkPenType.marker);
    expect(controller.penBrush.opacity, 0.88);
    expect(controller.penBrush.widthPt, 4.0);
    expect(controller.penBrush.argbColor, 0xFF1E5AA8);
  });

  test('highlighter width and color are adjustable', () {
    final controller = _controller()..setTool(InkTool.highlighter);
    controller
      ..setHighlighterColor(0xFFD32F2F)
      ..setHighlighterWidth(18);
    _draw(controller, 0);
    final brush = controller.strokesForPage(0).single.brush;
    expect(brush.kind, BrushKind.highlighter);
    expect(brush.widthPt, 18.0);
    expect(brush.argbColor, 0x80D32F2F);
    expect(brush.opacity, 0.35);
  });

  test('rejects out-of-range page indices', () {
    final controller = _controller();
    expect(
      () => controller.beginStroke(
        pageIndex: 99,
        point: const PdfPoint(1, 2),
        pressure: 0.5,
      ),
      throwsRangeError,
    );
  });
}
