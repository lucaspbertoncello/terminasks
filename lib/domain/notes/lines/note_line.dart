import 'package:terminasks/domain/notes/lines/note_line_head.dart';
import 'package:terminasks/domain/notes/lines/note_line_kind.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';

/// A line of a note: what it is, and its parts in order.
typedef NoteLine = ({NoteLineKind kind, List<NotePart> parts});

/// The lines of [text], each with its mark apart. What comes after the mark is
/// told by [partsOf].
List<NoteLine> noteLinesOf(
  String text,
  Iterable<NotePart> Function(String text) partsOf,
) => [for (final line in text.split('\n')) _noteLineOf(line, partsOf)];

NoteLine _noteLineOf(
  String line,
  Iterable<NotePart> Function(String text) partsOf,
) {
  final (:kind, :indent, :markLength) = noteLineHead(line);
  final markEnd = indent + markLength;
  final parts = _joined([
    NotePart(line.substring(0, indent), NotePartKind.plain),
    NotePart(line.substring(indent, markEnd), NotePartKind.lineMark),
    ...partsOf(line.substring(markEnd)),
  ]);
  return (kind: kind, parts: parts);
}

/// [parts] without the empty ones, and with the plain ones that are side by
/// side as one.
List<NotePart> _joined(List<NotePart> parts) {
  final joined = <NotePart>[];
  for (final part in parts) {
    if (part.text.isEmpty) {
      continue;
    }
    final last = joined.lastOrNull;
    if (part.kind == NotePartKind.plain && last?.kind == NotePartKind.plain) {
      joined.last = NotePart('${last?.text}${part.text}', NotePartKind.plain);
    } else {
      joined.add(part);
    }
  }
  return joined;
}
