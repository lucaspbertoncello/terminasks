import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_state.dart';
import 'package:terminasks/ui/notes/state/shown_note.dart';

/// What decides what the panel shows: its state and the notes there are.
typedef NotesView = ({NotesPanelState panel, NoteBook book});

/// Where the focus goes when the panel, which is open now, goes [from] one view
/// [to] another. Null when it stays where it is.
NotesPlace? placeAfter(NotesView from, NotesView to) {
  final note = shownNoteOf(to.panel, to.book);
  if (!from.panel.isOpen) {
    return note == null ? newNotePlace : openNotePlace;
  }
  if (note != shownNoteOf(from.panel, from.book)) {
    return note == null ? firstRowOf(to.book) : openNotePlace;
  }
  // Asked for again, the open note takes the focus back.
  if (to.panel.openings != from.panel.openings) {
    return note == null ? null : openNotePlace;
  }
  if (to.panel.prompt == from.panel.prompt) {
    return null;
  }
  return switch ((from.panel.prompt, to.panel.prompt)) {
    (_, final prompt?) => _placeOfAnswer(prompt),
    (final prompt?, null) => _placeOfAsker(prompt, to),
    (null, null) => null,
  };
}

/// The first row of the list of [book], or `+ nota` when it has none. The note
/// [without], which is on its way out of the book, does not count.
NotesPlace firstRowOf(NoteBook book, {String? without}) {
  if (book.folders.firstOrNull case final folder?) {
    return (spot: NotesSpot.folder, id: folder.id);
  }
  final loose = book.loose.where((note) => note.id != without);
  if (loose.firstOrNull case final note?) {
    return (spot: NotesSpot.note, id: note.id);
  }
  return newNotePlace;
}

NotesPlace _placeOfAnswer(NotesPrompt prompt) {
  return switch (prompt) {
    NamingFolder(:final id) => (spot: NotesSpot.folderName, id: id),
    AskingAboutNote(:final id) ||
    AskingAboutFolder(:final id) => (spot: NotesSpot.keep, id: id),
    AskingAboutOpenNote() => (spot: NotesSpot.keep, id: null),
  };
}

NotesPlace _placeOfAsker(NotesPrompt prompt, NotesView view) {
  return switch (prompt) {
    NamingFolder(id: null) => (spot: NotesSpot.addFolder, id: null),
    NamingFolder(:final id) => (spot: NotesSpot.renameFolder, id: id),
    AskingAboutNote(:final id) => _placeOfNoteAsker(id, view),
    AskingAboutFolder(:final id) => (spot: NotesSpot.deleteFolder, id: id),
    AskingAboutOpenNote() => (spot: NotesSpot.deleteOpenNote, id: null),
  };
}

/// The button that asked about the note [id], or its folder when that is shut:
/// the button is not on the screen then, and would be awaited for good.
NotesPlace _placeOfNoteAsker(String id, NotesView view) {
  final folder = view.book.find(id)?.folderId;
  return folder != null && view.panel.foldedFolders.contains(folder)
      ? (spot: NotesSpot.folder, id: folder)
      : (spot: NotesSpot.deleteNote, id: id);
}
