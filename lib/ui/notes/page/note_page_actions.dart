/// What the page of the open note asks for.
abstract interface class NotePageActions {
  /// Hears the title at each letter, as it is typed.
  void changeTitle(String title);

  /// Goes on from the title to the end of the text, to write it.
  void write();

  /// Goes from the title to the text, to read it.
  void read();

  /// Takes the note to the folder [folderId], or to the root when it is null.
  void move(String? folderId);

  /// Opens the question about deleting the note, or closes it.
  void ask({required bool isAsking});

  /// Deletes the note.
  void delete();
}
