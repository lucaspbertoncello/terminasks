import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';

/// Where the focus goes when the row of [place] leaves the list of [book]: the
/// row below it, the one above, or `+ nota` when there is no other.
///
/// The notes of a folder of [foldedFolders] are not rows. A folder that leaves
/// takes its notes out of its place, so the row below it is the one after them.
NotesPlace neighbourPlace(
  NoteBook book, {
  required Set<String> foldedFolders,
  required NotesPlace place,
}) {
  final rows = <NotesPlace>[
    for (final folder in book.folders) ...[
      (spot: NotesSpot.folder, id: folder.id),
      if (!foldedFolders.contains(folder.id) &&
          place != (spot: NotesSpot.folder, id: folder.id))
        for (final note in book.notesOf(folder.id))
          (spot: NotesSpot.note, id: note.id),
    ],
    for (final note in book.loose) (spot: NotesSpot.note, id: note.id),
  ];
  final at = rows.indexOf(place);
  if (at + 1 < rows.length) {
    return rows[at + 1];
  }
  return at > 0 ? rows[at - 1] : newNotePlace;
}
