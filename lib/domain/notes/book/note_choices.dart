import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/tasks/chosen_note.dart';

/// What the choice of no note is called.
const String noNoteName = 'nenhuma';

/// [note] as it counts with [book]: none when it points at a note that the book
/// does not have. One that is still to be created is not in it, and counts.
ChosenNote? noteIn(NoteBook book, ChosenNote? note) {
  final isGone = note != null && !note.isNew && book.find(note.id) == null;
  return isGone ? null : note;
}

/// The notes that a task can point at, in the order of the list: the loose
/// ones, then the ones of each folder. A loose one has no folder.
List<({String id, String? folder, String title})> noteChoices(NoteBook book) {
  return [
    for (final note in book.loose)
      (id: note.id, folder: null, title: note.title),
    for (final folder in book.folders)
      for (final note in book.notesOf(folder.id))
        (id: note.id, folder: folder.name, title: note.title),
  ];
}
