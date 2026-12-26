import 'package:terminasks/domain/notes/links/link_address.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/link_pattern.dart';

/// A link of a text: where its word is, which is the address itself when it is
/// written alone; where its address or its arrow is; and the address.
///
/// An arrow away from its word has an empty one, right before it.
typedef LinkInNote = ({
  int wordStart,
  int wordEnd,
  int start,
  int end,
  String address,
});

/// The links of [text], put away or written in full, in order.
List<LinkInNote> linksInNote(String text, LinkMarks marks) => [
  for (final match in fieldLinkPattern.allMatches(text)) ?linkOf(match, marks),
];

/// Whether the address of [link] is behind an arrow in [text], and not written.
bool isPutAway(String text, LinkInNote link, LinkMarks marks) =>
    marks.addressOf(text.substring(link.start, link.end)) != null;

/// The link that [match] of [fieldLinkPattern] is, or null when it opens
/// nothing.
LinkInNote? linkOf(RegExpMatch match, LinkMarks marks) {
  final RegExpMatch(:start, :end) = match;
  final alone = match.namedGroup('alone');
  if (alone != null) {
    return (
      wordStart: start,
      wordEnd: end,
      start: start,
      end: end,
      address: alone,
    );
  }
  final word = match.namedGroup('word');
  final written = match.namedGroup('address');
  if (word == null || written == null) {
    return _keptLink(match, marks);
  }
  return isOpenable(written)
      ? (
          wordStart: start + 1,
          wordEnd: start + 1 + word.length,
          start: end - 1 - written.length,
          end: end - 1,
          address: written,
        )
      : null;
}

LinkInNote? _keptLink(RegExpMatch match, LinkMarks marks) {
  final address = marks.addressOf(match.namedGroup('mark') ?? match[0] ?? '');
  if (address == null) {
    return null;
  }
  final word = match.namedGroup('kept');
  final arrow = match.end - 1;
  return (
    wordStart: word == null ? arrow : match.start + 1,
    wordEnd: word == null ? arrow : match.start + 1 + word.length,
    start: arrow,
    end: match.end,
    address: address,
  );
}
