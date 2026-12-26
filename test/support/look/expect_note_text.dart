import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../input/write_in_note.dart';
import '../pixels/capture_pixels.dart';
import '../pixels/is_around.dart';
import '../pixels/style_of.dart';
import 'drawn_field.dart';
import 'drawn_reading.dart';
import 'look_part.dart';
import 'shown_lines.dart';

/// Expects the [part] of the text of the open note that has the mouse over it,
/// a `link`, a `box` or an `arrow` as [kind] says, to be as today: its place,
/// the color of its letters and its ground. It has no key, and `lookDifferences`
/// does not find it.
Future<void> expectPieceOfNote(
  WidgetTester tester,
  String kind,
  LookPart part, {
  required Tone tone,
}) async {
  final note = noteField.evaluate().isEmpty
      ? drawnReading(tester)
      : drawnField(tester);
  // Of an open box only the mark is an area for today's app: here it is the
  // line.
  final line = note.lines.where((line) => line.text == part.text).firstOrNull;
  final place = kind == 'box' && line != null
      ? line.at & Size(line.width, TerminalTypography.bodyLine)
      : note.areas
            .singleWhere(
              (area) => area.kind == kind && area.rect.overlaps(part.rect),
            )
            .rect;
  // The part is as high as the line, and an area as its letters.
  expect(place.center, offsetMoreOrLessEquals(part.rect.center, epsilon: 1));
  expect(place.width, moreOrLessEquals(part.rect.width, epsilon: 1));

  // Today's arrow is drawn over a letter that is not seen.
  if (kind != 'arrow') {
    final words = part.own ?? part.text!;
    final (line, start) = [
      for (final line in note.letters)
        (line, line.map((letter) => letter.text).join().indexOf(words)),
    ].singleWhere((found) => found.$2 >= 0);
    expect(
      {for (final letter in line.skip(start).take(words.length)) letter.ink},
      {part.inkIn(tone)},
    );
  }

  final photo = await capturePixels(tester);
  for (final probe in part.probes) {
    final color = tone == Tone.dark ? probe.dark! : probe.light!;
    expect(isAround(photo, probe.at, color), isTrue, reason: '$kind $color');
  }
}

/// Expects a note with nothing in it, while it is read, to say it in the two
/// lines of today, which has them in the middle of the box [part].
void expectHintOfNote(
  WidgetTester tester,
  LookPart part, {
  required Tone tone,
}) {
  final text = shownTexts(tester).single;
  expect(text.text.toPlainText(), part.text);
  final [first, _] = shownLines(text);
  expect(
    first.place.topLeft,
    offsetMoreOrLessEquals(
      part.rect.topLeft - Offset(0, part.rect.height / 2),
      epsilon: 1,
    ),
  );
  expect(text.text.style?.color, clayPalette(tone).fg3);
  expect(text.text.style?.fontSize, part.size);
}

/// Expects a note with nothing in it, while it is written, to show how the lines
/// begin, as today, at the corner of the box [part].
void expectPlaceholderOfNote(
  WidgetTester tester,
  LookPart part, {
  required Tone tone,
}) {
  final words = part.own!;
  expect(
    tester.getTopLeft(find.text(words)),
    part.rect.topLeft + const Offset(18, 16),
  );
  final style = styleOf(tester, words);
  expect(style?.color, clayPalette(tone).fg3);
  expect(style?.fontSize, part.size);
}
