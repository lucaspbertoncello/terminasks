import 'package:flutter/foundation.dart';

/// What waits for a name or an answer in the panel. One at a time.
@immutable
sealed class NotesPrompt {
  const NotesPrompt();
}

/// The name of a folder is being written.
final class NamingFolder extends NotesPrompt {
  /// The name of the folder [id], or of a new one without it.
  const NamingFolder({this.id});

  /// The folder being renamed; null for a new one.
  final String? id;

  @override
  bool operator ==(Object other) => other is NamingFolder && other.id == id;

  @override
  int get hashCode => Object.hash(NamingFolder, id);
}

/// Whether a note is to be deleted is being asked.
final class AskingAboutNote extends NotesPrompt {
  /// Asks about the note [id].
  const AskingAboutNote(this.id);

  /// The note asked about.
  final String id;

  @override
  bool operator ==(Object other) => other is AskingAboutNote && other.id == id;

  @override
  int get hashCode => Object.hash(AskingAboutNote, id);
}

/// Whether a folder is to be deleted is being asked.
final class AskingAboutFolder extends NotesPrompt {
  /// Asks about the folder [id].
  const AskingAboutFolder(this.id);

  /// The folder asked about.
  final String id;

  @override
  bool operator ==(Object other) {
    return other is AskingAboutFolder && other.id == id;
  }

  @override
  int get hashCode => Object.hash(AskingAboutFolder, id);
}

/// Whether the note that is open is to be deleted is being asked, in its page.
final class AskingAboutOpenNote extends NotesPrompt {
  /// Asks about the open note, whichever it is.
  const AskingAboutOpenNote();

  @override
  bool operator ==(Object other) => other is AskingAboutOpenNote;

  @override
  int get hashCode => (AskingAboutOpenNote).hashCode;
}
