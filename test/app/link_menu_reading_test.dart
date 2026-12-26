import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/input/turn_wheel.dart';
import '../support/input/write_in_note.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

/// Shows [longNote] being read, with the menu of its first link open by the
/// keyboard. Gives who scrolls it.
Future<ScrollPosition> _pumpMenu(WidgetTester tester) async {
  final scroll = await pumpNoteText(tester, longNote);
  await pressTab(tester);
  expect(hasFocus(tester, linkCalled('primeiro')), isTrue);
  await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
  await tester.pumpAndSettle();
  expect(linkMenu, findsOneWidget);
  return scroll;
}

void main() {
  testWidgets('by the keyboard it opens at the left of the link, 4 px below, '
      'with the first line lit', (tester) async {
    await _pumpMenu(tester);

    final link = tester.getRect(linkCalled('primeiro'));
    expect(tester.getTopLeft(linkMenu), link.bottomLeft + const Offset(0, 4));
    expect(focusedLinkItem(), 'open');
  }, variant: onWindows);

  for (final (name, close) in [
    ('Esc', (WidgetTester it) => it.sendKeyEvent(LogicalKeyboardKey.escape)),
    ('Tab', (WidgetTester it) => it.sendKeyEvent(LogicalKeyboardKey.tab)),
    (
      'Shift+Tab',
      (WidgetTester it) => pressWithShift(it, LogicalKeyboardKey.tab),
    ),
    ('copying the link', (WidgetTester it) => pressCharacter(it, 'c')),
    (
      'another size of the window',
      (WidgetTester it) async => it.view.physicalSize = const Size(1600, 900),
    ),
  ]) {
    testWidgets('$name closes the menu and gives the focus back to the link', (
      tester,
    ) async {
      final scroll = await _pumpMenu(tester);

      await close(tester);
      await tester.pumpAndSettle();

      expect(linkMenu, findsNothing);
      expect(hasFocus(tester, linkCalled('primeiro')), isTrue);
      expect(noteField, findsNothing);
      expect(scroll.pixels, 0);
      await tester.pump(const Duration(seconds: 2));
    }, variant: onWindows);
  }

  testWidgets(
    'the wheel closes the menu, and the link that has the focus again '
    'does not come back into sight',
    (tester) async {
      final scroll = await _pumpMenu(tester);

      await turnWheel(
        tester,
        tester.getTopLeft(noteTextPlace) + const Offset(300, 300),
        const Offset(0, 480),
      );

      expect(linkMenu, findsNothing);
      expect(hasFocus(tester, linkCalled('primeiro')), isTrue);
      expect(scroll.pixels, 480);

      // Tab still brings what it reaches.
      await pressWithShift(tester, LogicalKeyboardKey.tab);
      await pressTab(tester);
      await tester.pumpAndSettle();
      expect(scroll.pixels, lessThan(20));
    },
    variant: onWindows,
  );

  testWidgets('opened with the mouse, it gives the focus back to the text', (
    tester,
  ) async {
    await pumpNoteText(tester, '[casa]($exampleAddress)');
    final before = FocusManager.instance.primaryFocus;

    await openLinkMenu(tester, letterPlace(0, 1));
    expect(FocusManager.instance.primaryFocus, isNot(before));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(linkMenu, findsNothing);
    expect(FocusManager.instance.primaryFocus, before);
  }, variant: onWindows);

  for (final (name, line) in [('another link', 7), ('the same link', 0)]) {
    testWidgets('the right button again, on $name, gives the focus back to the '
        'link that had it', (tester) async {
      await pumpNoteText(
        tester,
        '[casa](https://a.b)\n\n\n\n\n\n\n[rua](https://c.d)',
      );
      await pressTab(tester);
      expect(hasFocus(tester, linkCalled('casa')), isTrue);
      await openLinkMenu(tester, letterPlace(0, 1));

      await openLinkMenu(tester, letterPlace(line, 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(linkMenu, findsNothing);
      expect(hasFocus(tester, linkCalled('casa')), isTrue);

      // The next key is of the note.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(noteTextPlace, findsNothing);
    }, variant: onWindows);
  }

  testWidgets('a click on the text closes the menu and goes to write there', (
    tester,
  ) async {
    await _pumpMenu(tester);

    await clickInText(tester, letterPlace(10, 1));

    expect(linkMenu, findsNothing);
    expect(isInField(tester), isTrue);
    final TextEditingValue(:text, :selection) = noteFieldText(tester).value;
    expect(text.substring(0, selection.extentOffset), endsWith('linha 8'));
  }, variant: onWindows);

  testWidgets('a click out of the note closes the menu, and the link does not '
      'get the focus', (tester) async {
    await _pumpMenu(tester);

    await tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();

    expect(linkMenu, findsNothing);
    expect(noteField, findsNothing);
    expect(hasFocus(tester, linkCalled('primeiro')), isFalse);
  }, variant: onWindows);
}
