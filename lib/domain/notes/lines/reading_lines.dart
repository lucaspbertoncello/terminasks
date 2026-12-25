import 'package:terminasks/domain/notes/lines/note_line.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';
import 'package:terminasks/domain/notes/links/written_link.dart';

/// The lines of a note as they are read: only the word of each link in [body].
List<NoteLine> readingLines(String body) => noteLinesOf(body, _partsOf);

Iterable<NotePart> _partsOf(String text) sync* {
  var told = 0;
  for (final link in writtenLinks(text)) {
    yield NotePart(text.substring(told, link.start), NotePartKind.plain);
    yield NotePart(link.word, NotePartKind.link, address: link.address);
    told = link.end;
  }
  yield NotePart(text.substring(told), NotePartKind.plain);
}
