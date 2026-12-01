import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'reader_database.g.dart';

/// Logical book record. File identity lives on [DocumentVersions].
class Documents extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get format => text()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// One immutable file version of a [Documents] row.
class DocumentVersions extends Table {
  TextColumn get id => text()();
  TextColumn get documentId =>
      text().references(Documents, #id, onDelete: KeyAction.cascade)();
  TextColumn get sha256 => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get format => text()();
  IntColumn get pageCount => integer()();
  TextColumn get storedPath => text()();
  TextColumn get importerVersion => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Immutable content-addressed files referenced by versions.
class LibraryAssets extends Table {
  TextColumn get id => text()();
  TextColumn get sha256 => text()();
  TextColumn get relativePath => text()();
  TextColumn get mediaType => text()();
  IntColumn get sizeBytes => integer()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Last semantic reading position for one document version.
class ReadingStates extends Table {
  TextColumn get documentVersionId =>
      text().references(DocumentVersions, #id, onDelete: KeyAction.cascade)();
  IntColumn get pageIndex => integer()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{documentVersionId};
}

@DriftDatabase(
  tables: <Type>[Documents, DocumentVersions, LibraryAssets, ReadingStates],
)
class ReaderDatabase extends _$ReaderDatabase {
  ReaderDatabase(super.executor);

  /// Production database stored in the app support directory by drift_flutter.
  ReaderDatabase.open() : super(driftDatabase(name: 'reader'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
