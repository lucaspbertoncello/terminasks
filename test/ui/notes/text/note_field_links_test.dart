import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_and_go.dart';
import '../../../support/input/write_in_note.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_note_field.dart';
import '../../../support/pump/pump_writing.dart';

const String _a = 'https://a.example.com';

/// `[casa]↗ e [ana]↗ fim`, where the letters of the first word start at 1, its
/// arrow is at 6, the second word starts at 11 and its arrow is at 15.
const String _twoLinks = '[casa]($_a) e [ana](mailto:ana@example.com) fim';

void main() {
  const selected = TextSelection(baseOffset: 18, extentOffset: 20);

  /// Shows [body] with a stretch of its end selected.
  Future<WrittenNote> pumpSelected(WidgetTester tester, String body) async {
    final note = await pumpNoteField(tester, body);
    note.text.selection = selected;
    await tester.pump();
    return note;
  }

  testWidgets('a click on the arrow opens the link, and touches neither the '
      'caret nor what is selected', (tester) async {
    final note = await pumpSelected(tester, _twoLinks);
    expect(shownInNote(tester), '[casa]↗ e [ana]↗ fim');

    await pressAndGo(tester, letterPlace(0, 15));
    expect(note.opened, [1]);
    await pressAndGo(tester, letterPlace(0, 6));

    expect(note.opened, [1, 0]);
    expect(note.text.selection, selected);
    expect(note.focus.hasFocus, isTrue);
    expect(note.leaves, 0);
  }, variant: onWindows);

  for (final (name, key) in [
    ('Ctrl', LogicalKeyboardKey.controlLeft),
    ('Cmd', LogicalKeyboardKey.metaLeft),
  ]) {
    testWidgets('a click on the word with $name opens the link too', (
      tester,
    ) async {
      final note = await pumpSelected(tester, _twoLinks);

      await holdingKey(
        tester,
        key,
        () => pressAndGo(tester, letterPlace(0, 12)),
      );

      expect(note.opened, [1]);
      expect(note.text.selection, selected);
    }, variant: onWindows);
  }

  testWidgets('a click on the word alone takes the caret there', (
    tester,
  ) async {
    final note = await pumpSelected(tester, _twoLinks);

    await pressAndGo(tester, letterPlace(0, 3) - const Offset(3, 0));

    expect(note.opened, isEmpty);
    expect(note.text.selection, const TextSelection.collapsed(offset: 3));
  }, variant: onWindows);

  for (final (name, to) in [
    ('out of the links', letterPlace(0, 8)),
    ('in the void', const Offset(200, 300)),
    ('on another link', letterPlace(0, 15)),
  ]) {
    testWidgets('a press on an arrow that is let go $name opens nothing and '
        'selects nothing', (tester) async {
      final note = await pumpSelected(tester, _twoLinks);

      await pressAndGo(tester, letterPlace(0, 6), to: to);

      expect(note.opened, isEmpty);
      expect(note.text.selection, selected);
    }, variant: onWindows);
  }

  testWidgets('a press that starts out of a link is of the text, also when it '
      'ends on an arrow', (tester) async {
    final note = await pumpSelected(tester, _twoLinks);

    await pressAndGo(tester, letterPlace(0, 8), to: letterPlace(0, 6));

    expect(note.opened, isEmpty);
    expect(note.text.selection, isNot(selected));
  }, variant: onWindows);

  // `[casa](` and the address, and then the address alone.
  for (final (name, body, column) in [
    ('the word of a link written in full', '[casa]($_a', 3),
    ('its address', '[casa]($_a', 12),
    ('an address alone', '$_a$_a', 5),
  ]) {
    testWidgets('$name opens with Ctrl, and a click alone takes the caret '
        'there', (tester) async {
      final note = await pumpNoteField(tester, '');
      // It stays written while the caret is in it.
      await insertInNote(tester, body);
      if (body.startsWith('[')) {
        await insertInNote(tester, ')');
        note.text.value = TextEditingValue(
          text: '$body)',
          selection: const TextSelection.collapsed(offset: 10),
        );
        await tester.pump();
      }
      expect(shownInNote(tester), isNot(contains('↗')));

      await pressAndGo(tester, letterPlace(0, column) - const Offset(3, 0));
      expect(note.opened, isEmpty);
      expect(note.text.selection, TextSelection.collapsed(offset: column));

      await holdingKey(
        tester,
        LogicalKeyboardKey.controlLeft,
        () => pressAndGo(tester, letterPlace(0, column + 1)),
      );
      expect(note.opened, [0]);
      expect(note.text.selection, TextSelection.collapsed(offset: column));
    }, variant: onWindows);
  }

  testWidgets('a link that breaks in two lines opens from both', (
    tester,
  ) async {
    final note = await pumpNoteField(tester, '${'a ' * 21}[um dois tres]($_a)');

    await holdingKey(tester, LogicalKeyboardKey.controlLeft, () async {
      await pressAndGo(tester, letterPlace(0, 43));
      await pressAndGo(tester, letterPlace(1, 3));
      // After the end of the first line.
      await pressAndGo(tester, letterPlace(1, 30));
    });

    expect(note.opened, [0, 0]);
  }, variant: onWindows);
}
