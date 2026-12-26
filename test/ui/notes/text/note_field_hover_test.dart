import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/cursor_of_mouse.dart';
import '../../../support/input/turn_wheel.dart';
import '../../../support/input/write_in_note.dart';
import '../../../support/look/notes_scene.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pixels/is_around.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_note_field.dart';
import '../../../support/pump/pump_note_page.dart';
import '../../../support/pump/pump_writing.dart';

/// `[a a]↗ fim`, with the arrow in the cell from 63 to 72 and the space of the
/// word in the one from 36 to 45.
const String _link = '[a a](https://a.example.com) fim';

/// The middle of the word and of the arrow of [_link].
final Offset _word = letterPlace(0, 2);
final Offset _arrow = letterPlace(0, 5);

void main() {
  for (final tone in Tone.values) {
    final colors = clayPalette(tone);
    final lit = Color.alphaBlend(fadeColor(colors.accent, 0.16), colors.bg1);
    final line = Color.lerp(colors.bg1, colors.accent, 0.55)!;

    testWidgets('the arrow under the mouse and the word of its link are as '
        'today, in ${tone.code}', (tester) async {
      final look = await pumpNotePageLook(
        tester,
        'editingHover',
        tone: tone,
        page: notePageOf(
          text: ProviderScope(
            child: writingOf(writtenNote(notesScene().bodies['moving']!)),
          ),
        ),
      );
      final arrow = look.parts['arrow']!;
      final word = look.parts['link']!.rect;
      final mouse = await addMouse(tester);
      await mouse.moveTo(arrow.rect.center);
      await tester.pumpAndSettle();

      final photo = await capturePixels(tester);
      final [probe] = arrow.probes;
      final ground = tone == Tone.dark ? probe.dark! : probe.light!;
      expect(isAround(photo, probe.at, ground), isTrue);
      // The word is lit by its line, and has no ground.
      final foot = [
        for (var y = word.center.dy.round(); y < word.bottom; y++)
          photo.at(word.left.round() + 1, y),
      ];
      expect(foot.any((it) => isCloseColor(it, colors.accent, 1)), isTrue);
      expect(photo.at(word.left.round() + 1, word.top.round()), colors.bg1);
    }, variant: onWindows);

    for (final (name, at) in [('word', _word), ('arrow', _arrow)]) {
      testWidgets('with the mouse on the $name of a link the whole link lights '
          'up, in ${tone.code}', (tester) async {
        await pumpNoteField(tester, _link, tone: tone);
        final mouse = await addMouse(tester);
        final before = await capturePixels(tester);
        expect(before.at(40, 36), isNot(colors.accent));
        expect(isCloseColor(before.at(40, 36), line, 2), isTrue);
        expect(before.at(64, 27), colors.bg1);

        await mouse.moveTo(at);
        await tester.pumpAndSettle();

        final photo = await capturePixels(tester);
        expect(isCloseColor(photo.at(40, 36), colors.accent, 1), isTrue);
        expect(photo.at(40, 20), colors.bg1);
        // The cell of the arrow is as high as the letters, and round.
        expect(isCloseColor(photo.at(63, 27), lit, 1), isTrue);
        expect(isCloseColor(photo.at(71, 27), lit, 1), isTrue);
        expect(photo.at(62, 27), colors.bg1);
        expect(isCloseColor(photo.at(67, 18), lit, 1), isTrue);
        expect(photo.at(67, 17), colors.bg1);
        expect(isCloseColor(photo.at(67, 36), lit, 1), isTrue);
        expect(photo.at(67, 37), colors.bg1);
        expect(isCloseColor(photo.at(63, 18), lit, 1), isFalse);
      }, variant: onWindows);
    }
  }

  testWidgets('a link lights up in 120 ms, and goes out while another one '
      'lights up', (tester) async {
    final colors = clayPalette(Tone.dark);
    await pumpNoteField(
      tester,
      '[a a](https://a.example.com) [b b](https://b)',
    );
    final mouse = await addMouse(tester);
    Future<List<Color>> lines() async {
      final photo = await capturePixels(tester);
      return [photo.at(40, 36), photo.at(103, 36)];
    }

    final [out, _] = await lines();
    await mouse.moveTo(_word);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final [halfway, _] = await lines();
    expect(halfway, isNot(anyOf(out, colors.accent)));
    await tester.pump(const Duration(milliseconds: 60));
    expect(await lines(), [colors.accent, out]);

    await mouse.moveTo(letterPlace(0, 9));
    await tester.pump();
    expect(await lines(), [colors.accent, out]);
    await tester.pump(const Duration(milliseconds: 60));
    expect(await lines(), everyElement(isNot(anyOf(out, colors.accent))));
    await tester.pump(const Duration(milliseconds: 60));
    expect(await lines(), [out, colors.accent]);
  }, variant: onWindows);

  testWidgets('an address that is written lights only the line under it', (
    tester,
  ) async {
    final colors = clayPalette(Tone.dark);
    await pumpNoteField(tester, '');
    await insertInNote(tester, 'https://a.b.c');
    final mouse = await addMouse(tester);

    await mouse.moveTo(letterPlace(0, 3));
    await tester.pumpAndSettle();

    final photo = await capturePixels(tester);
    for (var x = 18; x < 18 + 13 * 9; x += 9) {
      expect(isCloseColor(photo.at(x, 36), colors.accent, 1), isTrue);
      expect(photo.at(x, 18), colors.bg1);
    }
  }, variant: onWindows);

  testWidgets('the cursor is a hand where a click opens a link: on the arrow, '
      'or on the word while Ctrl is down', (tester) async {
    await pumpNoteField(tester, _link);
    final mouse = await addMouse(tester);

    await mouse.moveTo(letterPlace(0, 8));
    await tester.pump();
    expect(cursorOfMouse(), SystemMouseCursors.text);
    await mouse.moveTo(_arrow);
    await tester.pump();
    expect(cursorOfMouse(), SystemMouseCursors.click);

    await mouse.moveTo(_word);
    await tester.pump();
    expect(cursorOfMouse(), SystemMouseCursors.text);
    for (final key in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      // The mouse is still.
      await tester.sendKeyDownEvent(key);
      await tester.pump();
      expect(cursorOfMouse(), SystemMouseCursors.click);
      await tester.sendKeyUpEvent(key);
      await tester.pump();
      expect(cursorOfMouse(), SystemMouseCursors.text);
    }
  }, variant: onWindows);

  testWidgets('a link that comes under a still mouse lights up, and one that '
      'leaves goes out', (tester) async {
    await pumpNoteField(tester, '$_link\n${'fim\n' * 40}');
    final mouse = await addMouse(tester);
    await mouse.moveTo(_arrow);
    await tester.pumpAndSettle();
    expect(cursorOfMouse(), SystemMouseCursors.click);

    await waitInNote(tester);
    await insertInNote(tester, 'aqui ');
    await tester.pumpAndSettle();
    expect(cursorOfMouse(), SystemMouseCursors.text);
    await waitInNote(tester);
    await undoInNote(tester);
    await tester.pumpAndSettle();
    expect(cursorOfMouse(), SystemMouseCursors.click);

    await turnWheel(tester, _arrow, const Offset(0, 48));
    await tester.pump();
    expect(cursorOfMouse(), SystemMouseCursors.text);
  }, variant: onWindows);
}
