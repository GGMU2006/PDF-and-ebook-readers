import 'dart:convert';
import 'dart:io';

/// Locates a file under the repository `contracts/` directory from tests that
/// may run with either the package directory or the repository root as CWD.
File contractFile(String relativePath) {
  var directory = Directory.current;
  for (var depth = 0; depth < 6; depth++) {
    final candidate = File(
      '${directory.path}${Platform.pathSeparator}contracts'
      '${Platform.pathSeparator}${relativePath.replaceAll('/', Platform.pathSeparator)}',
    );
    if (candidate.existsSync()) return candidate;
    final parent = directory.parent;
    if (parent.path == directory.path) break;
    directory = parent;
  }
  throw StateError(
    'Could not find contracts/$relativePath starting from ${Directory.current.path}',
  );
}

Map<String, Object?> readContractJson(String relativePath) {
  final decoded = jsonDecode(contractFile(relativePath).readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    throw StateError('contracts/$relativePath is not a JSON object');
  }
  return decoded;
}
