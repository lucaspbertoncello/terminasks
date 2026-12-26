import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_tab.dart';
import '../support/input/write_in_note.dart';
import '../support/platform/focus_window.dart';
import '../support/platform/on_windows.dart';
import '../support/platform/window_visibility.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

Future<void> _leaveAndBeInactive(WidgetTester tester) async {
  await focusWindow(tester, isFocused: false);
  await loseWindow(tester);
}

Future<void> _comeBackActive(WidgetTester tester) async {
  showWindow(tester);
  await focusWindow(tester, isFocused: true);
}

Future<void> _beMinimized(WidgetTester tester) async {
  await focusWindow(tester, isFocused: false);
  hideWindow(tester);
}

void main() {
  for (final (name, leave, comeBack) in [
    (
      'without the focus',
      (WidgetTester it) => focusWindow(it, isFocused: false),
      (WidgetTester it) => focusWindow(it, isFocused: true),
    ),
    ('inactive', loseWindow, (WidgetTester it) async => showWindow(it)),
    ('without the focus and inactive', _leaveAndBeInactive, _comeBackActive),
    ('minimized', _beMinimized, _comeBackActive),
  ]) {
    testWidgets('a window $name closes the menu, and the note is still being '
        'written, in the same place, when it comes back', (tester) async {
      final scroll = await pumpWriting(tester, longNote);
      scroll.jumpTo(0);
      await tester.pump();
      await openLinkMenu(tester, letterPlace(0, 3));

      await leave(tester);
      await tester.pump();
      expect(noteField, findsOneWidget);
      await comeBack(tester);
      await tester.pumpAndSettle();

      expect(linkMenu, findsNothing);
      expect(isInField(tester), isTrue);
      expect(scroll.pixels, 0);
      await typeInNote(tester, 'x');
      expect(noteFieldText(tester).text, endsWith('x'));
      await letSave(tester);
    }, variant: onWindows);

    testWidgets(
      'a window $name closes the menu of a note that is read, and the '
      'link has the focus when it comes back',
      (tester) async {
        await pumpNoteText(tester, longNote);
        await pressTab(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.contextMenu);
        await tester.pumpAndSettle();
        expect(linkMenu, findsOneWidget);

        await leave(tester);
        await tester.pump();
        await comeBack(tester);
        await tester.pumpAndSettle();

        expect(linkMenu, findsNothing);
        expect(hasFocus(tester, linkCalled('primeiro')), isTrue);
      },
      variant: onWindows,
    );
  }

  testWidgets('while the window is away the menu is not on the screen', (
    tester,
  ) async {
    await pumpWriting(tester, '[casa]($exampleAddress)');
    await openLinkMenu(tester, letterPlace(0, 3));

    await focusWindow(tester, isFocused: false);
    await tester.pump();

    expect(linkMenu, findsNothing);
    expect(noteField, findsOneWidget);
    expect(tester.getSize(noteTextPlace).width, greaterThan(0));
  }, variant: onWindows);
}
