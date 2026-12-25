import 'package:drift/drift.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/domain/notes/new_note.dart';

/// Every folder and note, the notes without their texts.
Future<NoteBook> readNoteBook(AppDatabase database) {
  // A change between the two reads would give a note of the after with the
  // folders of the before. A transaction would hold it too, but it also asks to
  // write.
  return database.exclusively(() async {
    final query = database.select(database.noteFoldersTable);
    final folders = await query.map(_folderFromRow).get();
    return NoteBook(folders: folders, notes: await _readNotes(database));
  });
}

/// The whole row of a new [note], in [folderId], born and changed [at].
NotesTableCompanion newNoteRow(
  NewNote note, {
  required String? folderId,
  required DateTime at,
}) {
  return NotesTableCompanion.insert(
    id: note.id,
    folderId: Value(folderId),
    title: note.title,
    body: note.body,
    createdAt: at,
    updatedAt: at,
  );
}

NoteFolder _folderFromRow(NoteFolderRow row) {
  return NoteFolder(id: row.id, name: row.name, createdAt: row.createdAt);
}

// Each column is named, so that the texts are never read.
Future<List<Note>> _readNotes(AppDatabase database) {
  final notes = database.notesTable;
  final query = database.selectOnly(notes)
    ..addColumns([
      notes.id,
      notes.title,
      notes.folderId,
      notes.createdAt,
      notes.updatedAt,
    ]);
  return query.map((row) => _noteFromResult(row, notes)).get();
}

// Drift gives every column of such a read as nullable; only the folder is.
Note _noteFromResult(TypedResult row, $NotesTableTable notes) {
  return Note(
    id: row.read(notes.id) as String,
    title: row.read(notes.title) as String,
    folderId: row.read(notes.folderId),
    createdAt: row.readWithConverter(notes.createdAt) as DateTime,
    changedAt: row.readWithConverter(notes.updatedAt) as DateTime,
  );
}
