import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/text/note_text_view.dart';

import '../support/input/press_character.dart';
import '../support/input/write_in_note.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_link_menu.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

/// What is selected in the field.
String _selected(WidgetTester tester) {
  final text = noteFieldText(tester);
  return text.selection.textInside(text.text);
}

void main() {
  testWidgets(
    'changing a link that is in sight does not take the note to where '
    'the caret was',
    (tester) async {
      final scroll = await pumpWriting(tester, longNote);
      // The caret is at the end.
      scroll.jumpTo(0);
      await tester.pump();

      await openLinkMenu(tester, letterPlace(0, 3));
      await pressCharacter(tester, 'e');
      await tester.pumpAndSettle();

      expect(_selected(tester), exampleAddress);
      expect(scroll.pixels, 0);
    },
    variant: onWindows,
  );

  for (final isWriting in [false, true]) {
    testWidgets('the address of a link out of sight comes into it, in a note '
        'that is ${isWriting ? 'written' : 'read'}', (tester) async {
      final pump = isWriting ? pumpWriting : pumpNoteText;
      final scroll = await pump(tester, longNote);
      scroll.jumpTo(0);
      await tester.pump();

      tester.state<NoteTextViewState>(find.byType(NoteTextView)).editLink(1);
      await tester.pumpAndSettle();

      expect(isInField(tester), isTrue);
      expect(_selected(tester), exampleAddress);
      expect(scroll.pixels, greaterThan(500));
    }, variant: onWindows);
  }

  testWidgets('from the menu, an address that opens under the end of the room '
      'comes into sight', (tester) async {
    final address = '$exampleAddress/${'a' * 140}';
    final scroll = await pumpWriting(
      tester,
      [
        for (var line = 0; line < 40; line++) 'linha $line',
        '[casa]($address)',
        for (var line = 41; line < 80; line++) 'linha $line',
      ].join('\n'),
    );
    // The link is in the last line that is seen.
    final linkEnd = letterPlace(40, 0).dy + 12;
    scroll.jumpTo((linkEnd - scroll.viewportDimension).ceilToDouble());
    await tester.pump();
    final before = scroll.pixels;

    await openLinkMenu(tester, letterPlace(40, 3) - Offset(0, before));
    await pressCharacter(tester, 'e');
    await tester.pumpAndSettle();

    expect(_selected(tester), address);
    expect(scroll.pixels, greaterThan(before));
    final letters = tester.state<EditableTextState>(noteField).renderEditable;
    final ends = letters.getEndpointsForSelection(
      noteFieldText(tester).selection,
    );
    final room = tester.getRect(noteTextPlace);
    expect(letters.localToGlobal(ends.first.point).dy, greaterThan(room.top));
    expect(letters.localToGlobal(ends.last.point).dy, lessThan(room.bottom));
  }, variant: onWindows);

  testWidgets('an address that is already written is only selected', (
    tester,
  ) async {
    await pumpWriting(tester, '');
    await insertInNote(tester, exampleAddress);

    await openLinkMenu(tester, letterPlace(0, 3));
    await pressCharacter(tester, 'E');
    await tester.pumpAndSettle();

    expect(noteFieldText(tester).text, exampleAddress);
    expect(_selected(tester), exampleAddress);
    await letSave(tester);
  }, variant: onWindows);
}
