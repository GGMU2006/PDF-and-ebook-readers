/// Stable error codes shown to users and logged without document content.
enum FailureCode {
  fixtureManifest('E_FIXTURE_MANIFEST'),
  pdfOpen('E_PDF_OPEN'),
  pdfRender('E_PDF_RENDER'),
  diagSave('E_DIAG_SAVE'),
  storage('E_STORAGE'),
  fileMissing('E_FILE_MISSING'),
  pluginUnavailable('E_PLUGIN_UNAVAILABLE'),
  invalidArgument('E_INVALID_ARGUMENT');

  const FailureCode(this.code);

  /// Machine-readable code; UI shows it next to the human-readable message.
  final String code;
}

/// A failure that can be presented to the user together with recovery options.
class AppFailure implements Exception {
  const AppFailure(this.code, this.message, {this.cause});

  final FailureCode code;
  final String message;
  final Object? cause;

  @override
  String toString() => '${code.code}: $message';
}
