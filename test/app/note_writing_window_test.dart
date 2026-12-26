import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/turn_wheel.dart';
import '../support/input/write_in_note.dart';
import '../support/platform/on_windows.dart';
import '../support/platform/window_visibility.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

/// Tells the app that its window has the keyboard, or has lost it.
Future<void> _focusWindow(WidgetTester tester, {required bool isFocused}) {
  tester.binding.handleViewFocusChanged(
    ViewFocusEvent(
      viewId: tester.view.viewId,
      state: isFocused ? ViewFocusState.focused : ViewFocusState.unfocused,
      direction: ViewFocusDirection.undefined,
    ),
  );
  return tester.pump();
}

void main() {
  for (final (name, leave, comeBack) in [
    (
      'the window without the focus, and then inactive',
      (WidgetTester tester) async {
        await _focusWindow(tester, isFocused: false);
        await loseWindow(tester);
      },
      (WidgetTester tester) async {
        showWindow(tester);
        await _focusWindow(tester, isFocused: true);
      },
    ),
    (
      'the window only inactive',
      loseWindow,
      (WidgetTester tester) async => showWindow(tester),
    ),
  ]) {
    testWidgets('$name still writes, and comes back to the same place', (
      tester,
    ) async {
      await pumpWriting(tester, 'um dois');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();

      await leave(tester);
      expect(noteField, findsOneWidget);
      await comeBack(tester);
      await tester.pumpAndSettle();

      expect(isInField(tester), isTrue);
      expect(noteFieldText(tester).selection.extentOffset, 6);
      await typeInNote(tester, 'a');
      expect(noteFieldText(tester).text, 'um doias');
      await letSave(tester);
    }, variant: onWindows);

    testWidgets('$name does not scroll when it comes back, with the caret out '
        'of sight', (tester) async {
      final scroll = await pumpWriting(tester, longNote);
      expect(scroll.pixels, greaterThan(500));
      scroll.jumpTo(100);
      await tester.pump();

      await leave(tester);
      await comeBack(tester);
      await tester.pumpAndSettle();

      expect(isInField(tester), isTrue);
      expect(scroll.pixels, 100);
    }, variant: onWindows);
  }

  for (final (name, caretLine, comeBack) in [
    ('', 79, (WidgetTester tester) async {}),
    (
      ' with a click, which takes the caret there',
      28,
      (WidgetTester tester) => clickInText(tester, const Offset(100, 300)),
    ),
  ]) {
    testWidgets('a note scrolled by the wheel while another window has the '
        'keyboard stays there when the person comes back$name', (tester) async {
      final scroll = await pumpWriting(tester, longNote);
      scroll.jumpTo(100);
      await tester.pump();

      await _focusWindow(tester, isFocused: false);
      await turnWheel(
        tester,
        tester.getCenter(noteTextPlace),
        const Offset(0, 300),
      );
      expect(scroll.pixels, 400);
      await _focusWindow(tester, isFocused: true);
      await comeBack(tester);
      await tester.pumpAndSettle();

      expect(isInField(tester), isTrue);
      expect(scroll.pixels, 400);
      final TextEditingValue(:text, :selection) = noteFieldText(tester).value;
      final before = text.substring(0, selection.extentOffset);
      expect('\n'.allMatches(before).length, caretLine);
    }, variant: onWindows);
  }

  testWidgets('a letter being composed as the window goes away stays, and puts '
      'nothing else away', (tester) async {
    await pumpWriting(tester, '[a](https://a.example.com)');
    await insertInNote(tester, '´', isComposing: true);

    await _focusWindow(tester, isFocused: false);
    await _focusWindow(tester, isFocused: true);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    await typeInNote(tester, 'b');

    expect(noteFieldText(tester).body, 'b[a](https://a.example.com)´');
    await letSave(tester);
  }, variant: onWindows);
}
