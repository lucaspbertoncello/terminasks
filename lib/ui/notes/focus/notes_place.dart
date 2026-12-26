/// What takes the focus in the panel of the notes.
enum NotesSpot {
  /// `+ nota` of the head.
  addNote,

  /// `+ pasta` of the head.
  addFolder,

  /// `×`.
  close,

  /// `‹`, over an open note.
  back,

  /// The name of a folder.
  folder,

  /// `+ nota` of a folder.
  addNoteIn,

  /// `renomear` of a folder.
  renameFolder,

  /// `excluir` of a folder.
  deleteFolder,

  /// The name of a note.
  note,

  /// `excluir` of a note.
  deleteNote,

  /// The field of the name of a folder.
  folderName,

  /// `manter`, the answer that deletes nothing.
  keep,

  /// The title of the open note.
  title,

  /// The button that says the folder of the open note.
  folderOfNote,

  /// `excluir` of the open note.
  deleteOpenNote,

  /// The text of the open note.
  text,
}

/// A [NotesSpot] and the id of the folder or the note that it is of, or null
/// when it is of none.
typedef NotesPlace = ({NotesSpot spot, String? id});

/// `+ nota` of the head.
const NotesPlace newNotePlace = (spot: NotesSpot.addNote, id: null);

/// The text, where the focus is on an open note.
const NotesPlace openNotePlace = (spot: NotesSpot.text, id: null);

/// The title of the open note, where the focus is on a new one.
const NotesPlace noteTitlePlace = (spot: NotesSpot.title, id: null);

/// The places of the page of a note, which every note has the same.
const Set<NotesPlace> notePagePlaces = {
  openNotePlace,
  noteTitlePlace,
  (spot: NotesSpot.folderOfNote, id: null),
  (spot: NotesSpot.deleteOpenNote, id: null),
  (spot: NotesSpot.keep, id: null),
};
