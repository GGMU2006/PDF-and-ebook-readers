import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pdfreader/src/app_info.dart';

void main() {
  test('appVersion matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('version: $appVersion'));
  });
}
