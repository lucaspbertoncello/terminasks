import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/look/notes_scene.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/is_around.dart';
import '../../../support/pump/pump_note_page.dart';
import '../../../support/pump/pump_note_reading.dart';

void main() {
  final body = notesScene().bodies['moving']!;

  for (final tone in Tone.values) {
    final colors = clayPalette(tone);

    // The line of each one in the note, its first letter, and what its
    // rectangle has before it.
    for (final (part, line, unit, before) in [
      ('link', 4, 21, 4),
      ('box', 3, 4, 36),
    ]) {
      testWidgets('$part under the mouse is as today, in ${tone.code}', (
        tester,
      ) async {
        final look = await pumpNotePageLook(
          tester,
          'noteHover',
          tone: tone,
          page: notePageOf(text: readingOf(body)),
        );
        final today = look.parts[part]!;
        final mouse = await addMouse(tester);
        await mouse.moveTo(today.rect.center);
        await tester.pumpAndSettle();

        final letters = letterAt(tester, line, unit);
        expect(
          letters.dx,
          moreOrLessEquals(today.rect.left + before + 4.5, epsilon: 1),
        );
        expect(letters.dy, moreOrLessEquals(today.rect.center.dy, epsilon: 1));
        expect(inkAt(tester, line, unit), today.inkIn(tone));
        final photo = await capturePixels(tester);
        final [probe] = today.probes;
        final ground = tone == Tone.dark ? probe.dark! : probe.light!;
        expect(isAround(photo, probe.at, ground), isTrue);
      });
    }

    testWidgets('the ground of an open box goes along its letters, 19 px in '
        'each line, and rounds only its two ends, in ${tone.code}', (
      tester,
    ) async {
      // `[ ] ` and 44 letters fill the first line.
      await pumpNoteReading(tester, '[ ] ${'- ' * 24}fim', tone: tone);
      final mouse = await addMouse(tester);
      await mouse.moveTo(letterAt(tester, 0, 0));
      await tester.pumpAndSettle();

      final photo = await capturePixels(tester);
      bool isLit(int x, int y) => isCloseColor(photo.at(x, y), colors.bg3, 0);
      for (final top in [18, 42]) {
        expect(isLit(20, top - 1), isFalse);
        expect(isLit(22, top), isTrue);
        expect(isLit(22, top + 18), isTrue);
        expect(isLit(22, top + 19), isFalse);
      }
      // The corners: rounded where it starts, whole where it goes on.
      expect(isLit(18, 18), isFalse);
      expect(isLit(18, 42), isTrue);
    });
  }

  for (final tone in Tone.values) {
    testWidgets('the mark of a done box under the mouse has the color of the '
        'common letters, and the rest of the line keeps its own, in '
        '${tone.code}', (tester) async {
      final colors = clayPalette(tone);
      await pumpNoteReading(tester, '[x] a a', tone: tone);
      final mouse = await addMouse(tester);
      List<Color?> inks() => [inkAt(tester, 0, 1), inkAt(tester, 0, 5)];
      expect(inks(), [colors.green, colors.fg3]);

      await mouse.moveTo(letterAt(tester, 0, 1));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(inks().first, isNot(anyOf(colors.green, colors.fg)));
      await tester.pumpAndSettle();
      expect(inks(), [colors.fg, colors.fg3]);

      await mouse.moveTo(letterAt(tester, 0, 5));
      await tester.pumpAndSettle();
      expect(inks(), [colors.green, colors.fg3]);
    });
  }

  testWidgets('the ground of a link goes 1 px over and under the letters, and '
      '4 px beyond them, with the whole color under it', (tester) async {
    await pumpNoteReading(tester, '[a a](https://example.com)');
    final colors = clayPalette(Tone.dark);
    final mouse = await addMouse(tester);
    await mouse.moveTo(letterAt(tester, 0, 1));
    await tester.pumpAndSettle();

    final photo = await capturePixels(tester);
    final ground = Color.alphaBlend(fadeColor(colors.accent, 0.12), colors.bg1);
    bool isLit(int x, int y) => isCloseColor(photo.at(x, y), ground, 1);
    // The letters are from (18, 18) to (45, 37).
    expect([isLit(13, 27), isLit(14, 27)], [false, true]);
    expect([isLit(48, 27), isLit(49, 27)], [true, false]);
    expect([isLit(31, 16), isLit(31, 17)], [false, true]);
    expect([isLit(31, 37), isLit(31, 38)], [true, false]);
    expect(isLit(14, 17), isFalse);
    expect(isCloseColor(photo.at(31, 36), colors.accent, 1), isTrue);
  });

  testWidgets('with the mouse on a link of an open line both light up, and out '
      'of it neither', (tester) async {
    final colors = clayPalette(Tone.dark);
    await pumpNoteReading(tester, '[ ] a [b](https://example.com)');
    final mouse = await addMouse(tester);

    await mouse.moveTo(letterAt(tester, 0, 6));
    await tester.pumpAndSettle();
    expect(inkAt(tester, 0, 0), colors.fg);
    expect(inkAt(tester, 0, 4), colors.fg);
    expect(inkAt(tester, 0, 6), colors.accent);

    await mouse.moveTo(const Offset(300, 300));
    await tester.pumpAndSettle();
    expect(inkAt(tester, 0, 4), colors.fg3);
    final photo = await capturePixels(tester);
    expect(photo.at(68, 18), colors.bg1);
  });

  testWidgets('of a done line only the box lights up, as high as the line', (
    tester,
  ) async {
    final colors = clayPalette(Tone.dark);
    await pumpNoteReading(tester, '[x] a a');
    final mouse = await addMouse(tester);

    await mouse.moveTo(letterAt(tester, 0, 5));
    await tester.pumpAndSettle();
    expect((await capturePixels(tester)).at(31, 17), colors.bg1);

    await mouse.moveTo(letterAt(tester, 0, 0));
    await tester.pumpAndSettle();
    final photo = await capturePixels(tester);
    expect(photo.at(31, 16), colors.bg3);
    expect(photo.at(31, 39), colors.bg3);
    expect(photo.at(49, 20), colors.bg1);
    expect(inkAt(tester, 0, 5), colors.fg3);
  });
}
