import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/link_pattern.dart';

/// The most letters of a note, counted as it is saved: with its addresses.
const int maxNoteLength = 20000;

/// The length of [text] with each address written back, as the database counts
/// it.
int storedLength(String text, LinkMarks marks) {
  var length = text.length;
  for (final match in markPattern.allMatches(text)) {
    final address = marks.addressOf(match[0] ?? '');
    // The two parentheses come in, and the mark goes out.
    length += address == null ? 0 : address.length + 1;
  }
  return length;
}

/// How many letters fit in the place of what is between [start] and [end].
/// Less than zero when the rest of [text] already passes the limit.
int roomBetween(
  String text, {
  required int start,
  required int end,
  required LinkMarks marks,
}) =>
    maxNoteLength -
    storedLength(text.substring(0, start), marks) -
    storedLength(text.substring(end), marks);

/// Whether the change from [before] to [after] is refused by the limit: a note
/// that passes it may only get shorter.
bool isTooLong(
  String after, {
  required String before,
  required LinkMarks marks,
}) {
  final length = storedLength(after, marks);
  return length > maxNoteLength && length > storedLength(before, marks);
}
