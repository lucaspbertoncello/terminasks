import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../input/write_in_note.dart';
import '../pixels/compare_colors.dart';
import 'drawn_field.dart';
import 'drawn_reading.dart';
import 'look_lines.dart';
import 'note_drawing.dart';
import 'today_look.dart';

// In pixels: a line of today starts at half of one.
const double _placeSlack = 1;

// What today's app has, without any ink, in the place of an address that was put
// away, and what is drawn over it there and written here.
const String _markToday = '¤';
const String _arrow = '↗';

/// Compares the text of the note on the screen, read or written, with the one of
/// [look] in [tone]: one line for each thing that differs in the lines of the
/// screen, in the letters of each one, and in where the links, the arrows and
/// the done boxes are. Empty when it looks the same.
///
/// The file has the colors of the dark tone only: in the light one, the color
/// with the same name in the palette is the one of today.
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
  final now = noteField.evaluate().isEmpty
      ? drawnReading(tester)
      : drawnField(tester);
  final count = look.lines.last.line + 1;
  if (now.letters.length != count) {
    return ['the note has ${now.letters.length} lines, not $count'];
  }
  return [
    ..._lineDifferences(now.lines, look.lines),
    for (final (index, letters) in now.letters.indexed)
      ?_inkDifference(index, letters, _lettersToday(index, look.inks, tone)),
    ..._areaDifferences(now.areas, look.areas),
  ];
}

List<String> _lineDifferences(List<LookLine> now, List<LookLine> today) {
  if (now.length != today.length) {
    return ['the screen has ${now.length} lines, not ${today.length}'];
  }
  return [
    for (final (index, line) in now.indexed)
      if (today[index] case LookLine(:final text, :final at, :final width))
        if (line.text != _withArrows(text))
          'line $index is "${line.text}", not "$text"'
        else if (!_isNear(line.at, at) || !_isClose(line.width, width))
          'line $index is at ${line.at} and ${line.width} wide, not at $at '
              'and $width wide',
  ];
}

String _withArrows(String today) => today.replaceAll(_markToday, _arrow);

String? _inkDifference(
  int index,
  List<NoteLetter> now,
  List<NoteLetter> today,
) {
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

/// The letters of the line number [line] of today, in the colors of [tone].
List<NoteLetter> _lettersToday(int line, List<LookInk> inks, Tone tone) => [
  for (final LookInk(:text, :ink, :weight, :isStruck) in inks.where(
    (ink) => ink.line == line,
  ))
    for (final letter in text.split(''))
      (
        text: _withArrows(letter),
        ink: letter == _markToday
            ? clayPalette(tone).accent
            : _inkIn(tone, ink),
        weight: weight,
        isStruck: isStruck,
      ),
];

bool _isSame(NoteLetter now, NoteLetter today) {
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

/// An open box of today is left out: see [drawnReading].
List<String> _areaDifferences(List<LookArea> now, List<LookArea> all) {
  final today = all.where((area) => area.text != '[ ]').toList();
  if (now.length != today.length) {
    return ['there are ${now.length} areas, not ${today.length}'];
  }
  return [
    for (final (index, area) in now.indexed)
      if (!_isSameArea(area, today[index]))
        'the ${area.kind} ${area.text} is at ${area.rect}, not the '
            '${today[index].kind} ${today[index].text} at ${today[index].rect}',
  ];
}

bool _isSameArea(LookArea now, LookArea today) {
  return now.kind == today.kind &&
      now.text == _withArrows(today.text) &&
      _isNear(now.rect.topLeft, today.rect.topLeft) &&
      _isNear(now.rect.bottomRight, today.rect.bottomRight);
}

bool _isNear(Offset one, Offset other) {
  return _isClose(one.dx, other.dx) && _isClose(one.dy, other.dy);
}

bool _isClose(double one, double other) {
  return (one - other).abs() <= _placeSlack + precisionErrorTolerance;
}
