import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';
import 'package:terminasks/ui/notes/state/shown_note.dart';

/// Where the focus goes when the open panel goes [from] one state [to] another,
/// with the notes of [book]. Null when it stays where it is.
NotesPlace? placeAfter(
  NotesPanelState from,
  NotesPanelState to, {
  required NoteBook book,
}) {
  final note = shownNoteOf(to, book);
  if (!from.isOpen) {
    return note == null ? newNotePlace : openNotePlace;
  }
  if (note != shownNoteOf(from, book)) {
    return note == null ? firstRowOf(book) : openNotePlace;
  }
  if (to.prompt == from.prompt) {
    return null;
  }
  return switch ((from.prompt, to.prompt)) {
    (_, final prompt?) => _placeOfAnswer(prompt),
    (final prompt?, null) => _placeOfAsker(prompt, to, book),
    (null, null) => null,
  };
}

/// Where the focus of [panel] goes when its notes go [from] one book [to]
/// another: the open note may have come or gone. Null when it stays where it is.
NotesPlace? placeAfterBook(
  NoteBook from,
  NoteBook to, {
  required NotesPanelState panel,
}) {
  final note = shownNoteOf(panel, to);
  if (note == shownNoteOf(panel, from)) {
    return null;
  }
  return note == null ? firstRowOf(to) : openNotePlace;
}

/// The first row of the list of [book], or `+ nota` when it has none.
NotesPlace firstRowOf(NoteBook book) {
  if (book.folders.firstOrNull case final folder?) {
    return (spot: NotesSpot.folder, id: folder.id);
  }
  if (book.loose.firstOrNull case final note?) {
    return (spot: NotesSpot.note, id: note.id);
  }
  return newNotePlace;
}

NotesPlace _placeOfAnswer(NotesPrompt prompt) {
  return switch (prompt) {
    NamingFolder(:final id) => (spot: NotesSpot.folderName, id: id),
    AskingAboutNote(:final id) ||
    AskingAboutFolder(:final id) => (spot: NotesSpot.keep, id: id),
  };
}

NotesPlace _placeOfAsker(
  NotesPrompt prompt,
  NotesPanelState panel,
  NoteBook book,
) {
  return switch (prompt) {
    NamingFolder(id: null) => (spot: NotesSpot.addFolder, id: null),
    NamingFolder(:final id) => (spot: NotesSpot.renameFolder, id: id),
    AskingAboutNote(:final id) => _placeOfNoteAsker(id, panel, book),
    AskingAboutFolder(:final id) => (spot: NotesSpot.deleteFolder, id: id),
  };
}

/// The button that asked about the note [id], or its folder when that is shut:
/// the button is not on the screen then, and would be awaited for good.
NotesPlace _placeOfNoteAsker(String id, NotesPanelState panel, NoteBook book) {
  final folder = book.find(id)?.folderId;
  return folder != null && panel.foldedFolders.contains(folder)
      ? (spot: NotesSpot.folder, id: folder)
      : (spot: NotesSpot.deleteNote, id: id);
}
