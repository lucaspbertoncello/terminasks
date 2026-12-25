import 'package:terminasks/domain/notes/lines/note_edit.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';
import 'package:terminasks/domain/notes/links/put_links_away.dart';
import 'package:terminasks/domain/notes/links/written_link.dart';

// The rest of the word of a link put away, and its mark.
final RegExp _restOfWord = RegExp(r'[^\[\]\n]*\](.)');

/// Puts away the links that the caret has left, while one writes.
NoteEdit settleLinks(String text, int caret, LinkMarks marks) => putLinksAway(
  text,
  writtenLinks(text).where((link) => _isLeft(link, text, caret, marks)),
  marks,
  caret: caret,
  limit: maxNoteLength,
);

/// What `continueList` or `toggleAtCaret` gave for [text], settled. Null when
/// it makes the text longer and passes the limit: the key changes nothing.
NoteEdit? settleEdit(String text, NoteEdit edit, LinkMarks marks) =>
    isTooLong(edit.text, before: text, marks: marks)
    ? null
    : settleLinks(edit.text, edit.caret, marks);

bool _isLeft(WrittenLink link, String text, int caret, LinkMarks marks) {
  final (:start, :end, :isAlone, word: _, address: _) = link;
  if (!isAlone) {
    return caret <= start || caret >= end;
  }
  // At its end, one may still be writing it.
  if (caret > start && caret <= end) {
    return false;
  }
  // The `[word](address` that is not closed yet.
  if (start > 0 && text[start - 1] == '(') {
    return false;
  }
  final mark = _restOfWord.matchAsPrefix(text, end)?[1];
  return mark == null || marks.addressOf(mark) == null;
}
