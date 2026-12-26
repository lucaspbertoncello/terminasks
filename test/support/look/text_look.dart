import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/notes/text/note_box_area.dart';
import 'package:terminasks/ui/notes/text/note_link_area.dart';
import 'package:terminasks/ui/shared/text_areas/render_text_with_areas.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../pixels/compare_colors.dart';
import 'look_lines.dart';
import 'shown_lines.dart';
import 'today_look.dart';
import 'written_text.dart';

// In pixels: a line of today starts at half of one.
const double _placeSlack = 1;

/// A letter and how it is drawn.
typedef _Letter = ({String text, Color? ink, int weight, bool isStruck});

/// Compares the text of the note on the screen with the one of [look] in [tone]:
/// one line for each thing that differs in the lines of the screen, in the
/// letters of each one, and in where the links and the done boxes are. Empty
/// when it looks the same.
///
/// The file has the colors of the dark tone only: in the light one, the color
/// with the same name in the palette is the one of today. An open box is left
/// out: only its mark was measured, and here the whole line is the box.
///
/// Throws an [ArgumentError] when [look] has no text.
List<String> textDifferences(
  WidgetTester tester,
  TodayLook look, {
  required Tone tone,
}) {
  if (look.lines.isEmpty) {
    throw ArgumentError.value(look, 'look', 'It has no text');
  }
  final texts = shownTexts(tester);
  final count = look.lines.last.line + 1;
  if (texts.length != count) {
    return ['the note has ${texts.length} lines, not $count'];
  }
  return [
    ..._lineDifferences(texts, look.lines),
    for (final (index, text) in texts.indexed)
      ?_inkDifference(index, text, look.inks, tone),
    ..._areaDifferences(tester, look.areas),
  ];
}

List<String> _lineDifferences(
  List<RenderTextWithAreas> texts,
  List<LookLine> today,
) {
  final now = [for (final text in texts) ...shownLines(text)];
  if (now.length != today.length) {
    return ['the screen has ${now.length} lines, not ${today.length}'];
  }
  return [
    for (final (index, (:text, :place)) in now.indexed)
      if (today[index] case final line)
        if (text != line.text)
          'line $index is "$text", not "${line.text}"'
        else if (!_isNear(place.topLeft, line.at) ||
            !_isClose(place.width, line.width))
          'line $index is at $place, not at ${line.at} and ${line.width} wide',
  ];
}

String? _inkDifference(
  int index,
  RenderTextWithAreas text,
  List<LookInk> inks,
  Tone tone,
) {
  final today = [
    for (final LookInk(:text, :ink, :weight, :isStruck) in inks.where(
      (ink) => ink.line == index,
    ))
      for (final letter in text.split(''))
        (
          text: letter,
          ink: _inkIn(tone, ink),
          weight: weight,
          isStruck: isStruck,
        ),
  ];
  final now = _lettersOf(text);
  if (now.length != today.length) {
    return 'line $index has ${now.length} letters, not ${today.length}';
  }
  for (final (at, letter) in now.indexed) {
    if (!_isSame(letter, today[at])) {
      return 'the letter $at of line $index is $letter, not ${today[at]}';
    }
  }
  return null;
}

List<_Letter> _lettersOf(RenderTextWithAreas text) => [
  for (final run in runsIn(text.text, text))
    for (final letter in run.text.split(''))
      (
        text: letter,
        ink: run.style.color,
        weight: (run.style.fontWeight ?? FontWeight.normal).value,
        isStruck: (run.style.decoration ?? TextDecoration.none).contains(
          TextDecoration.lineThrough,
        ),
      ),
];

bool _isSame(_Letter now, _Letter today) {
  final (ink, inkToday) = (now.ink, today.ink);
  return now.text == today.text &&
      now.weight == today.weight &&
      now.isStruck == today.isStruck &&
      ink != null &&
      inkToday != null &&
      isCloseColor(ink, inkToday, 1);
}

/// The color [dark] of the dark tone as it is in [tone]. Null when it is none of
/// the ones that a text has.
Color? _inkIn(Tone tone, Color dark) {
  List<Color> named(Tone tone) {
    final TerminalColors(:accent, :fg, :fg3, :green) = clayPalette(tone);
    return [accent, fg, fg3, green];
  }

  final index = named(Tone.dark).indexOf(dark);
  return index < 0 ? null : named(tone)[index];
}

List<String> _areaDifferences(WidgetTester tester, List<LookArea> areas) {
  final now = [
    for (final element in find.byType(NoteLinkArea).evaluate())
      if (element.widget case NoteLinkArea(:final word))
        ('link', word, element),
    for (final element in find.byType(NoteBoxArea).evaluate())
      if (element.widget case NoteBoxArea(isDone: true))
        ('box', '[x]', element),
  ];
  final today = areas.where((area) => area.text != '[ ]').toList();
  if (now.length != today.length) {
    return ['there are ${now.length} areas, not ${today.length}'];
  }
  return [
    for (final (index, (kind, text, element)) in now.indexed)
      if (today[index] case final area)
        if (tester.getRect(find.byElementPredicate((it) => it == element))
            case final rect
            when (kind, text) != (area.kind, area.text) ||
                !_isNear(rect.topLeft, area.rect.topLeft) ||
                !_isNear(rect.bottomRight, area.rect.bottomRight))
          'the $kind $text is at $rect, not the ${area.kind} ${area.text} at '
              '${area.rect}',
  ];
}

bool _isNear(Offset one, Offset other) {
  return _isClose(one.dx, other.dx) && _isClose(one.dy, other.dy);
}

bool _isClose(double one, double other) {
  return (one - other).abs() <= _placeSlack + precisionErrorTolerance;
}
