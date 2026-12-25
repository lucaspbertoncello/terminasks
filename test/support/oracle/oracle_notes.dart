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

/// A stretch of a text that is selected; the caret, when it is empty.
typedef EditingSelection = ({int start, int end});

/// What is done in the field of a note, and how today's app is left by it.
///
/// In `shown`, an arrow stands for each address put away. `value` is what is
/// typed or pasted; `copied`, what goes to the clipboard; `message`, what the
/// footer says.
typedef EditingStep = ({
  String step,
  String? value,
  String shown,
  EditingSelection selection,
  String body,
  String? copied,
  String? message,
});

/// A note being written: its body, what is selected in it, and the steps.
typedef EditingCase = ({
  String name,
  String body,
  EditingSelection select,
  List<EditingStep> steps,
});

/// The cases of `note_editing.json`, with the texts that the file shortens
/// written in full.
///
/// Pasting a link that does not fit changes nothing here. Today it goes in, and
/// the note passes the limit.
List<EditingCase> oracleEditingCases() {
  final file = readOracleFile('note_editing.json') as Map<String, Object?>;
  return [
    for (final entry in oracleEntries(file['cases']))
      (
        name: entry['name'] as String,
        body: _inFull(entry['body']),
        select: _selection(entry['select']),
        steps: [
          for (final step in oracleEntries(entry['after']))
            entry['name'] == _linkThatDoesNotFit
                ? _changingNothing(entry, step)
                : _step(step),
        ],
      ),
  ];
}

const String _linkThatDoesNotFit = 'colar um link sem espaço sobrando';

/// The long texts, by how the file shortens them: the beginning, the length and
/// the end.
final Map<String, String> _longTexts = {
  'xxxxx…19990…xxxxxxxxxxxx': 'x' * 19990,
  'xxxxx…20000…xxyyyyyyyyyy': '${'x' * 19990}${'y' * 10}',
  'xxxxx…19992…xxxxxxxxxx a': '${'x' * 19990} a',
};

String _inFull(Object? text) => _longTexts[text] ?? text as String;

EditingSelection _selection(Object? json) {
  final ends = (json as List<Object?>).cast<int>();
  return (start: ends.first, end: ends.last);
}

EditingStep _step(Map<String, Object?> json) => (
  step: json['step'] as String,
  value: json['value'] as String?,
  shown: _inFull(json['shown']),
  selection: _selection(json['selection']),
  body: _inFull(json['body']),
  copied: json['copied'] as String?,
  message: json['message'] as String?,
);

EditingStep _changingNothing(
  Map<String, Object?> entry,
  Map<String, Object?> step,
) => (
  step: step['step'] as String,
  value: step['value'] as String?,
  shown: _inFull(entry['body']),
  selection: _selection(entry['select']),
  body: _inFull(entry['body']),
  copied: null,
  message: null,
);
