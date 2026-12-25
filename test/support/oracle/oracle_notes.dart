import 'package:terminasks/domain/notes/book/note.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/book/note_folder.dart';
import 'package:terminasks/domain/notes/lines/note_edit.dart';

import 'oracle_file.dart';

/// The answers of today's app about the notes, under [key] of
/// `note_rules.json`.
Object? oracleNoteRules(String key) {
  final file = readOracleFile('note_rules.json') as Map<String, Object?>;
  return file[key];
}

/// The book written in [json], an object with `folders` and `notes`.
///
/// The file has no dates: everything in it was born and changed at once.
NoteBook oracleNoteBook(Object? json) {
  final fields = json as Map<String, Object?>;
  final at = DateTime.utc(2026, 12, 25);
  return NoteBook(
    folders: [
      for (final folder in oracleEntries(fields['folders']))
        NoteFolder(
          id: folder['id'] as String,
          name: folder['name'] as String,
          createdAt: at,
        ),
    ],
    notes: [
      for (final note in oracleEntries(fields['notes']))
        Note(
          id: note['id'] as String,
          title: note['title'] as String,
          folderId: note['folderId'] as String?,
          createdAt: at,
          changedAt: at,
        ),
    ],
  );
}

/// The change written in [json], an object with `text` and `caret`, or null when
/// today's app changes nothing.
NoteEdit? oracleNoteEdit(Object? json) {
  if (json == null) {
    return null;
  }
  final fields = json as Map<String, Object?>;
  return (text: fields['text'] as String, caret: fields['caret'] as int);
}
