import 'package:terminasks/domain/notes/lines/note_line.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/domain/notes/links/link_address.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/link_pattern.dart';

/// The lines of a note as they are written: everything that the field has in
/// [text], brackets included.
///
/// Only a link put away has its address: one written in full opens nothing.
List<NoteLine> writingLines(String text, LinkMarks marks) =>
    noteLinesOf(text, (rest) => _partsOf(rest, marks));

Iterable<NotePart> _partsOf(String text, LinkMarks marks) sync* {
  var told = 0;
  for (final match in fieldLinkPattern.allMatches(text)) {
    yield NotePart(text.substring(told, match.start), NotePartKind.plain);
    yield* _partsOfLink(match, marks);
    told = match.end;
  }
  yield NotePart(text.substring(told), NotePartKind.plain);
}

List<NotePart> _partsOfLink(RegExpMatch match, LinkMarks marks) {
  final whole = match[0] ?? '';
  final alone = match.namedGroup('alone');
  if (alone != null) {
    return [NotePart(alone, NotePartKind.link)];
  }
  final word = match.namedGroup('word');
  final written = match.namedGroup('address');
  if (word != null && written != null) {
    return isOpenable(written)
        ? _linkParts(word, ']($written)')
        : [NotePart(whole, NotePartKind.plain)];
  }
  final mark = match.namedGroup('mark') ?? whole;
  final address = marks.addressOf(mark);
  if (address == null) {
    return [NotePart(whole, NotePartKind.plain)];
  }
  final kept = match.namedGroup('kept');
  return [
    if (kept != null) ..._linkParts(kept, ']', address: address),
    NotePart(mark, NotePartKind.arrow, address: address),
  ];
}

List<NotePart> _linkParts(String word, String end, {String? address}) => [
  const NotePart('[', NotePartKind.bracket),
  NotePart(word, NotePartKind.link, address: address),
  NotePart(end, NotePartKind.bracket),
];
