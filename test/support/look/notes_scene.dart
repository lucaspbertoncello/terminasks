import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';

import '../oracle/oracle_file.dart';

/// The notes that today's app was showing when it was measured: the [book] of
/// most states, the [many] of the one that scrolls, the text of each note by its
/// id, and the [long] text.
typedef NotesScene = ({
  DateTime now,
  NoteBook book,
  NoteBook many,
  Map<String, String> bodies,
  String long,
});

// The file has no date for some notes, and ours always have one.
final DateTime _undated = DateTime(2026, 12, 15, 9);

/// Reads the scene of `notes_look.json`.
NotesScene notesScene() {
  final file = readOracleFile('notes_look.json') as Map<String, Object?>;
  final book = file['book'] as Map<String, Object?>;
  final many = file['many'] as Map<String, Object?>;
  return (
    now: DateTime.parse(file['now'] as String),
    book: sceneBook(book),
    many: sceneBook(many),
    bodies: {...sceneBodies(book), ...sceneBodies(many)},
    long: file['long'] as String,
  );
}

/// The text of each note of the book written in [json], by its id.
Map<String, String> sceneBodies(Map<String, Object?> json) {
  return {
    for (final note in oracleEntries(json['notes']))
      note['id'] as String: note['body'] as String,
  };
}

/// The book written in [json], an object with `folders` and `notes`, as the
/// ones of the scenes.
NoteBook sceneBook(Map<String, Object?> json) {
  return NoteBook(
    folders: [
      for (final folder in oracleEntries(json['folders']))
        NoteFolder(
          id: folder['id'] as String,
          name: folder['name'] as String,
          createdAt: _undated,
        ),
    ],
    notes: [for (final note in oracleEntries(json['notes'])) _note(note)],
  );
}

Note _note(Map<String, Object?> json) {
  final written = json['changedAt'] as String?;
  final changedAt = written == null ? _undated : DateTime.parse(written);
  return Note(
    id: json['id'] as String,
    title: json['title'] as String,
    folderId: json['folderId'] as String?,
    createdAt: changedAt,
    changedAt: changedAt,
  );
}
