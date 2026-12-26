import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/add_mouse.dart';
import '../support/input/click_on.dart';
import '../support/input/cursor_of_mouse.dart';
import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/write_in_note.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

void main() {
  testWidgets('a press on the room around the text takes the caret to the '
      'nearest letter', (tester) async {
    await pumpWriting(tester, 'primeira\nsegunda\nfim');

    for (final (place, caret) in [
      (const Offset(5, 52), 9),
      (const Offset(5, 3), 0),
      // The middle of the f, and a little to the right of it.
      (const Offset(18 + 6, 16 + 72 + 8), 18),
    ]) {
      await clickInText(tester, place);

      expect(isInField(tester), isTrue, reason: '$place');
      expect(noteFieldText(tester).selection.extentOffset, caret);
    }
  }, variant: onWindows);

  testWidgets('dragging the bar scrolls, and leaves the caret and the focus', (
    tester,
  ) async {
    final scroll = await pumpWriting(tester, longNote);
    scroll.jumpTo(0);
    await tester.pump();
    final caret = noteFieldText(tester).selection;
    final bar = find.descendant(
      of: noteTextPlace,
      matching: find.byKey(const ValueKey('scrollbar')),
    );

    await tester.dragFrom(
      tester.getRect(bar).topCenter + const Offset(0, 10),
      const Offset(0, 200),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(scroll.pixels, greaterThan(100));
    expect(isInField(tester), isTrue);
    expect(noteFieldText(tester).selection, caret);
  }, variant: onWindows);

  testWidgets('a click on the title or on the board takes the focus there, and '
      'the note is read', (tester) async {
    await pumpWriting(tester, 'um');
    await clickOn(tester, noteTitle);
    await tester.pump();
    expect(noteField, findsNothing);
    expect(placeInFocus(tester), titlePlace);

    await clickInText(tester, letterPlace(0, 0));
    expect(isInField(tester), isTrue);
    await tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(noteField, findsNothing);
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('with the focus on a box, a click on another line writes there', (
    tester,
  ) async {
    await pumpNoteText(tester, '[ ] um\ndois');
    await clickInText(tester, letterPlace(0, 1));
    expect(hasFocus(tester, boxOfLine(0)), isTrue);

    await clickInText(tester, letterPlace(1, 1));

    expect(isInField(tester), isTrue);
    await typeInNote(tester, '!');
    expect(noteFieldText(tester).body, '[x] um\ndois!');
    await letSave(tester);
  }, variant: onWindows);

  testWidgets('the mouse writes over the letters, the room around them and the '
      'void', (tester) async {
    await pumpWriting(tester, 'um');
    final corner = tester.getTopLeft(noteTextPlace);
    final mouse = await addMouse(tester);

    for (final place in [
      letterPlace(0, 0),
      const Offset(4, 4),
      const Offset(200, 500),
    ]) {
      await mouse.moveTo(corner + place);
      await tester.pump();
      expect(cursorOfMouse(), SystemMouseCursors.text, reason: '$place');
    }
  }, variant: onWindows);
}
