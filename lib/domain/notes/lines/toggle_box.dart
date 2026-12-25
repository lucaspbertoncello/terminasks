import 'package:terminasks/domain/notes/lines/note_edit.dart';
import 'package:terminasks/domain/notes/lines/note_line_head.dart';
import 'package:terminasks/domain/notes/lines/note_line_kind.dart';

// The box at the start of a line, with or without a space after it: Ctrl+Enter
// turns it either way.
final RegExp _box = RegExp(r'^(\s*)\[([ xX])\]');

// The mark of an item, with the space that tells it is one.
final RegExp _itemMark = RegExp(r'^(\s*)-\s');

/// What Ctrl+Enter does on the line of [caret]: an open box is done, a done one
/// is opened, and an item becomes a box. Null: the line has nothing to turn.
NoteEdit? toggleAtCaret(String text, int caret) {
  final (:start, :end) = lineAround(text, caret);
  final line = text.substring(start, end);
  final turned = _turnedBox(line) ?? _boxedItem(line);
  if (turned == null) {
    return null;
  }
  return (
    text: text.replaceRange(start, end, turned),
    caret: caret + turned.length - line.length,
  );
}

/// [text] with the box that the reading shows on [line], from 0, turned. Null:
/// there is none.
String? toggleBox(String text, int line) {
  final lines = text.split('\n');
  if (line < 0 || line >= lines.length) {
    return null;
  }
  final kind = noteLineHead(lines[line]).kind;
  final turned = kind == NoteLineKind.box || kind == NoteLineKind.done
      ? _turnedBox(lines[line])
      : null;
  if (turned == null) {
    return null;
  }
  lines[line] = turned;
  return lines.join('\n');
}

String? _turnedBox(String line) {
  final box = _box.firstMatch(line);
  if (box == null) {
    return null;
  }
  final inside = box[2] == ' ' ? 'x' : ' ';
  return '${box[1]}[$inside]${line.substring(box.end)}';
}

String? _boxedItem(String line) {
  final mark = _itemMark.firstMatch(line);
  return mark == null ? null : '${mark[1]}[ ] ${line.substring(mark.end)}';
}
