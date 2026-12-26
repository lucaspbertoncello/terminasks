import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/text/note_box_area.dart';
import 'package:terminasks/ui/notes/text/note_link_area.dart';
import 'package:terminasks/ui/shared/text_areas/render_text_with_areas.dart';

import 'look_lines.dart';
import 'note_drawing.dart';
import 'shown_lines.dart';
import 'written_text.dart';

/// The note that is read on the screen. An open box is left out: only its mark
/// was measured in today's app, and here the whole line is the box.
NoteDrawing drawnReading(WidgetTester tester) {
  final texts = shownTexts(tester);
  return (
    lines: [
      for (final (index, text) in texts.indexed)
        ...noteLinesOf(index, shownLines(text)),
    ],
    letters: [for (final text in texts) _lettersOf(text)],
    areas: [
      for (final element in find.byType(NoteLinkArea).evaluate())
        if (element.widget case NoteLinkArea(:final word))
          _areaAt(tester, 'link', word, element),
      for (final element in find.byType(NoteBoxArea).evaluate())
        if (element.widget case NoteBoxArea(isDone: true))
          _areaAt(tester, 'box', '[x]', element),
    ],
  );
}

LookArea _areaAt(
  WidgetTester tester,
  String kind,
  String text,
  Element element,
) {
  final place = find.byElementPredicate((it) => it == element);
  return (kind: kind, text: text, rect: tester.getRect(place));
}

List<NoteLetter> _lettersOf(RenderTextWithAreas text) => [
  for (final run in runsIn(text.text, text))
    for (final letter in run.text.split(''))
      (
        text: letter,
        ink: run.style.color,
        weight: (run.style.fontWeight ?? FontWeight.normal).value,
        isStruck: isStruck(run.style),
      ),
];

/// Whether [style] has a line across its letters.
bool isStruck(TextStyle style) {
  return (style.decoration ?? TextDecoration.none).contains(
    TextDecoration.lineThrough,
  );
}
