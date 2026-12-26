import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/click_on.dart';
import '../support/input/press_character.dart';
import '../support/input/press_with_shift.dart';
import '../support/input/write_in_note.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

void main() {
  for (final (name, close) in [
    ('Esc', (WidgetTester it) => it.sendKeyEvent(LogicalKeyboardKey.escape)),
    ('Tab', (WidgetTester it) => it.sendKeyEvent(LogicalKeyboardKey.tab)),
    (
      'Shift+Tab',
      (WidgetTester it) => pressWithShift(it, LogicalKeyboardKey.tab),
    ),
    ('opening the link', (WidgetTester it) => pressCharacter(it, 'a')),
    ('copying the link', (WidgetTester it) => pressCharacter(it, 'c')),
    (
      'opening the link with a click',
      (WidgetTester it) => clickOn(it, linkMenuItem('open')),
    ),
  ]) {
    testWidgets('$name closes the menu and goes on writing, with no scroll to '
        'the caret', (tester) async {
      final scroll = await pumpWritingMenu(tester);
      final place = scroll.pixels;
      expect(place, greaterThan(500));

      await close(tester);
      await tester.pumpAndSettle();

      expect(linkMenu, findsNothing);
      expect(isInField(tester), isTrue);
      expect(scroll.pixels, place);
      expect(
        noteFieldText(tester).selection,
        const TextSelection.collapsed(offset: 0),
      );
      // Only this time: what is written comes into sight.
      await typeInNote(tester, 'x');
      await tester.pumpAndSettle();
      expect(scroll.pixels, 0);
      await letSave(tester);
      await tester.pump(const Duration(seconds: 3));
    }, variant: onWindows);
  }

  testWidgets('another size of the window closes the menu and goes on '
      'writing', (tester) async {
    await pumpWritingMenu(tester);

    tester.view.physicalSize = const Size(1600, 900);
    await tester.pumpAndSettle();

    expect(linkMenu, findsNothing);
    expect(isInField(tester), isTrue);
  }, variant: onWindows);

  for (final (name, buttons) in [
    ('click', kPrimaryButton),
    ('click with the right button', kSecondaryButton),
  ]) {
    testWidgets('a $name on the text closes the menu and goes on writing', (
      tester,
    ) async {
      final scroll = await pumpWritingMenu(tester);
      final place = scroll.pixels;

      await tester.tapAt(
        tester.getTopLeft(noteTextPlace) + const Offset(40, 40),
        kind: PointerDeviceKind.mouse,
        buttons: buttons,
      );
      await tester.pumpAndSettle();

      expect(linkMenu, findsNothing);
      expect(isInField(tester), isTrue);
      expect(scroll.pixels, place);
    }, variant: onWindows);
  }

  testWidgets('a click on the void under the text goes on writing, at its '
      'end', (tester) async {
    await pumpWriting(tester, '[casa]($exampleAddress) fim');
    noteFieldText(tester).selection = const TextSelection.collapsed(offset: 0);
    await openLinkMenu(tester, letterPlace(0, 3));

    await clickInText(tester, const Offset(20, 400));

    expect(linkMenu, findsNothing);
    expect(isInField(tester), isTrue);
    expect(noteFieldText(tester).selection.extentOffset, 11);
  }, variant: onWindows);

  for (final (name, place) in [
    ('the board', const Offset(300, 950)),
    ('the head of the panel', const Offset(1700, 60)),
  ]) {
    testWidgets('a click on $name closes the menu and goes back to the '
        'reading', (tester) async {
      final scroll = await pumpWritingMenu(tester);
      final before = scroll.pixels;

      await tester.tapAt(place, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      expect(linkMenu, findsNothing);
      expect(noteField, findsNothing);
      expect(scroll.pixels, before);
    }, variant: onWindows);
  }

  testWidgets('the right button on another link takes the menu there', (
    tester,
  ) async {
    await pumpWriting(
      tester,
      '[casa](https://a.b)\n\n\n\n\n\n\n[rua](https://c.d)',
    );
    await openLinkMenu(tester, letterPlace(0, 3));
    expect(find.text('a.b'), findsOneWidget);

    await openLinkMenu(tester, letterPlace(7, 2));
    expect(find.text('a.b'), findsNothing);
    expect(find.text('c.d'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(isInField(tester), isTrue);
  }, variant: onWindows);
}
