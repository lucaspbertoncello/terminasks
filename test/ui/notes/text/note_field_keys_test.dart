import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_with_control.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/input/write_in_note.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_note_field.dart';

/// Lines of four letters. A page of the room, of 600 px, walks 21 of them.
final String _long = [
  for (var line = 0; line < 100; line++) '$line'.padLeft(4, '0'),
].join('\n');

/// The place of the letter [column] of the line [line] of [_long].
int _at(int line, int column) => line * 5 + column;

void main() {
  testWidgets('Page Down and Page Up walk a page, with the column and the '
      'scroll', (tester) async {
    final note = await pumpNoteField(tester, _long);
    note.text.selection = TextSelection.collapsed(offset: _at(3, 2));

    for (final (key, line, scroll) in [
      (LogicalKeyboardKey.pageDown, 24, 504),
      (LogicalKeyboardKey.pageDown, 45, 1008),
      (LogicalKeyboardKey.pageUp, 24, 504),
      (LogicalKeyboardKey.pageUp, 3, 0),
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pumpAndSettle();
      expect(
        note.text.selection,
        TextSelection.collapsed(offset: _at(line, 2)),
      );
      expect(note.scroll.offset, scroll);
    }
  }, variant: onWindows);

  testWidgets('the column comes back after a page that ends in a shorter '
      'line', (tester) async {
    final lines = _long.split('\n')..[24] = '';
    final note = await pumpNoteField(tester, lines.join('\n'));
    note.text.selection = TextSelection.collapsed(offset: _at(3, 2));

    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    expect(note.text.selection.extentOffset, _at(24, 0));
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);

    expect(note.text.selection.extentOffset, _at(45, 2) - 4);
    await tester.pumpAndSettle();
  }, variant: onWindows);

  testWidgets('when the caret went somewhere else, a page starts from there', (
    tester,
  ) async {
    final note = await pumpNoteField(tester, _long);
    note.text.selection = TextSelection.collapsed(offset: _at(3, 2));
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    note.text.selection = TextSelection.collapsed(offset: _at(60, 1));

    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();

    expect(note.text.selection.extentOffset, _at(81, 1));
  }, variant: onWindows);

  testWidgets('with Shift a page is selected, and with Ctrl nothing walks', (
    tester,
  ) async {
    final note = await pumpNoteField(tester, _long);
    note.text.selection = TextSelection.collapsed(offset: _at(3, 2));

    await pressWithShift(tester, LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    final selected = TextSelection(
      baseOffset: _at(3, 2),
      extentOffset: _at(24, 2),
    );
    expect(note.text.selection, selected);

    await pressWithControl(tester, LogicalKeyboardKey.pageDown);
    await tester.pumpAndSettle();
    expect(note.text.selection, selected);
  }, variant: onWindows);

  testWidgets('from the last page the caret goes to the last line, and then to '
      'the end', (tester) async {
    final note = await pumpNoteField(tester, _long);
    note.text.selection = TextSelection.collapsed(offset: _at(90, 2));

    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    expect(note.text.selection.extentOffset, _at(99, 2));
    await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
    expect(note.text.selection.extentOffset, _at(99, 4));
    await tester.pumpAndSettle();
    expect(note.scroll.offset, note.scroll.position.maxScrollExtent);
  }, variant: onWindows);

  testWidgets('Ctrl+End and Ctrl+Home go to the ends, in sight', (
    tester,
  ) async {
    final note = await pumpNoteField(tester, _long);

    await pressWithControl(tester, LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(note.text.selection.extentOffset, _long.length);
    expect(note.scroll.offset, note.scroll.position.maxScrollExtent);

    await pressWithControl(tester, LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(note.text.selection.extentOffset, 0);
    expect(note.scroll.offset, 0);
  }, variant: onWindows);

  testWidgets('Shift+Enter, and Enter over a selection, break the line without '
      'going on with the list', (tester) async {
    final note = await pumpNoteField(tester, '- um');
    note.text.placeCaret();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await pressEnterInNote(tester);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(note.text.text, '- um\n');

    note.text.selection = const TextSelection(baseOffset: 3, extentOffset: 5);
    await pressEnterInNote(tester);
    expect(note.text.text, '- u\n');
  }, variant: onWindows);

  for (final modifier in [
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.metaLeft,
  ]) {
    testWidgets('Enter with ${modifier.keyLabel} turns a box, and breaks no '
        'line where there is none', (tester) async {
      final note = await pumpNoteField(tester, 'um\n[ ] dois');
      note.text.placeCaret(line: 0);

      await tester.sendKeyDownEvent(modifier);
      await pressEnterInNote(tester);
      expect(note.text.text, 'um\n[ ] dois');

      note.text.placeCaret();
      await pressEnterInNote(tester);
      expect(note.text.text, 'um\n[x] dois');
      await tester.sendKeyUpEvent(modifier);
    }, variant: onWindows);
  }

  testWidgets('holding Ctrl+Enter turns the box once', (tester) async {
    final note = await pumpNoteField(tester, '[ ] um');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    expect(await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter), isTrue);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);

    expect(note.text.text, '[x] um');
  }, variant: onWindows);

  testWidgets('in a full note, Enter at the end of an item changes nothing', (
    tester,
  ) async {
    final body = '- ${'x' * 19998}';
    final note = await pumpNoteField(tester, body);
    note.text.placeCaret();

    await pressEnterInNote(tester);

    expect(note.text.text, body);
    expect(note.told, isEmpty);
  }, variant: onWindows);

  testWidgets('while a letter is composed, Enter is of who composes it', (
    tester,
  ) async {
    final note = await pumpNoteField(tester, '- um');
    note.text.placeCaret();
    await insertInNote(tester, 'に', isComposing: true);

    expect(await tester.sendKeyEvent(LogicalKeyboardKey.enter), isFalse);

    expect(note.text.text, '- umに');
  }, variant: onWindows);
}
