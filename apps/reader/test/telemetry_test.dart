import 'package:flutter_test/flutter_test.dart';
import 'package:pdfreader/src/telemetry.dart';

PointerLogEntry _event(
  String phase, {
  required double pressure,
  bool accepted = true,
  double tilt = 0,
}) {
  return PointerLogEntry(
    timestampMs: 0,
    phase: phase,
    kind: 'stylus',
    accepted: accepted,
    pressure: pressure,
    tilt: tilt,
    orientation: 0,
    buttons: 1,
    viewPoint: Offset.zero,
    pageIndex: 0,
  );
}

void main() {
  test('pressure statistics use accepted move samples, not up events', () {
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);

    telemetry.recordPointer(_event('down', pressure: 0.1));
    for (var index = 0; index < 20; index++) {
      telemetry.recordPointer(_event('move', pressure: 0.5, tilt: 0.4));
    }
    telemetry.recordPointer(_event('up', pressure: 0.0427));

    final stats = telemetry.pointerStats();
    expect(stats['entries'], 22);
    expect(stats['pressureSamples'], 20);
    expect(stats['pressureMin'], 0.5);
    expect(stats['pressureMax'], 0.5);
    expect(stats['tiltSamples'], 20);
    expect((stats['byPhase']! as Map<String, int>)['move'], 20);
    expect((stats['byPhase']! as Map<String, int>)['up'], 1);
  });

  test('down/up events survive a long move stream in the recent log', () {
    final telemetry = TelemetryRecorder();
    addTearDown(telemetry.dispose);

    telemetry.recordPointer(_event('down', pressure: 0.5));
    for (var index = 0; index < 100; index++) {
      telemetry.recordPointer(_event('move', pressure: 0.5));
    }
    telemetry.recordPointer(_event('up', pressure: 0.04));

    final recent = telemetry.recentPointers;
    expect(recent.length, lessThanOrEqualTo(200));
    expect(recent.first.phase, 'down');
    expect(recent.last.phase, 'up');
    expect(recent.where((event) => event.phase == 'move').length, 12);
  });
}
