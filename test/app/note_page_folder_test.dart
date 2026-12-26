import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/input/click_on.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_choice_list.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_notes_list.dart';
import '../support/pump/pump_open_note.dart';

/// Opens the list of the folders with the keyboard.
Future<void> _openList(WidgetTester tester) async {
  await tabTo(tester, folderOfNotePlace);
  await tester.sendKeyEvent(LogicalKeyboardKey.enter);
  await settleLayer(tester);
  expect(noteFolderList, findsOneWidget);
}

void main() {
  testWidgets('another folder takes the note there, with its date, and says '
      'nothing of the saving', (tester) async {
    await pumpOpenNote(tester);
    final before = await savedRows(tester, 'notes');
    await _openList(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await pressAndWait(tester, LogicalKeyboardKey.enter);

    expect(find.text('pasta: casa'), findsOneWidget);
    expect(find.text('editando…'), findsNothing);
    expect(placeInFocus(tester), folderOfNotePlace);
    final after = await savedRows(tester, 'notes');
    final note = before.singleWhere((row) => row['id'] == 'gifts');
    expect(after.singleWhere((row) => row['id'] == 'gifts'), {
      ...note,
      'folder_id': 'house',
    });

    await clickOn(tester, find.text('‹'));
    await settleLayer(tester);
    expect(
      find.descendant(
        of: listPart('folder:house'),
        matching: listPart('note:gifts'),
      ),
      findsOneWidget,
    );
  }, variant: onWindows);

  testWidgets('a folder that is refused stays as it was, and the status bar '
      'says why', (tester) async {
    await pumpOpenNote(tester);
    await refuse(tester, 'notes');
    await _openList(tester);

    await clickOn(tester, choiceAt(2));
    await waitForWrite(tester);

    expect(find.text('pasta: raiz'), findsOneWidget);
    expect(find.byKey(const ValueKey('message')), findsOneWidget);
    expect(placeInFocus(tester), folderOfNotePlace);
  }, variant: onWindows);

  testWidgets('Esc closes the list, another goes back to the notes, and '
      'another closes the panel', (tester) async {
    await pumpOpenNote(tester);
    await _openList(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(noteFolderList, findsNothing);
    expect(titleOfNote, findsOneWidget);
    expect(placeInFocus(tester), folderOfNotePlace);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(titleOfList, findsOneWidget);
  }, variant: onWindows);
}
