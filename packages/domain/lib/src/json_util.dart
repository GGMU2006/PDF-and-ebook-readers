/// Internal JSON helpers. Not exported from `package:domain/domain.dart`.
Map<String, Object?> asJsonMap(Object? value, {String field = 'value'}) {
  if (value is! Map) {
    throw FormatException('$field must be an object');
  }
  final result = <String, Object?>{};
  for (final entry in value.entries) {
    final key = entry.key;
    if (key is! String) {
      throw FormatException('$field contains a non-string key');
    }
    result[key] = entry.value;
  }
  return result;
}

List<Object?> asJsonList(Object? value, {String field = 'value'}) {
  if (value is! List) {
    throw FormatException('$field must be an array');
  }
  return value.cast<Object?>();
}

String asJsonString(Object? value, {String field = 'value'}) {
  if (value is! String) {
    throw FormatException('$field must be a string');
  }
  return value;
}

int asJsonInt(Object? value, {String field = 'value'}) {
  if (value is! int) {
    throw FormatException('$field must be an integer');
  }
  return value;
}

bool asJsonBool(Object? value, {String field = 'value'}) {
  if (value is! bool) {
    throw FormatException('$field must be a boolean');
  }
  return value;
}

double asJsonDouble(Object? value, {String field = 'value'}) {
  if (value is! num) {
    throw FormatException('$field must be a number');
  }
  final result = value.toDouble();
  if (!result.isFinite) {
    throw FormatException('$field must be finite');
  }
  return result;
}

void rejectUnknownKeys(
  Map<String, Object?> json,
  Set<String> allowed,
  String context,
) {
  for (final key in json.keys) {
    if (!allowed.contains(key)) {
      throw FormatException('$context contains unknown field "$key"');
    }
  }
}

final RegExp _argbPattern = RegExp(r'^#[0-9a-fA-F]{8}$');

String argbToHex(int color) {
  final normalized = color & 0xFFFFFFFF;
  return '#${normalized.toRadixString(16).padLeft(8, '0').toUpperCase()}';
}

int parseArgbHex(Object? value, {String field = 'colorArgb'}) {
  final text = asJsonString(value, field: field);
  if (!_argbPattern.hasMatch(text)) {
    throw FormatException('$field must look like #AARRGGBB');
  }
  return int.parse(text.substring(1), radix: 16);
}

int requireNonNegativeInt(Object? value, {required String field}) {
  final result = asJsonInt(value, field: field);
  if (result < 0) {
    throw FormatException('$field must be >= 0');
  }
  return result;
}

String requireNonEmptyString(Object? value, {required String field}) {
  final result = asJsonString(value, field: field);
  if (result.isEmpty) {
    throw FormatException('$field must not be empty');
  }
  return result;
}
