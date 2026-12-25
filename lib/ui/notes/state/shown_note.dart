import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';

/// The id of the note that [panel] shows, or null when it shows the list. A
/// note that is not in the [book], or a book still to be read, gives place to
/// the list.
String? shownNoteOf(NotesPanelState panel, NoteBook? book) {
  final id = panel.noteId;
  return id == null || book?.find(id) == null ? null : id;
}
