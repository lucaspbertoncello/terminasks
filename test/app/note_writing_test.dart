import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/notes/text/note_reading.dart';

import '../support/input/press_character.dart';
import '../support/input/write_in_note.dart';
import '../support/look/shown_lines.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_writing.dart';

void main() {
  for (final key in ['Enter', 'i', 'e']) {
    testWidgets('$key on the text goes to the writing, at its end', (
      tester,
    ) async {
      await pumpNoteText(tester, 'um\ndois');

      final isTaken = key == 'Enter'
          ? await tester.sendKeyEvent(LogicalKeyboardKey.enter)
          : await pressCharacter(tester, key);
      await tester.pump();

      expect(isTaken, isTrue);
      expect(isInField(tester), isTrue);
      expect(find.byType(NoteReading), findsNothing);
      expect(noteFieldText(tester).selection.extentOffset, 7);
    }, variant: onWindows);
  }

  for (final (name, place, caret) in [
    ('a line writes at its end', letterPlace(1, 1), 11),
    ('the void writes at the end of the text', const Offset(200, 700), 16),
  ]) {
    testWidgets('a click on $name', (tester) async {
      await pumpNoteText(tester, 'primeira\ndo\nfim.');

      await clickInText(tester, place);

      expect(isInField(tester), isTrue);
      expect(noteFieldText(tester).selection.extentOffset, caret);
    }, variant: onWindows);
  }

  testWidgets('Enter in the title goes to the end of the text', (tester) async {
    await pumpNoteText(tester, 'um\ndois');
    await tabTo(tester, titlePlace);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(isInField(tester), isTrue);
    expect(noteFieldText(tester).selection.extentOffset, 7);
  }, variant: onWindows);

  testWidgets('what is written is saved 700 ms later, with each address in '
      'full, and the caret stays where it is', (tester) async {
    await pumpWriting(tester, 'ver');

    await typeInNote(tester, ' [a](https://a.example.com)!');
    expect(find.text('editando…'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await letSave(tester);

    expect(find.text('salvo'), findsOneWidget);
    expect(await savedBody(tester), 'ver [a](https://a.example.com)!');
    expect(shownInNote(tester), 'ver [a]↗!');
    expect(noteFieldText(tester).selection.extentOffset, 8);
  }, variant: onWindows);

  testWidgets('Esc goes back to the reading, with the focus, and the note '
      'stays open', (tester) async {
    await pumpWriting(tester, 'um');
    await typeInNote(tester, ' dois');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();

    expect(noteField, findsNothing);
    expect(placeInFocus(tester), textPlace);
    expect(shownTexts(tester).single.text.toPlainText(), 'um dois');
    await letSave(tester);
  }, variant: onWindows);

  testWidgets('leaving puts the last address away, and saves nothing for it', (
    tester,
  ) async {
    await pumpWriting(tester, '');
    await typeInNote(tester, 'https://a.example.com/x');
    await letSave(tester);
    expect(shownInNote(tester), 'https://a.example.com/x');

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(shownTexts(tester).single.text.toPlainText(), 'a.example.com');
    expect(shownInNote(tester), '[a.example.com]↗');
    expect(find.text('salvo'), findsOneWidget);
    expect(find.text('editando…'), findsNothing);
    await letSave(tester);
    expect(await savedBody(tester), 'https://a.example.com/x');

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await typeInNote(tester, '!');
    await letSave(tester);
    expect(
      await savedBody(tester),
      '[a.example.com](https://a.example.com/x)!',
    );
  }, variant: onWindows);
}
