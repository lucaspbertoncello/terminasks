import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';

import '../look/notes_scene.dart';

List<Note> _notesOf(NoteBook book) => [
  for (final folder in book.folders) ...book.notesOf(folder.id),
  ...book.loose,
];

/// The book of the scene without the note [id].
NoteBook sceneWithout(String id) {
  final book = notesScene().book;
  return NoteBook(
    folders: book.folders,
    notes: _notesOf(book).where((note) => note.id != id),
  );
}

/// The book of the scene with the note [id] as it is born, at the root.
NoteBook sceneWithNew(String id) {
  final (:book, :now, bodies: _, long: _, many: _) = notesScene();
  return NoteBook(
    folders: book.folders,
    notes: [
      ..._notesOf(book),
      Note(
        id: id,
        title: 'sem título',
        folderId: null,
        createdAt: now,
        changedAt: now,
      ),
    ],
  );
}
