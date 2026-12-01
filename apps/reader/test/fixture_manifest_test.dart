import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdfreader/src/fixture_manifest.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bundled fixture manifest matches the generated file', () async {
    final manifest = await FixtureManifest.load();
    expect(manifest.pages, hasLength(3));
    expect(manifest.pages[0].widthPt, 595);
    expect(manifest.pages[0].heightPt, 842);
    expect(manifest.pages[1].widthPt, 842);
    expect(manifest.pages[1].heightPt, 595);
    expect(manifest.pages[2].rotation.degrees, 90);
    expect(manifest.pages[2].widthPt, 842);
    expect(manifest.pages[2].heightPt, 595);
    expect(manifest.pages[2].geometry.displaySize.width, 842);
    expect(manifest.pages[2].geometry.displaySize.height, 595);
    expect(manifest.sha256, hasLength(64));
  });

  test('rejects a manifest whose declared size contradicts geometry', () {
    final file = File('assets/fixtures/g0-basic.manifest.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    final pages = (json['pages']! as List<Object?>)
        .map((entry) => Map<String, Object?>.from(entry! as Map))
        .toList(growable: false);
    final mutatedPages = <Map<String, Object?>>[
      <String, Object?>{...pages.first, 'widthPt': 10},
      ...pages.skip(1),
    ];
    expect(
      () => FixtureManifest.fromJson(<String, Object?>{
        ...json,
        'pages': mutatedPages,
      }),
      throwsFormatException,
    );
  });

  test('rejects unknown fields and invalid sha256', () {
    final file = File('assets/fixtures/g0-basic.manifest.json');
    final json = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    expect(
      () => FixtureManifest.fromJson(<String, Object?>{
        ...json,
        'unexpected': true,
      }),
      throwsFormatException,
    );
    expect(
      () => FixtureManifest.fromJson(<String, Object?>{
        ...json,
        'sha256': 'not-a-hash',
      }),
      throwsFormatException,
    );
  });
}
