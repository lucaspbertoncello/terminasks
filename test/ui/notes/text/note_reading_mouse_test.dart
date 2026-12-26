import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/add_mouse.dart';
import '../../../support/input/cursor_of_mouse.dart';
import '../../../support/look/shown_lines.dart';
import '../../../support/pump/pump_note_reading.dart';

// The word of the link takes the 48 letters of a line.
final String _wholeLine = '[${'a' * 48}](https://example.com)';

void main() {
  testWidgets(
    'a link that fills a line is found up to 4 px beyond its letters, '
    'on both sides',
    (tester) async {
      final calls = ReadingCalls();
      await pumpNoteReading(tester, _wholeLine, calls: calls);
      final place = shownLines(shownTexts(tester).single).single.place;
      final mouse = await addMouse(tester);

      for (final (at, isOn) in [
        (place.centerLeft - const Offset(2, 0), true),
        (place.centerRight + const Offset(2, 0), true),
        (place.centerLeft - const Offset(6, 0), false),
        (place.centerRight + const Offset(6, 0), false),
      ]) {
        calls
          ..opened.clear()
          ..edited.clear();
        await mouse.moveTo(at);
        await tester.pumpAndSettle();
        final word = 'a' * 48;
        expect(linkPainter(tester, word).light, isOn ? 1 : 0, reason: '$at');
        expect(
          cursorOfMouse(),
          isOn ? SystemMouseCursors.click : SystemMouseCursors.text,
        );

        await tester.tapAt(at, kind: PointerDeviceKind.mouse);
        expect(calls.opened, isOn ? [0] : isEmpty, reason: '$at');
        expect(calls.edited, isOn ? isEmpty : [null], reason: '$at');
      }
    },
  );

  testWidgets('the right button asks for nothing', (tester) async {
    final calls = ReadingCalls();
    await pumpNoteReading(
      tester,
      'a\n[ ] b\n[c](https://example.com)',
      calls: calls,
    );

    for (var line = 0; line < 3; line++) {
      await tester.tapAt(
        letterAt(tester, line, 0),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryButton,
      );
    }

    expect([...calls.toggled, ...calls.opened, ...calls.edited], isEmpty);
  });

  testWidgets('an emoji before a link and in a box does not move them', (
    tester,
  ) async {
    final calls = ReadingCalls();
    await pumpNoteReading(
      tester,
      '😀 a [b](https://example.com)\n[ ] 😀 c [d](https://example.com)',
      calls: calls,
    );

    await tester.tapAt(letterAt(tester, 0, 3), kind: PointerDeviceKind.mouse);
    expect(calls.edited, [0]);
    await tester.tapAt(letterAt(tester, 0, 5), kind: PointerDeviceKind.mouse);
    expect(calls.opened, [0]);
    await tester.tapAt(letterAt(tester, 1, 7), kind: PointerDeviceKind.mouse);
    expect(calls.toggled, [1]);
    await tester.tapAt(letterAt(tester, 1, 9), kind: PointerDeviceKind.mouse);
    expect(calls.opened, [0, 1]);
  });
}
