import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';

/// Puts the folders and the notes of [book] in [database], in a single
/// transaction, with the dates they have. The [bodies] are their texts, by the
/// id of the note; one that is not there has none.
Future<void> fillNotes(
  AppDatabase database,
  NoteBook book, {
  Map<String, String> bodies = const {},
}) {
  return database.transaction(() async {
    for (final folder in book.folders) {
      await database
          .into(database.noteFoldersTable)
          .insert(
            NoteFolderRow(
              id: folder.id,
              name: folder.name,
              createdAt: folder.createdAt,
              updatedAt: folder.createdAt,
            ),
          );
    }
    for (final note in [
      for (final folder in book.folders) ...book.notesOf(folder.id),
      ...book.loose,
    ]) {
      await database
          .into(database.notesTable)
          .insert(
            NoteRow(
              id: note.id,
              folderId: note.folderId,
              title: note.title,
              body: bodies[note.id] ?? '',
              createdAt: note.createdAt,
              updatedAt: note.changedAt,
            ),
          );
    }
  });
}
