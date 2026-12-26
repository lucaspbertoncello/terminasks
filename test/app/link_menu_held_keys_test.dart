import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/press_character.dart';
import '../support/input/write_in_note.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

void main() {
  testWidgets('an Esc that is held closes the menu, and not the writing', (
    tester,
  ) async {
    await pumpWriting(tester, '[casa]($exampleAddress)');
    await openLinkMenu(tester, letterPlace(0, 3));
    const esc = LogicalKeyboardKey.escape;

    await tester.sendKeyDownEvent(esc);
    await tester.pumpAndSettle();
    await tester.sendKeyRepeatEvent(esc);
    await tester.sendKeyUpEvent(esc);
    await tester.pump();

    expect(linkMenu, findsNothing);
    expect(isInField(tester), isTrue);
  }, variant: onWindows);

  testWidgets('a letter of the menu that is held writes nothing in the note', (
    tester,
  ) async {
    await pumpWriting(tester, '[casa]($exampleAddress)');
    await openLinkMenu(tester, letterPlace(0, 3));
    const key = LogicalKeyboardKey.keyC;

    await tester.sendKeyDownEvent(key, character: 'c');
    await tester.pumpAndSettle();
    expect(isInField(tester), isTrue);

    // What the app does not take, the system writes.
    expect(await tester.sendKeyRepeatEvent(key, character: 'c'), isTrue);
    await tester.sendKeyUpEvent(key);
    expect(await pressCharacter(tester, 'c'), isFalse);
    await tester.pump(const Duration(seconds: 2));
  }, variant: onWindows);

  testWidgets('the letter of the menu that is held does not write over the '
      'address', (tester) async {
    await pumpNoteText(tester, '[casa]($exampleAddress)');
    await openLinkMenu(tester, letterPlace(0, 1));
    const key = LogicalKeyboardKey.keyE;

    await tester.sendKeyDownEvent(key, character: 'e');
    await tester.pumpAndSettle();
    final text = noteFieldText(tester);
    expect(text.selection.textInside(text.text), exampleAddress);

    expect(await tester.sendKeyRepeatEvent(key, character: 'e'), isTrue);
    await tester.sendKeyUpEvent(key);
  }, variant: onWindows);
}
