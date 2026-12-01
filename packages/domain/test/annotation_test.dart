import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'contract_fixtures.dart';

void main() {
  test('parses and re-serializes note and ink contract examples', () {
    final noteJson = readContractJson('examples/annotation.note.json');
    final note = Annotation.fromJson(noteJson);
    expect(note.type, AnnotationType.note);
    expect(note.payload, isA<NotePayload>());
    expect((note.payload as NotePayload).text, contains('coordinate'));
    expect(note.toJson(), equals(noteJson));

    final inkJson = readContractJson('examples/annotation.ink.json');
    final ink = Annotation.fromJson(inkJson);
    expect(ink.type, AnnotationType.ink);
    expect((ink.payload as InkPayload).strokeIds, hasLength(1));
    expect(ink.toJson(), equals(inkJson));
  });

  test('rejects a note payload without text', () {
    final json = readContractJson(
      'examples/invalid/annotation-note-missing-text.json',
    );
    expect(() => Annotation.fromJson(json), throwsFormatException);
  });

  test('rejects unknown fields on the annotation', () {
    final json = readContractJson('examples/annotation.note.json');
    final mutated = <String, Object?>{...json, 'extra': 1};
    expect(() => Annotation.fromJson(mutated), throwsFormatException);
  });

  test('parses a region payload with quads and color', () {
    final json = readContractJson('examples/annotation.note.json');
    final mutated = <String, Object?>{
      ...json,
      'type': 'region',
      'payload': <String, Object?>{
        'quads': <Object?>[
          <Object?>[
            <String, Object?>{'x': 0, 'y': 0},
            <String, Object?>{'x': 1, 'y': 0},
            <String, Object?>{'x': 1, 'y': 1},
            <String, Object?>{'x': 0, 'y': 1},
          ],
        ],
        'colorArgb': '#80FFEB3B',
      },
    };
    final annotation = Annotation.fromJson(mutated);
    expect(annotation.type, AnnotationType.region);
    expect(annotation.payload, isA<RegionPayload>());
  });

  test('rejects a payload that does not match the declared type', () {
    final json = readContractJson('examples/annotation.note.json');
    final mutated = <String, Object?>{
      ...json,
      'type': 'note',
      'payload': <String, Object?>{
        'strokeIds': <String>['4d5e6f70-8a9b-4c0d-9e1f-2a3b4c5d6e7f'],
      },
    };
    expect(() => Annotation.fromJson(mutated), throwsFormatException);
  });

  test('converts ARGB colors to and from the wire format', () {
    expect(argbToHex(0x80FFEB3B), '#80FFEB3B');
    expect(parseArgbHex('#80FFEB3B'), 0x80FFEB3B);
    expect(() => parseArgbHex('red'), throwsFormatException);
  });

  test('validates ink stroke ids', () {
    expect(
      () => InkPayload(strokeIds: <String>['not-a-uuid']),
      throwsFormatException,
    );
    expect(
      () => InkPayload(
        strokeIds: <String>[
          '4d5e6f70-8a9b-4c0d-9e1f-2a3b4c5d6e7f',
          '4d5e6f70-8a9b-4c0d-9e1f-2a3b4c5d6e7f',
        ],
      ),
      throwsFormatException,
    );
  });
}
