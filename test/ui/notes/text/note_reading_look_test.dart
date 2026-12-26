import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/text_areas/render_text_with_areas.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/look/notes_scene.dart';
import '../../../support/look/shown_lines.dart';
import '../../../support/look/text_look.dart';
import '../../../support/look/written_text.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_note_page.dart';
import '../../../support/pump/pump_note_reading.dart';

void main() {
  final scene = notesScene();

  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    for (final (state, body) in [
      ('note', scene.bodies['moving']!),
      ('noteLong', scene.long),
    ]) {
      testWidgets('the text is as today in $state, in ${tone.code}', (
        tester,
      ) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        final look = await pumpNotePageLook(
          tester,
          state,
          tone: tone,
          page: notePageOf(text: readingOf(body, controller: controller)),
        );
        controller.jumpTo(look.scroll);
        await tester.pump();

        expect(textDifferences(tester, look, tone: tone), isEmpty);
      });
    }

    testWidgets('a done line is crossed on the row of today, in 60% of its '
        'color, and its box is not, in ${tone.code}', (tester) async {
      await pumpNoteReading(tester, '[x] a b', tone: tone);

      final photo = await capturePixels(tester);
      // The spaces after the mark and after the a, at the corner (18, 16).
      for (final (x, rows) in [
        (49, [27]),
        (67, [27]),
      ]) {
        final column = photo.column(x).take(48).toList();
        expect([
          for (final (row, color) in column.indexed)
            if (color != column.first) row,
        ], rows);
        expect(
          isCloseColor(column[27], Color.lerp(colors.bg1, colors.fg3, 0.6)!, 2),
          isTrue,
        );
      }
      final RenderTextWithAreas text = shownTexts(tester).single;
      expect(
        runsIn(text.text, text).first.style.decoration,
        isNot(TextDecoration.lineThrough),
      );
    });

    testWidgets('a link has a line of 1 px three rows under its letters, all '
        'along, also under a g, in ${tone.code}', (tester) async {
      await pumpNoteReading(tester, '[a gg](https://example.com)', tone: tone);

      final photo = await capturePixels(tester);
      final line = Color.lerp(colors.bg1, colors.accent, 0.55)!;
      expect(isCloseColor(photo.at(17, 36), colors.bg1, 0), isTrue);
      expect(isCloseColor(photo.at(54, 36), colors.bg1, 0), isTrue);
      for (var x = 18; x < 36; x++) {
        expect(isCloseColor(photo.at(x, 36), line, 2), isTrue, reason: '$x');
        expect(photo.at(x, 35), colors.bg1, reason: '$x');
        expect(photo.at(x, 37), colors.bg1, reason: '$x');
      }
      for (var x = 36; x < 54; x++) {
        expect(photo.at(x, 36), isNot(colors.bg1), reason: '$x');
      }
    });
  }

  testWidgets(
    'a link in two lines has the line under the letters of each one',
    (tester) async {
      await pumpNoteReading(
        tester,
        '${'a ' * 20}[cem dez dias](https://example.com)',
      );

      final photo = await capturePixels(tester);
      final colors = clayPalette(Tone.dark);
      final line = Color.lerp(colors.bg1, colors.accent, 0.55)!;
      final pieces = unitsAt(shownTexts(tester).single, 40, 52);
      expect(pieces, hasLength(2));
      for (final piece in pieces) {
        final row = piece.top.toInt() + 20;
        for (var x = piece.left.toInt(); x < piece.right.toInt(); x++) {
          expect(isCloseColor(photo.at(x, row), line, 2), isTrue, reason: '$x');
          expect(photo.at(x, row - 1), colors.bg1, reason: '$x');
        }
      }
      // The start of the first line, which is not of the link.
      expect(photo.at(20, pieces.first.top.toInt() + 20), colors.bg1);
    },
  );

  testWidgets('a tab of a done line is crossed by a line as thick', (
    tester,
  ) async {
    await pumpNoteReading(tester, '[x] a \tb');

    final photo = await capturePixels(tester);
    // The space, and the two halves of the tab.
    final [space, ...tab] = [
      for (final x in [67, 76, 85]) photo.column(x).take(48).toList(),
    ];
    expect(space.toSet(), hasLength(2));
    expect(tab, [space, space]);
  });

  testWidgets('a link of a done line is crossed too', (tester) async {
    await pumpNoteReading(tester, '[x] [a b](https://example.com)');

    final photo = await capturePixels(tester);
    // The space between the letters of the link.
    expect(photo.at(67, 27), isNot(clayPalette(Tone.dark).bg1));
  });

  for (final (name, body, left) in [
    ('at the start of the line', '\tb', 18),
    ('after a letter, up to the next stop', 'a\tb', 18),
    ('after two letters', 'aa\tb', 36),
    ('twice', '\t\tb', 36),
    ('after another tab and a letter', 'a\tb\tc', 36),
  ]) {
    testWidgets('a tab goes to the next stop of two letters $name', (
      tester,
    ) async {
      await pumpNoteReading(tester, body);

      final text = shownTexts(tester).single;
      final [place] = unitsAt(text, body.length - 1, body.length);
      expect(place.left - 18, moreOrLessEquals(left.toDouble(), epsilon: 1));
    });
  }
}
