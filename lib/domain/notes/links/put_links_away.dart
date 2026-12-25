import 'package:terminasks/domain/notes/lines/note_edit.dart';
import 'package:terminasks/domain/notes/links/link_marks.dart';
import 'package:terminasks/domain/notes/links/note_length.dart';
import 'package:terminasks/domain/notes/links/written_link.dart';

/// [text] with each of [links] as `[word]` and its mark, and where [caret] is
/// after that.
///
/// They go in order. One stays written when it would make the text pass
/// [limit], or when there is no mark left for it.
NoteEdit putLinksAway(
  String text,
  Iterable<WrittenLink> links,
  LinkMarks marks, {
  required int caret,
  required int limit,
}) {
  final result = StringBuffer();
  var stored = storedLength(text, marks);
  var copied = 0;
  var movedCaret = caret;
  for (final link in links) {
    final written = link.end - link.start;
    // An address alone is saved as `[site](address)`; the others, as they are.
    final growth = link.word.length + link.address.length + 4 - written;
    final fits = growth == 0 || stored + growth <= limit;
    final mark = fits ? marks.markOf(link.address) : null;
    if (mark == null) {
      continue;
    }
    final away = '[${link.word}]$mark';
    result
      ..write(text.substring(copied, link.start))
      ..write(away);
    copied = link.end;
    stored += growth;
    if (caret >= link.end) {
      movedCaret += away.length - written;
    }
  }
  result.write(text.substring(copied));
  return (text: result.toString(), caret: movedCaret);
}
