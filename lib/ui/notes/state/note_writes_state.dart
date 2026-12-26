import 'package:flutter/foundation.dart';
import 'package:terminasks/ui/notes/panel/note_save_status.dart';

/// What the screen shows of the saving of the notes.
@immutable
final class NoteWritesState {
  /// Creates the state. Without anything, nothing was written yet.
  const NoteWritesState({
    this.status = NoteSaveStatus.none,
    this.titles = const {},
  });

  /// How the saving goes.
  final NoteSaveStatus status;

  /// The last title written in each note, by its id, as it was typed. It stays
  /// after it is saved: until the database tells of it, the book has the old
  /// one.
  final Map<String, String> titles;

  @override
  bool operator ==(Object other) {
    return other is NoteWritesState &&
        other.status == status &&
        mapEquals(other.titles, titles);
  }

  @override
  int get hashCode => Object.hash(
    status,
    Object.hashAllUnordered(titles.keys),
    Object.hashAllUnordered(titles.values),
  );
}
