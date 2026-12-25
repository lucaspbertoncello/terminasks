import 'package:terminasks/domain/notes/lines/note_edit.dart';
import 'package:terminasks/domain/notes/lines/note_line_head.dart';
import 'package:terminasks/domain/notes/lines/note_line_kind.dart';

final RegExp _onlySpaces = RegExp(r'^\s*$');

/// What Enter does at the end of an item or a box: it starts another one, or,
/// on an empty one, it ends the list. Null: a common line break.
///
/// Asked only with no selection, with the caret at [caret].
NoteEdit? continueList(String text, int caret) {
  final (:start, :end) = lineAround(text, caret);
  if (caret != end) {
    return null;
  }
  final line = text.substring(start, end);
  final (:kind, :indent, :markLength) = noteLineHead(line);
  final mark = switch (kind) {
    NoteLineKind.item => '-',
    NoteLineKind.box || NoteLineKind.done => '[ ]',
    NoteLineKind.text || NoteLineKind.topic || NoteLineKind.aside => null,
  };
  final markEnd = indent + markLength;
  // A mark with no space after it is not yet the start of a list.
  if (mark == null || markEnd == line.length) {
    return null;
  }
  if (_onlySpaces.hasMatch(line.substring(markEnd + 1))) {
    return (text: text.replaceRange(start, end, ''), caret: start);
  }
  final lead = '\n${line.substring(0, indent)}$mark ';
  return (
    text: text.replaceRange(caret, caret, lead),
    caret: caret + lead.length,
  );
}
