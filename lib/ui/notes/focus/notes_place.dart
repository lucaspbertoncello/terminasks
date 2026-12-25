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
}

/// A [NotesSpot] and the id of the folder or the note that it is of, or null
/// when it is of none.
typedef NotesPlace = ({NotesSpot spot, String? id});

/// `+ nota` of the head.
const NotesPlace newNotePlace = (spot: NotesSpot.addNote, id: null);

/// `‹`, where the focus is on an open note.
const NotesPlace openNotePlace = (spot: NotesSpot.back, id: null);
