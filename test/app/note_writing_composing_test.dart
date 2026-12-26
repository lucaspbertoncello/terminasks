import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/write_in_note.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_writing.dart';

const String _link = '[casa](https://a.example.com)';

Future<void> _clickInVoid(WidgetTester tester) {
  return clickInText(tester, const Offset(200, 300));
}

/// Between the c and the d of the text with the composed letter.
Future<void> _clickOnLetter(WidgetTester tester) {
  return clickInText(tester, letterPlace(0, 13) - const Offset(3, 0));
}

Future<void> _pressEnd(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.end);
  await tester.pump();
}

/// Writes `´` before the link of a note, still being composed.
Future<void> _compose(WidgetTester tester) async {
  await pumpWriting(tester, 'ab $_link cdef');
  noteFieldText(tester).selection = const TextSelection.collapsed(offset: 2);
  await tester.pump();
  await insertInNote(tester, '´', isComposing: true);
  expect(shownInNote(tester), 'ab´ [casa]↗ cdef');
}

void main() {
  for (final (name, goAway, end) in [
    ('a click in the void', _clickInVoid, 'cdefx'),
    ('a click on another letter', _clickOnLetter, 'cxdef'),
    ('End', _pressEnd, 'cdefx'),
  ]) {
    testWidgets('$name in the middle of a composition keeps the address of the '
        'link that is jumped over', (tester) async {
      await _compose(tester);

      await goAway(tester);
      await typeInNote(tester, 'x');
      await letSave(tester);

      expect(await savedBody(tester), 'ab´ $_link $end');
    }, variant: onWindows);

    testWidgets('$name in the middle of a composition, and then Esc, keeps it '
        'too', (tester) async {
      await _compose(tester);

      await goAway(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await letSave(tester);

      expect(await savedBody(tester), 'ab´ $_link cdef');
    }, variant: onWindows);
  }

  testWidgets('Shift and a click in the void select from the letter that is '
      'being composed to the end, also when that puts an address away', (
    tester,
  ) async {
    const address = 'https://frete.example.com/a/b/c/d/e/f/g';
    await pumpWriting(tester, ' fim');
    noteFieldText(tester).selection = const TextSelection.collapsed(offset: 0);
    await insertInNote(tester, address);
    await insertInNote(tester, '"', isComposing: true);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await _clickInVoid(tester);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    expect(tester.takeException(), isNull);
    final text = noteFieldText(tester);
    expect(shownInNote(tester), '[frete.example.com]↗" fim');
    expect(text.selection.textInside(text.text), ' fim');
    expect(text.selection.extentOffset, text.text.length);
  }, variant: onWindows);

  for (final (name, goAway, isStillWriting) in [
    (
      'a click out of the panel',
      (WidgetTester tester) =>
          tester.tapAt(const Offset(300, 950), kind: PointerDeviceKind.mouse),
      false,
    ),
    (
      'a click on another letter',
      (WidgetTester tester) => clickInText(tester, letterPlace(0, 5)),
      true,
    ),
  ]) {
    testWidgets('$name in the middle of a composition cuts it to what fits', (
      tester,
    ) async {
      final almost = 'x' * 19999;
      await pumpWriting(tester, almost);
      noteFieldText(tester).selection = const TextSelection.collapsed(
        offset: 0,
      );
      await insertInNote(tester, 'ab', isComposing: true);
      // While it scrolls to the caret, it hears no click.
      await tester.pumpAndSettle();

      await goAway(tester);
      await tester.pump();

      expect(isInField(tester), isStillWriting);
      expect(noteFieldText(tester).text, 'a$almost');
      await letSave(tester);
      expect(await savedBody(tester), 'a$almost');
    }, variant: onWindows);
  }
}
