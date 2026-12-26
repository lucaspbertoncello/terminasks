import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';

import '../support/fakes/fake_clipboard.dart';
import '../support/fakes/fake_link_opener.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_control.dart';
import '../support/input/press_with_shift.dart';
import '../support/input/write_in_note.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_page.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_open_note.dart';
import '../support/pump/pump_writing.dart';
import '../support/tasks/tasks_in_a_row.dart';

const String _address = 'https://feira.example.com/barraca';

const NotesPlace _folderRow = (spot: NotesSpot.folder, id: 'folder');
const NotesPlace _noteRow = (spot: NotesSpot.note, id: 'note');

/// What the only note of the database has in [column].
Future<Object?> _saved(WidgetTester tester, String column) async {
  return (await savedRows(tester, 'notes')).single[column];
}

/// Opens the panel, which has nothing yet, and creates a folder in it.
Future<void> _createFolder(WidgetTester tester) async {
  await pressCharacter(tester, 'b');
  await settleLayer(tester);
  expect(placeInFocus(tester), newNotePlace);

  await tabTo(tester, addFolderPlace);
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  expect(placeInFocus(tester), (spot: NotesSpot.folderName, id: null));
  expect(await savedRows(tester, 'note_folders'), isEmpty);

  await writeText(tester, 'compras');
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  expect(placeInFocus(tester), _folderRow);
  final folders = await savedRows(tester, 'note_folders');
  expect(folders.single['name'], 'compras');
}

/// Creates a note in the folder, and calls it `feira`.
Future<void> _createNote(WidgetTester tester) async {
  await tabTo(tester, (spot: NotesSpot.addNoteIn, id: 'folder'));
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  await settleLayer(tester);
  expect(placeInFocus(tester), titlePlace);
  expect(await _saved(tester, 'folder_id'), 'folder');

  await writeText(tester, 'feira');
  await letSave(tester);
  expect(placeInFocus(tester), titlePlace);
  expect(await _saved(tester, 'title'), 'feira');

  await pressAndWait(tester, LogicalKeyboardKey.enter);
  expect(isInField(tester), isTrue);
}

/// Writes two items and a box, and marks the box.
Future<void> _writeList(WidgetTester tester) async {
  await typeInNote(tester, '- uva');
  await pressEnterInNote(tester);
  await typeInNote(tester, 'pera');
  await pressEnterInNote(tester);
  // An item with nothing in it ends the list.
  await pressEnterInNote(tester);
  await typeInNote(tester, '[ ] sacola');
  await letSave(tester);
  expect(isInField(tester), isTrue);
  expect(await _saved(tester, 'body'), '- uva\n- pera\n[ ] sacola');

  await pressWithControl(tester, LogicalKeyboardKey.enter);
  await letSave(tester);
  expect(isInField(tester), isTrue);
  expect(await _saved(tester, 'body'), '- uva\n- pera\n[x] sacola');
}

/// Writes a word below the box, and pastes an address over it.
Future<void> _pasteLink(WidgetTester tester) async {
  await pressEnterInNote(tester);
  await pressEnterInNote(tester);
  await typeInNote(tester, 'ver mapa');
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await pressWithControl(tester, LogicalKeyboardKey.arrowLeft);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  final field = noteFieldText(tester);
  expect(field.selection.textInside(field.text), 'mapa');

  await pressWithControl(tester, LogicalKeyboardKey.keyV);
  await letSave(tester);
  expect(isInField(tester), isTrue);
  expect(shownInNote(tester), endsWith('ver [mapa]↗'));
  expect(
    await _saved(tester, 'body'),
    '- uva\n- pera\n[x] sacola\nver [mapa]($_address)',
  );
}

/// Goes to the reading, and opens the link from there.
Future<void> _openLink(WidgetTester tester) async {
  await pressAndWait(tester, LogicalKeyboardKey.escape);
  expect(noteField, findsNothing);
  expect(placeInFocus(tester), textPlace);

  // The first Tab goes to the box.
  await pressTab(tester);
  await pressTab(tester);
  expect(hasFocus(tester, linkCalled('mapa')), isTrue);
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  expect(tester.container().read(fakeLinkOpenerProvider).opened, [_address]);
  expect(hasFocus(tester, linkCalled('mapa')), isTrue);
}

/// Takes the note out of the folder, and goes back to the list.
Future<void> _moveToRoot(WidgetTester tester) async {
  // Back from the link: Tab would go on to the board.
  for (var tab = 0; tab < 4; tab++) {
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pump();
  }
  expect(placeInFocus(tester), folderOfNotePlace);
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  await settleLayer(tester);
  expect(noteFolderList, findsOneWidget);
  await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  expect(placeInFocus(tester), folderOfNotePlace);
  expect(find.text('pasta: raiz'), findsOneWidget);
  expect(await _saved(tester, 'folder_id'), isNull);

  await pressAndWait(tester, LogicalKeyboardKey.escape);
  await settleLayer(tester);
  expect(titleOfList, findsOneWidget);
  expect(placeInFocus(tester), _folderRow);
}

/// Deletes the folder, which is empty by now.
Future<void> _deleteFolder(WidgetTester tester) async {
  await tabTo(tester, (spot: NotesSpot.deleteFolder, id: 'folder'));
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  expect(placeInFocus(tester)?.spot, NotesSpot.keep);
  expect(await savedRows(tester, 'note_folders'), hasLength(1));

  // `excluir` comes before `manter`.
  await pressWithShift(tester, LogicalKeyboardKey.tab);
  await tester.pump();
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  expect(await savedRows(tester, 'note_folders'), isEmpty);
  expect(await _saved(tester, 'title'), 'feira');
  expect(placeInFocus(tester), _noteRow);
}

void main() {
  testWidgets('a whole round of the notes needs only the keyboard, with the '
      'focus and the database right at each step', (tester) async {
    FakeClipboard(tester, _address);
    final ids = ['folder', 'note'].iterator;
    await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
      overrides: [
        newIdProvider.overrideWithValue(() => (ids..moveNext()).current),
      ],
    );

    await pressCharacter(tester, 'j');
    await tester.pump();

    await _createFolder(tester);
    await _createNote(tester);
    await _writeList(tester);
    await _pasteLink(tester);
    await _openLink(tester);
    await _moveToRoot(tester);
    await _deleteFolder(tester);

    await pressAndWait(tester, LogicalKeyboardKey.escape);
    await settleLayer(tester);
    expect(notesPanel, findsNothing);
    // It was there before `b`.
    expect(hasFocus(tester, cardPart('task0')), isTrue);
  }, variant: onWindows);
}
