import 'package:terminasks/domain/notes/lines/note_edit.dart';
import 'package:terminasks/domain/notes/links/incoming_text.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';
import 'package:terminasks/domain/notes/links/settle_links.dart';
import 'package:terminasks/domain/shared/plain_text/cut_text.dart';

/// Writes [inserted] over the selection, from [start] to [end]: cut to what
/// fits, then settled.
///
/// Null when it is not empty and nothing of it fits: the text and the selection
/// stay. With nothing to insert it erases, which puts no link away.
NoteEdit? typeInNote(
  String text, {
  required int start,
  required int end,
  required String inserted,
  required LinkMarks marks,
}) {
  if (inserted.isEmpty) {
    return (text: text.replaceRange(start, end, ''), caret: start);
  }
  final room = roomBetween(text, start: start, end: end, marks: marks);
  final fitting = cutText(incomingText(inserted, marks), room);
  if (fitting.isEmpty) {
    return null;
  }
  return settleLinks(
    text.replaceRange(start, end, fitting),
    start + fitting.length,
    marks,
  );
}
