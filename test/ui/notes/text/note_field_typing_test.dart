import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fakes/fake_clipboard.dart';
import '../../../support/input/press_with_control.dart';
import '../../../support/input/write_in_note.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_note_field.dart';

const String _link = '[casa](https://a.example.com/x)';

Future<void> _paste(WidgetTester tester) {
  return pressWithControl(tester, LogicalKeyboardKey.keyV);
}

void main() {
  testWidgets('another address over the word of a link is undone and done '
      'again', (tester) async {
    FakeClipboard(tester, 'https://b.example.com/y');
    final note = await pumpNoteField(tester, _link);
    await waitInNote(tester);
    note.text.selection = const TextSelection(baseOffset: 1, extentOffset: 5);
    await _paste(tester);
    await waitInNote(tester);
    expect(note.text.body, '[casa](https://b.example.com/y)');

    await undoInNote(tester);
    expect(note.text.body, _link);
    await waitInNote(tester);

    await pressWithControl(tester, LogicalKeyboardKey.keyY);
    expect(note.text.body, '[casa](https://b.example.com/y)');
    expect(note.told, [
      '[casa](https://b.example.com/y)',
      _link,
      '[casa](https://b.example.com/y)',
    ]);
    await tester.pump(const Duration(seconds: 2));
  }, variant: onWindows);

  testWidgets('a pasted text with the mark of an address of the note makes no '
      'link', (tester) async {
    final clipboard = FakeClipboard(tester);
    final note = await pumpNoteField(tester, _link);
    final [mark] = [
      for (final letter in note.text.text.split(''))
        if (note.text.marks.addressOf(letter) != null) letter,
    ];
    clipboard.text = 'a${mark}b';

    await _paste(tester);

    expect(note.text.body, 'ab$_link');
  }, variant: onWindows);

  testWidgets('a pasted break of Windows is one break', (tester) async {
    FakeClipboard(tester, 'um\r\ndois\rtrês');
    final note = await pumpNoteField(tester, '');

    await _paste(tester);

    expect(note.text.text, 'um\ndois\ntrês');
  }, variant: onWindows);

  testWidgets('a clipboard that nobody can read changes nothing', (
    tester,
  ) async {
    FakeClipboard(tester).isHeld = true;
    final note = await pumpNoteField(tester, 'um');

    await _paste(tester);

    expect(tester.takeException(), isA<PlatformException>());
    expect(note.text.text, 'um');
  }, variant: onWindows);

  testWidgets('with nothing selected, copying leaves the clipboard as it is', (
    tester,
  ) async {
    final clipboard = FakeClipboard(tester, 'bolo');
    await pumpNoteField(tester, 'um');

    await pressWithControl(tester, LogicalKeyboardKey.keyC);
    await pressWithControl(tester, LogicalKeyboardKey.keyX);

    expect(clipboard.text, 'bolo');
    expect(shownInNote(tester), 'um');
  }, variant: onWindows);

  testWidgets('a dead key in the middle of an address puts nothing away until '
      'its letter comes', (tester) async {
    final note = await pumpNoteField(tester, '');
    await typeInNote(tester, '[casa](https://a.example.com)');
    expect(shownInNote(tester), '[casa]↗');
    await waitInNote(tester);

    await typeInNote(tester, ' [rua](https://b.example.com/');
    await insertInNote(tester, '´', isComposing: true);
    expect(shownInNote(tester), '[casa]↗ [rua](https://b.example.com/´');

    await insertInNote(tester, 'á');
    await typeInNote(tester, ')');
    expect(shownInNote(tester), '[casa]↗ [rua]↗');
    expect(
      note.text.body,
      '[casa](https://a.example.com) [rua](https://b.example.com/á)',
    );
  }, variant: onWindows);

  testWidgets('a full note takes no composed letter, and can be erased', (
    tester,
  ) async {
    final note = await pumpNoteField(tester, 'x' * 20000);
    note.text.placeCaret();
    await waitInNote(tester);

    await insertInNote(tester, '´', isComposing: true);
    await insertInNote(tester, 'á');
    expect(note.text.text, 'x' * 20000);

    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    expect(note.text.text, 'x' * 19999);
    await insertInNote(tester, '´', isComposing: true);
    await insertInNote(tester, 'á');
    expect(note.text.text, '${'x' * 19999}á');
  }, variant: onWindows);

  testWidgets('leaving in the middle of a composition keeps what fits of it', (
    tester,
  ) async {
    final note = await pumpNoteField(tester, 'x' * 19999);
    note.text.placeCaret();
    await waitInNote(tester);
    await insertInNote(tester, 'ab', isComposing: true);

    note.focus.unfocus();
    await tester.pump();

    expect(note.text.text, '${'x' * 19999}a');
    expect(note.told.last, '${'x' * 19999}a');
    expect(note.leaves, 1);
  }, variant: onWindows);

  testWidgets('an undo where there is nothing to undo leaves the caret', (
    tester,
  ) async {
    final note = await pumpNoteField(tester, 'um dois');
    await waitInNote(tester);
    note.text.selection = const TextSelection.collapsed(offset: 4);
    await typeInNote(tester, 'a');
    await waitInNote(tester);
    await undoInNote(tester);
    expect(note.text.selection.extentOffset, 4);
    note.text.selection = const TextSelection.collapsed(offset: 1);

    await undoInNote(tester);

    expect(note.text.text, 'um dois');
    expect(note.text.selection.extentOffset, 1);
  }, variant: onWindows);
}
