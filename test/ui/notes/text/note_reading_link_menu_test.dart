import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_and_go.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/look/shown_lines.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_note_reading.dart';

const String _a = 'https://a.example.com';
const String _b = 'mailto:ana@example.com';
const String _body = '[casa]($_a) e [ana]($_b) fim\n[ ] caixa';

void main() {
  testWidgets('the right button on a link asks for its menu there, and for '
      'nothing else', (tester) async {
    final calls = ReadingCalls();
    await pumpNoteReading(tester, _body, calls: calls);

    final at = letterAt(tester, 0, 8);
    await pressAndGo(tester, at, buttons: kSecondaryButton);
    await pressAndGo(tester, letterAt(tester, 0, 5), buttons: kSecondaryButton);
    await pressAndGo(tester, letterAt(tester, 1, 6), buttons: kSecondaryButton);

    expect(calls.menus, [(link: 1, address: _b, at: at)]);
    expect([...calls.toggled, ...calls.opened, ...calls.edited], isEmpty);
  }, variant: onWindows);

  testWidgets('let go out of the link, the right button asks for nothing', (
    tester,
  ) async {
    final calls = ReadingCalls();
    await pumpNoteReading(tester, _body, calls: calls);
    final at = letterAt(tester, 0, 0);

    await pressAndGo(
      tester,
      at,
      to: at + const Offset(0, 14),
      buttons: kSecondaryButton,
    );

    expect(calls.menus, isEmpty);
  }, variant: onWindows);

  for (final (name, press) in [
    (
      'the key of the menus',
      (WidgetTester it) => it.sendKeyEvent(LogicalKeyboardKey.contextMenu),
    ),
    (
      'Shift+F10',
      (WidgetTester it) => pressWithShift(it, LogicalKeyboardKey.f10),
    ),
  ]) {
    testWidgets(
      '$name on the link with the focus asks for its menu at its left '
      'side, 4 px below it',
      (tester) async {
        final calls = ReadingCalls();
        await pumpNoteReading(tester, _body, calls: calls);
        await pressTab(tester);
        await pressTab(tester);

        await press(tester);

        final link = tester.getRect(linkCalled('ana'));
        expect(calls.menus, [
          (link: 1, address: _b, at: link.bottomLeft + const Offset(0, 4)),
        ]);
        final word = unitsAt(shownTexts(tester).first, 7, 10).single;
        expect(link.left, word.left - 4);
        expect(calls.opened, isEmpty);
      },
      variant: onWindows,
    );
  }

  testWidgets('F10 alone, and the key of the menus out of a link, ask for '
      'nothing', (tester) async {
    final calls = ReadingCalls();
    await pumpNoteReading(tester, _body, calls: calls);
    await pressTab(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.f10);
    await pressTab(tester);
    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);

    expect(calls.menus, isEmpty);
  }, variant: onWindows);
}
