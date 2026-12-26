import 'package:drift/drift.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/guard_write.dart';
import 'package:terminasks/data/notes/note_rows.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/new_note.dart';

/// The notes and folders in the database. Whoever calls has already cleaned the
/// names.
///
/// A change of a note or of a folder that is gone does nothing, and a note for a
/// folder that is gone goes to the root. Each write throws a `WriteFailure` when
/// the database refuses it. Not final: tests extend it to fail.
class NotesRepository {
  /// Creates the repository over a database, with `now` as its clock.
  const NotesRepository(this._database, {required this._now});

  final AppDatabase _database;
  final DateTime Function() _now;

  /// The book, without the texts, now and after each change.
  Stream<NoteBook> watchBook() {
    // It only tells that something changed: the book comes from two queries.
    // Drift gives the same stream to equal texts, whatever they read, and the
    // comment keeps this one apart.
    return _database
        .customSelect(
          'SELECT 1 /* book of notes */',
          readsFrom: {_database.noteFoldersTable, _database.notesTable},
        )
        .watch()
        .asyncMap((_) => readNoteBook(_database));
  }

  /// The text of the note [id], or null when the note is gone.
  Future<String?> textOf(String id) {
    final notes = _database.notesTable;
    final query = _database.selectOnly(notes)
      ..addColumns([notes.body])
      ..where(notes.id.equals(id));
    return query.map((row) => row.read(notes.body)).getSingleOrNull();
  }

  /// Whether the note [id] is there, without reading its text.
  Future<bool> exists(String id) async {
    final notes = _database.notesTable;
    final query = _database.selectOnly(notes)
      ..addColumns([notes.id])
      ..where(notes.id.equals(id));
    return await query.getSingleOrNull() != null;
  }

  /// Saves the new [note] in [folderId], or at the root when that folder is
  /// gone.
  Future<void> add(NewNote note, {String? folderId}) {
    return guardWrite(
      () => _database.transaction(() async {
        final folder = await _folderOrRoot(folderId);
        final row = newNoteRow(note, folderId: folder, at: _now());
        await _database.into(_database.notesTable).insert(row);
      }),
    );
  }

  /// Writes what is given over the note [id], and moves its date of change.
  Future<void> write(String id, {String? title, String? body}) {
    final changes = NotesTableCompanion(
      title: Value.absentIfNull(title),
      body: Value.absentIfNull(body),
      updatedAt: Value(_now()),
    );
    return guardWrite(() => _updateNote(id, changes));
  }

  /// Takes the note [id] to [folderId], or to the root when that folder is
  /// null or gone. Its date stays.
  Future<void> move(String id, {required String? folderId}) {
    return guardWrite(
      () => _database.transaction(() async {
        final folder = Value(await _folderOrRoot(folderId));
        await _updateNote(id, NotesTableCompanion(folderId: folder));
      }),
    );
  }

  /// Deletes the note [id]. What pointed to it is left with none.
  Future<void> delete(String id) {
    // Written by drift, and not in SQL, so that who watches the tasks hears
    // that they lost their note.
    final query = _database.delete(_database.notesTable)
      ..where((row) => row.id.equals(id));
    return guardWrite(query.go);
  }

  /// Saves a new folder.
  Future<void> addFolder({required String id, required String name}) {
    final at = _now();
    final row = NoteFolderRow(id: id, name: name, createdAt: at, updatedAt: at);
    final folders = _database.noteFoldersTable;
    return guardWrite(() => _database.into(folders).insert(row));
  }

  /// Gives the folder [id] another name.
  Future<void> renameFolder(String id, {required String name}) {
    final changes = NoteFoldersTableCompanion(
      name: Value(name),
      updatedAt: Value(_now()),
    );
    final query = _database.update(_database.noteFoldersTable)
      ..where((row) => row.id.equals(id));
    return guardWrite(() => query.write(changes));
  }

  /// Deletes the folder [id]. Its notes go to the root.
  Future<void> deleteFolder(String id) {
    final query = _database.delete(_database.noteFoldersTable)
      ..where((row) => row.id.equals(id));
    return guardWrite(query.go);
  }

  Future<void> _updateNote(String id, NotesTableCompanion changes) async {
    final query = _database.update(_database.notesTable)
      ..where((row) => row.id.equals(id));
    await query.write(changes);
  }

  Future<String?> _folderOrRoot(String? folderId) async {
    final query = _database.select(_database.noteFoldersTable)
      ..where((row) => row.id.equalsNullable(folderId));
    final folder = await query.getSingleOrNull();
    return folder?.id;
  }
}
