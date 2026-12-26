import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_note_text.dart';

void main() {
  for (final (name, reach) in [
    ('the text', (WidgetTester _) async {}),
    (
      'a link',
      (WidgetTester tester) =>
          tester.tapAt(letterAt(tester, 0, 2), kind: PointerDeviceKind.mouse),
    ),
    (
      'a box',
      (WidgetTester tester) async {
        await pressTab(tester);
        await pressTab(tester);
        expect(hasFocus(tester, boxOfLine(1)), isTrue);
      },
    ),
  ]) {
    testWidgets('with the focus on $name the arrows, Page Down, End and Home '
        'scroll the note', (tester) async {
      final position = await pumpNoteText(tester, longNote);
      await reach(tester);
      await tester.pump();
      final page = position.viewportDimension * 0.875;

      for (final (key, place) in [
        (LogicalKeyboardKey.arrowDown, 40.0),
        (LogicalKeyboardKey.arrowUp, 0.0),
        (LogicalKeyboardKey.pageDown, page),
        (LogicalKeyboardKey.pageUp, 0.0),
        (LogicalKeyboardKey.end, position.maxScrollExtent),
        (LogicalKeyboardKey.home, 0.0),
      ]) {
        expect(await tester.sendKeyEvent(key), isTrue);
        await tester.pumpAndSettle();
        expect(
          position.pixels,
          moreOrLessEquals(place, epsilon: 1),
          reason: key.keyLabel,
        );
      }
    }, variant: onWindows);
  }

  for (final isOnLink in [false, true]) {
    final name = isOnLink ? 'a link' : 'the text';
    testWidgets('Space on $name scrolls a page, and Shift+Space comes back', (
      tester,
    ) async {
      final position = await pumpNoteText(tester, longNote);
      if (isOnLink) {
        await pressTab(tester);
      }

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(
        position.pixels,
        moreOrLessEquals(position.viewportDimension * 0.875, epsilon: 1),
      );
      await pressWithShift(tester, LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(position.pixels, 0);
    }, variant: onWindows);
  }

  testWidgets('the arrows are used where nothing scrolls', (tester) async {
    await pumpNoteText(tester, 'a');

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown), isTrue);
    await tester.pump();

    expect(placeInFocus(tester), textPlace);
  }, variant: onWindows);
}
