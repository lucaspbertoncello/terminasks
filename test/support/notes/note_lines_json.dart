import 'package:terminasks/domain/notes/lines/note_line.dart';
import 'package:terminasks/domain/notes/lines/note_part.dart';

import '../oracle/oracle_file.dart';

/// [lines] written as in `note_rules.json`, to compare with [todayNoteLines].
List<Object?> noteLinesJson(List<NoteLine> lines) => [
  for (final (:kind, :parts) in lines)
    {
      'kind': kind.name,
      'parts': [
        for (final NotePart(:text, :kind, :address) in parts)
          [kind == NotePartKind.arrow ? '↗' : text, kind.name, ?address],
      ],
    },
];

/// The lines of [json], from `note_rules.json`, with our name for the mark of a
/// line: the file tells the box apart when it is read.
List<Object?> todayNoteLines(Object? json) => [
  for (final line in oracleEntries(json))
    {
      'kind': line['kind'],
      'parts': [
        for (final part
            in (line['parts'] as List<Object?>).cast<List<Object?>>())
          [
            part[0],
            part[1] == 'mark' || part[1] == 'box' ? 'lineMark' : part[1],
            ...part.skip(2),
          ],
      ],
    },
];
