import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/click_on.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';
import '../support/pump/pump_open_note.dart';

/// What the time between the last letter and the saving is.
const Duration _pause = Duration(milliseconds: 700);

Future<Object?> _savedTitle(WidgetTester tester, String id) async {
  final rows = await savedRows(tester, 'notes');
  return rows.singleWhere((row) => row['id'] == id)['title'];
}

void main() {
  testWidgets('a note that opens has the focus on its text, and nothing of its '
      'title selected', (tester) async {
    await pumpNotes(tester);

    await clickOn(tester, listPart('note:gifts', 'name'));
    await tester.pump();

    expect(titleOfNote, findsOneWidget);
    expect(titleText(tester).text, 'ideias de presente');
    expect(placeInFocus(tester), textPlace);
    expect(titleText(tester).selection.isCollapsed, isTrue);
    await settleLayer(tester);
  }, variant: onWindows);

  testWidgets('the title is saved 700 ms after the last letter', (
    tester,
  ) async {
    await pumpOpenNote(tester);

    await tabTo(tester, titlePlace);
    await writeText(tester, 'presentes');
    expect(find.text('editando…'), findsOneWidget);
    await tester.pump(_pause);
    await waitForWrite(tester);

    expect(find.text('salvo'), findsOneWidget);
    expect(await _savedTitle(tester, 'gifts'), 'presentes');
    expect(titleText(tester).text, 'presentes');
  }, variant: onWindows);

  testWidgets('an emptied title stays empty while the note is open, and it is '
      'sem título in the list and when it opens again', (tester) async {
    await pumpOpenNote(tester);

    await tabTo(tester, titlePlace);
    await writeText(tester, '');
    await tester.pump(_pause);
    await waitForWrite(tester);
    expect(await _savedTitle(tester, 'gifts'), 'sem título');
    expect(titleText(tester).text, isEmpty);
    expect(find.text('título'), findsOneWidget);

    await clickOn(tester, find.text('‹'));
    await settleLayer(tester);
    final row = find.descendant(
      of: listPart('note:gifts'),
      matching: find.text('sem título'),
    );
    expect(row, findsOneWidget);

    await clickOn(tester, row);
    await settleLayer(tester);
    expect(titleText(tester).text, 'sem título');
  }, variant: onWindows);

  testWidgets('a title emptied and still to be saved opens again as sem '
      'título', (tester) async {
    await pumpOpenNote(tester);
    final turn = holdWrites(tester);
    await tabTo(tester, titlePlace);
    await writeText(tester, '');

    await clickOn(tester, notesButton);
    await tester.pump();
    await clickOn(tester, notesButton);
    await settleLayer(tester);

    expect(titleText(tester).text, 'sem título');
    turn.complete();
    await waitForWrite(tester);
  }, variant: onWindows);

  testWidgets('Esc in the title goes to the text, and Enter leaves the page '
      'open', (tester) async {
    await pumpOpenNote(tester);
    await tabTo(tester, titlePlace);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(titleOfNote, findsOneWidget);
    expect(placeInFocus(tester), titlePlace);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(titleOfNote, findsOneWidget);
    expect(placeInFocus(tester), textPlace);
  }, variant: onWindows);

  testWidgets('the arrows, Home and End are of the text of the title', (
    tester,
  ) async {
    await pumpOpenNote(tester, id: 'moving');
    await tabTo(tester, titlePlace);

    for (final (key, caret) in [
      (LogicalKeyboardKey.home, 0),
      (LogicalKeyboardKey.arrowRight, 1),
      (LogicalKeyboardKey.end, 7),
      (LogicalKeyboardKey.arrowLeft, 6),
      (LogicalKeyboardKey.arrowUp, 0),
      (LogicalKeyboardKey.arrowDown, 7),
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      final selection = titleText(tester).selection;
      expect(selection.isCollapsed, isTrue, reason: key.keyLabel);
      expect(selection.extentOffset, caret, reason: key.keyLabel);
    }
  }, variant: onWindows);
}
