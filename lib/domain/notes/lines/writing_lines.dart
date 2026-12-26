import 'package:terminasks/domain/notes/lines/note_line.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/link_pattern.dart';
import 'package:terminasks/domain/notes/links/links_in_note.dart';

/// The lines of a note as they are written: everything that the field has in
/// [text], brackets included.
///
/// Only a link put away has its address here. Who opens a link of the field
/// reads it from `linksInNote`, which also has the ones written in full.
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
  final link = linkOf(match, marks);
  if (link == null) {
    return [NotePart(whole, NotePartKind.plain)];
  }
  final LinkInNote(:wordStart, :wordEnd, :start, :end) = link;
  if (wordEnd == end) {
    return [NotePart(whole, NotePartKind.link)];
  }
  final text = match.input;
  final isAway = isPutAway(text, link, marks);
  final address = isAway ? link.address : null;
  final wordClose = isAway ? start : match.end;
  return [
    // A mark away from its word has none.
    if (match.start < wordStart) ...[
      NotePart(text.substring(match.start, wordStart), NotePartKind.bracket),
      NotePart(
        text.substring(wordStart, wordEnd),
        NotePartKind.link,
        address: address,
      ),
      NotePart(text.substring(wordEnd, wordClose), NotePartKind.bracket),
    ],
    if (isAway)
      NotePart(
        text.substring(start, end),
        NotePartKind.arrow,
        address: address,
      ),
  ];
}
