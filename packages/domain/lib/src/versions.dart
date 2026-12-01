/// Version constants mirrored from `contracts/versions.json`.
///
/// A test under `packages/domain/test` reads the JSON file and fails when these
/// constants drift. Bump the JSON and the constants together; never edit one
/// side alone.
abstract final class ContractVersions {
  static const int schemaVersion = 1;
  static const int protocolVersion = 1;
  static const int strokeFormatVersion = 1;
  static const int layoutVersion = 1;
}
