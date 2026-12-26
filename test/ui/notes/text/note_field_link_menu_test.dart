import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/input/press_and_go.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_note_field.dart';
import '../../../support/pump/pump_writing.dart';

const String _b = 'mailto:ana@example.com';

const TextSelection _selected = TextSelection(baseOffset: 18, extentOffset: 20);

/// Shows `[casa]↗ e [ana]↗ fim`, where the arrow of the first link is at 6,
/// the word of the second one starts at 11 and its arrow is at 15, with a
/// stretch of its end selected.
Future<WrittenNote> _pumpSelected(WidgetTester tester) async {
  final note = await pumpNoteField(
    tester,
    '[casa](https://a.example.com) e [ana]($_b) fim',
  );
  note.text.selection = _selected;
  await tester.pump();
  return note;
}

void main() {
  for (final (name, column) in [('word', 12), ('arrow', 15)]) {
    testWidgets('the right button on the $name of a link asks for its menu '
        'there', (tester) async {
      final note = await _pumpSelected(tester);

      final at = letterPlace(0, column);
      await pressAndGo(tester, at, buttons: kSecondaryButton);

      expect(note.menus, [(link: 1, address: _b, at: at)]);
      expect(note.opened, isEmpty);
      expect(note.text.selection, _selected);
    }, variant: onWindows);
  }

  testWidgets('the right button out of the links asks for no menu', (
    tester,
  ) async {
    final note = await _pumpSelected(tester);

    await pressAndGo(tester, letterPlace(0, 8), buttons: kSecondaryButton);
    await pressAndGo(tester, letterPlace(0, 0), buttons: kSecondaryButton);
    await pressAndGo(
      tester,
      letterPlace(0, 6),
      to: letterPlace(0, 8),
      buttons: kSecondaryButton,
    );

    expect(note.menus, isEmpty);
  }, variant: onWindows);
}
