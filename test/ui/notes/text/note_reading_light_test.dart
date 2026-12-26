import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/cursor_of_mouse.dart';
import '../../../support/pump/pump_note_reading.dart';

void main() {
  testWidgets('the letters of a box light up in 120 ms, and the ground of a '
      'link in 140', (tester) async {
    final colors = clayPalette(Tone.dark);
    await pumpNoteReading(tester, '[ ] a\n[b b](https://example.com)');
    final mouse = await addMouse(tester);

    await mouse.moveTo(letterAt(tester, 0, 4));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(inkAt(tester, 0, 4), isNot(colors.fg3));
    expect(inkAt(tester, 0, 4), isNot(colors.fg));
    await tester.pump(const Duration(milliseconds: 50));
    expect(inkAt(tester, 0, 4), isNot(colors.fg));
    await tester.pump(const Duration(milliseconds: 11));
    expect(inkAt(tester, 0, 4), colors.fg);

    double light() => linkPainter(tester, 'b b').light;
    await mouse.moveTo(letterAt(tester, 1, 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    expect(light(), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 60));
    expect(light(), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 11));
    expect(light(), 1);
  });

  testWidgets('with less motion, it lights up at once', (tester) async {
    await pumpNoteReading(tester, '[ ] a', isMotionReduced: true);
    final mouse = await addMouse(tester);

    await mouse.moveTo(letterAt(tester, 0, 4));
    await tester.pump();
    await tester.pump();

    expect(inkAt(tester, 0, 4), clayPalette(Tone.dark).fg);
  });

  testWidgets('the cursor is the one of text, and a hand over a link, a box '
      'and an open line', (tester) async {
    await pumpNoteReading(tester, 'a [b](https://example.com)\n[ ] a\n[x] a');
    final mouse = await addMouse(tester);
    const text = SystemMouseCursors.text;
    const hand = SystemMouseCursors.click;

    for (final (at, cursor) in [
      (letterAt(tester, 0, 0), text),
      (letterAt(tester, 0, 2), hand),
      (letterAt(tester, 1, 0), hand),
      (letterAt(tester, 1, 4), hand),
      (letterAt(tester, 2, 1), hand),
      (letterAt(tester, 2, 4), text),
      (const Offset(300, 30), text),
      (const Offset(300, 500), text),
    ]) {
      await mouse.moveTo(at);
      await tester.pump();
      expect(cursorOfMouse(), cursor, reason: '$at');
    }
  });
}
