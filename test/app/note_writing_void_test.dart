import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/write_in_note.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_writing.dart';

// Before the letter 3 of the first line.
final Offset _inFirstLine = letterPlace(0, 3) - const Offset(3, 0);

void main() {
  testWidgets('a press in the void takes the caret to the end of the text', (
    tester,
  ) async {
    await pumpWriting(tester, 'uma linha');
    await tester.sendKeyEvent(LogicalKeyboardKey.home);

    await clickInText(tester, letterPlace(0, 2) + const Offset(0, 300));

    expect(isInField(tester), isTrue);
    expect(noteFieldText(tester).selection.extentOffset, 9);
  }, variant: onWindows);

  testWidgets('a press in the room of the bar, when there is none, goes on '
      'writing', (tester) async {
    await pumpWriting(tester, 'uma linha');
    final edge = tester.getSize(noteTextPlace).width - 5;

    for (final height in [28.0, 400.0]) {
      await clickInText(tester, Offset(edge, height));
      expect(isInField(tester), isTrue, reason: '$height');
    }

    await typeInNote(tester, 'x');
    expect(noteFieldText(tester).text, 'uma linhax');
    await letSave(tester);
  }, variant: onWindows);

  testWidgets('a long press on the room under the last line takes the caret to '
      'the nearest letter, and not to the end', (tester) async {
    await pumpWriting(tester, 'primeira\nsegunda\nfim');

    // The middle of the f, and a little to the right of it.
    final press = await tester.startGesture(
      tester.getTopLeft(noteTextPlace) + const Offset(18 + 6, 16 + 72 + 8),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 200));
    await press.up();
    await tester.pump(kDoubleTapTimeout);

    expect(noteFieldText(tester).selection.extentOffset, 18);
  }, variant: onWindows);

  testWidgets('a drag from the void selects back from the end of the text', (
    tester,
  ) async {
    await pumpWriting(tester, 'primeira linha\nsegunda linha');
    final corner = tester.getTopLeft(noteTextPlace);
    const start = Offset(200, 300);

    final mouse = await tester.startGesture(
      corner + start,
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveTo(corner + _inFirstLine);
    await tester.pump();
    expect(
      noteFieldText(tester).selection,
      const TextSelection(baseOffset: 28, extentOffset: 3),
    );

    await mouse.moveTo(corner + start);
    await mouse.up();
    await tester.pump(kDoubleTapTimeout);
    expect(
      noteFieldText(tester).selection,
      const TextSelection.collapsed(offset: 28),
    );
    expect(isInField(tester), isTrue);
  }, variant: onWindows);

  testWidgets('a press in the void with Shift selects up to the end', (
    tester,
  ) async {
    await pumpWriting(tester, 'primeira linha\nsegunda linha');
    await clickInText(tester, _inFirstLine);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await clickInText(tester, const Offset(200, 300));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    expect(
      noteFieldText(tester).selection,
      const TextSelection(baseOffset: 3, extentOffset: 28),
    );
  }, variant: onWindows);
}
