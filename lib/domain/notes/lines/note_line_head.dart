import 'package:terminasks/domain/notes/lines/note_line_kind.dart';

/// How a line begins: the spaces, then its mark. For a text, 0 and 0.
typedef NoteLineHead = ({NoteLineKind kind, int indent, int markLength});

// Not `trimLeft`, which also takes a character that is no space to the browser.
final RegExp _indent = RegExp(r'\s*');

// A mark is one only before a space or at the end of the line.
final Map<NoteLineKind, RegExp> _marks = {
  NoteLineKind.topic: RegExp(r'\$(?=\s|$)'),
  NoteLineKind.done: RegExp(r'\[[xX]\](?=\s|$)'),
  NoteLineKind.box: RegExp(r'\[ \](?=\s|$)'),
  NoteLineKind.item: RegExp(r'-(?=\s|$)'),
  NoteLineKind.aside: RegExp(r'(?:#|//)(?=\s|$)'),
};

/// The kind of [line], which has no line break, and where its mark is.
NoteLineHead noteLineHead(String line) {
  final indent = _indent.matchAsPrefix(line)?.end ?? 0;
  for (final MapEntry(key: kind, value: pattern) in _marks.entries) {
    final mark = pattern.matchAsPrefix(line, indent);
    if (mark != null) {
      return (kind: kind, indent: indent, markLength: mark.end - indent);
    }
  }
  return (kind: NoteLineKind.text, indent: 0, markLength: 0);
}
