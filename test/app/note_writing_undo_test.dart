import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/click_on.dart';
import '../support/input/write_in_note.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

void main() {
  testWidgets('what was written before leaving is undone after coming back', (
    tester,
  ) async {
    await pumpWriting(tester, 'um');
    await waitInNote(tester);
    await typeInNote(tester, ' dois');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    await undoInNote(tester);

    expect(shownInNote(tester), 'um');
    await letSave(tester);
  }, variant: onWindows);

  testWidgets('a box turned while the note is read is undone in the field', (
    tester,
  ) async {
    await pumpNoteText(tester, '[ ] um');
    await waitInNote(tester);
    await clickInText(tester, letterPlace(0, 1));
    expect(noteFieldText(tester).body, '[x] um');
    await waitInNote(tester);

    // Under the text: the whole line is the box.
    await clickInText(tester, letterPlace(8, 1));
    expect(isInField(tester), isTrue);
    await undoInNote(tester);

    expect(noteFieldText(tester).body, '[ ] um');
    await letSave(tester);
  }, variant: onWindows);

  testWidgets('undoing a box turned at the end of a long note shows it', (
    tester,
  ) async {
    final body = '$longNote\n[ ] no fim\nfim';
    final scroll = await pumpNoteText(tester, body);
    await waitInNote(tester);
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pump();
    final place = scroll.pixels;
    await clickOn(tester, boxOfLine(80));
    await waitInNote(tester);
    expect(noteFieldText(tester).body, '$longNote\n[x] no fim\nfim');
    await tester.tapAt(letterAt(tester, 81, 1), kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(milliseconds: 500));
    expect(isInField(tester), isTrue);

    await undoInNote(tester);
    await tester.pumpAndSettle();

    final text = noteFieldText(tester);
    expect(text.body, body);
    expect(text.selection.extentOffset, text.text.length - '\nfim'.length);
    expect(scroll.pixels, place);
    await letSave(tester);
  }, variant: onWindows);

  testWidgets('undoing the first letter written at the end of a long note '
      'stays there', (tester) async {
    final scroll = await pumpNoteText(tester, longNote);
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pump();
    await clickInText(tester, const Offset(300, 700));
    await waitInNote(tester);
    final (caret, place) = (noteFieldText(tester).selection, scroll.pixels);
    expect(place, greaterThan(100));

    await typeInNote(tester, 'a');
    await waitInNote(tester);
    await undoInNote(tester);
    await tester.pumpAndSettle();

    expect(noteFieldText(tester).selection, caret);
    expect(scroll.pixels, place);
    await letSave(tester);
  }, variant: onWindows);
}
