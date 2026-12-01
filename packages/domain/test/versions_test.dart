import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'contract_fixtures.dart';

void main() {
  test('Dart version constants match contracts/versions.json', () {
    final json = jsonDecode(contractFile('versions.json').readAsStringSync());
    expect(json, isA<Map<String, Object?>>());
    final versions = json as Map<String, Object?>;
    expect(versions['schemaVersion'], ContractVersions.schemaVersion);
    expect(versions['protocolVersion'], ContractVersions.protocolVersion);
    expect(
      versions['strokeFormatVersion'],
      ContractVersions.strokeFormatVersion,
    );
    expect(versions['layoutVersion'], ContractVersions.layoutVersion);
  });

  test('generated entity ids validate', () {
    final id = newEntityId();
    validateEntityId(id);
    expect(() => validateEntityId('nope'), throwsFormatException);
  });
}
