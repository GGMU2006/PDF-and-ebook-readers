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

/// PDF user-space geometry for one page, captured at import time.
///
/// Coordinates are PDF points; [PageGeometries.userUnit] is currently assumed
/// to be 1 because PDFium exposes no public UserUnit getter.
@DataClassName('PageGeometryRow')
class PageGeometries extends Table {
  TextColumn get documentVersionId =>
      text().references(DocumentVersions, #id, onDelete: KeyAction.cascade)();
  IntColumn get pageIndex => integer()();
  RealColumn get mediaLeft => real()();
  RealColumn get mediaBottom => real()();
  RealColumn get mediaRight => real()();
  RealColumn get mediaTop => real()();
  RealColumn get cropLeft => real()();
  RealColumn get cropBottom => real()();
  RealColumn get cropRight => real()();
  RealColumn get cropTop => real()();
  IntColumn get rotationDegrees => integer()();
  RealColumn get userUnit => real()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{
    documentVersionId,
    pageIndex,
  };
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

/// Semantic reading state for a reflowable EPUB.
///
/// [cfi] is the canonical location; [fraction] is display progress only and
/// may change when font size or viewport changes.
@DataClassName('EpubReadingStateRow')
class EpubReadingStates extends Table {
  TextColumn get documentVersionId =>
      text().references(DocumentVersions, #id, onDelete: KeyAction.cascade)();
  TextColumn get cfi => text()();
  RealColumn get fraction => real()();
  RealColumn get fontScale => real()();
  TextColumn get theme => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{documentVersionId};
}

/// Text highlight + optional comment in a reflowable EPUB.
///
/// [cfiRange] is the canonical anchor; [exactQuote], [prefix] and [suffix]
/// preserve the selected text and its surrounding context for validation after
/// reflow. This is the first concrete storage projection of the design's
/// Anchor + Annotation pair for EPUB text notes.
@DataClassName('EpubTextAnnotationRow')
class EpubTextAnnotations extends Table {
  TextColumn get id => text()();
  TextColumn get documentVersionId =>
      text().references(DocumentVersions, #id, onDelete: KeyAction.cascade)();
  TextColumn get spineHref => text()();
  TextColumn get cfiRange => text()();
  TextColumn get exactQuote => text()();
  TextColumn get prefix => text().nullable()();
  TextColumn get suffix => text().nullable()();
  IntColumn get colorArgb => integer()();
  TextColumn get note => text().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// Persisted ink stroke, stored as a contract-valid stroke JSON document.
@DataClassName('StrokeRow')
class Strokes extends Table {
  TextColumn get strokeId => text()();
  TextColumn get documentVersionId =>
      text().references(DocumentVersions, #id, onDelete: KeyAction.cascade)();
  IntColumn get pageIndex => integer()();
  IntColumn get zIndex => integer()();
  TextColumn get strokeJson => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{strokeId};
}

@DriftDatabase(
  tables: <Type>[
    Documents,
    DocumentVersions,
    LibraryAssets,
    PageGeometries,
    ReadingStates,
    EpubReadingStates,
    EpubTextAnnotations,
    Strokes,
  ],
)
class ReaderDatabase extends _$ReaderDatabase {
  ReaderDatabase(super.executor);

  /// Production database stored in the app support directory by drift_flutter.
  ReaderDatabase.open() : super(driftDatabase(name: 'reader'));

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(pageGeometries);
      }
      if (from < 3) {
        await m.createTable(strokes);
      }
      if (from < 4) {
        await m.createTable(epubReadingStates);
      }
      if (from < 5) {
        await m.createTable(epubTextAnnotations);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
