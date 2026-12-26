import 'dart:ui';

import 'look_lines.dart';
import 'shown_lines.dart';

/// A letter of a note, and how it is drawn.
typedef NoteLetter = ({String text, Color? ink, int weight, bool isStruck});

/// The text of a note as it is on the screen, read or written: the lines of the
/// screen, the letters of each line of the note, and where its links are.
typedef NoteDrawing = ({
  List<LookLine> lines,
  List<List<NoteLetter>> letters,
  List<LookArea> areas,
});

/// The [lines] of the screen in which the line number [line] of a note is.
Iterable<LookLine> noteLinesOf(int line, List<ShownLine> lines) => [
  for (final (:text, :place) in lines)
    (line: line, text: text, at: place.topLeft, width: place.width),
];
