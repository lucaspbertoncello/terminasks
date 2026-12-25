/// What waits for a name or an answer in the panel. One at a time.
sealed class NotesPrompt {
  const NotesPrompt();
}

/// The name of a folder is being written.
final class NamingFolder extends NotesPrompt {
  /// The name of the folder [id], or of a new one without it.
  const NamingFolder({this.id});

  /// The folder being renamed; null for a new one.
  final String? id;
}

/// Whether a note is to be deleted is being asked.
final class AskingAboutNote extends NotesPrompt {
  /// Asks about the note [id].
  const AskingAboutNote(this.id);

  /// The note asked about.
  final String id;
}

/// Whether a folder is to be deleted is being asked.
final class AskingAboutFolder extends NotesPrompt {
  /// Asks about the folder [id].
  const AskingAboutFolder(this.id);

  /// The folder asked about.
  final String id;
}
