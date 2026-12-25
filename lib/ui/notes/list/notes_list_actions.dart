import 'package:terminasks/ui/notes/list/notes_prompt.dart';

/// What the list asks for.
abstract interface class NotesListActions {
  /// Shows the note [id].
  void openNote(String id);

  /// Shuts the folder [id] when it is open, and opens it when it is shut.
  void toggleFolder(String id);

  /// Creates a note in [folderId], or at the root without it.
  void addNote({String? folderId});

  /// Gives [name], as it was written, to the folder of the field.
  void saveFolderName(String name);

  /// Deletes the note [id], which was asked about.
  void deleteNote(String id);

  /// Deletes the folder [id], which was asked about.
  void deleteFolder(String id);

  /// Opens a question or a field; null closes the one that is open.
  void ask(NotesPrompt? prompt);
}
