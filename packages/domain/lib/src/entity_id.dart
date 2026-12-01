import 'package:uuid/uuid.dart';

final RegExp _uuidPattern = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-5][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
);

/// Validates an entity identifier (UUID string).
///
/// UUIDs are used for entity identity; file hashes are used for content
/// identity. Do not mix the two.
void validateEntityId(String value, {String field = 'id'}) {
  if (!_uuidPattern.hasMatch(value)) {
    throw FormatException('$field must be a UUID: "$value"');
  }
}

/// Generates a new random (version 4) UUID string.
String newEntityId() => const Uuid().v4();
