import 'package:drift/drift.dart';
import 'package:terminasks/data/database/converters/instant_converter.dart';
import 'package:terminasks/data/notes/note_folders_table.dart';

/// The notes, loose or inside a folder.
@DataClassName('NoteRow')
@TableIndex(name: 'notes_folder', columns: {#folderId})
class NotesTable extends Table {
  @override
  String get tableName => 'notes';

  @override
  bool get isStrict => true;

  /// The UUID of the note.
  TextColumn get id => text()();

  /// The folder of the note. Null at the root, where the note goes back to
  /// when the folder is deleted.
  TextColumn get folderId => text().nullable().references(
    NoteFoldersTable,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// The title of the note.
  TextColumn get title => text()();

  /// The text, with its links written as `[word](address)`.
  TextColumn get body => text()();

  /// When the note was created.
  TextColumn get createdAt => text().map(const InstantConverter())();

  /// When the note was last changed.
  TextColumn get updatedAt => text().map(const InstantConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<String> get customConstraints => [
    "CHECK (created_at GLOB '????-??-??T??:??:??.???Z')",
    "CHECK (updated_at GLOB '????-??-??T??:??:??.???Z')",
    'CHECK (length(title) BETWEEN 1 AND 60)',
    'CHECK (length(body) <= 20000)',
  ];
}
