import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/links_in_note.dart';

/// Takes the address of [link] back out in [text], between `( )`, and tells
/// where it is, to be selected. One that is already written stays as it is.
({String text, int start, int end}) openLink(
  String text,
  LinkInNote link,
  LinkMarks marks,
) {
  final LinkInNote(:start, :end, :address) = link;
  if (!isPutAway(text, link, marks)) {
    return (text: text, start: start, end: end);
  }
  return (
    text: text.replaceRange(start, end, '($address)'),
    start: start + 1,
    end: start + 1 + address.length,
  );
}
