import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_with_shift.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_folder_naming.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';
import '../support/tasks/tasks_in_a_row.dart';

const NotesPlace _rename = (spot: NotesSpot.renameFolder, id: 'house');
const NotesPlace _deleteFolder = (spot: NotesSpot.deleteFolder, id: 'house');
const NotesPlace _deleteNote = (spot: NotesSpot.deleteNote, id: 'gifts');

/// The field of the name in the panel, and not the search of the board.
final Finder _name = find.descendant(of: notesPanel, matching: nameField);

/// Presses [key] and lets what it opened or closed take the focus.
Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

void main() {
  testWidgets('Esc in the name of a folder goes back to renomear', (
    tester,
  ) async {
    await pumpNotes(tester);
    await tabTo(tester, _rename);

    await _press(tester, LogicalKeyboardKey.enter);
    expect(placeInFocus(tester), (spot: NotesSpot.folderName, id: 'house'));
    expect(hasFocus(tester, _name), isTrue);
    await _press(tester, LogicalKeyboardKey.escape);

    expect(notesPanel, findsOneWidget);
    expect(_name, findsNothing);
    expect(placeInFocus(tester), _rename);
  }, variant: onWindows);

  testWidgets('Esc in the name of a new folder goes back to + pasta', (
    tester,
  ) async {
    await pumpNotes(tester);
    await tabTo(tester, addFolderPlace);

    await _press(tester, LogicalKeyboardKey.enter);
    expect(hasFocus(tester, _name), isTrue);
    await _press(tester, LogicalKeyboardKey.escape);

    expect(notesPanel, findsOneWidget);
    expect(placeInFocus(tester), addFolderPlace);
  }, variant: onWindows);

  testWidgets('a second click on + pasta leaves the focus in the field, and '
      'what is typed is not of the board', (tester) async {
    final container = await pumpNotes(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
    );
    container.read(selectedTaskProvider.notifier).select('task0');
    await tester.pump();

    for (var click = 0; click < 2; click++) {
      await clickOn(tester, find.text('+ pasta'));
      await tester.pump();
      // The field only hears a click outside of it a frame after it has the
      // focus.
      await tester.pump();
      expect(placeInFocus(tester), (spot: NotesSpot.folderName, id: null));
    }
    await pressCharacter(tester, 'd');
    await tester.pump();

    expect(hasFocus(tester, _name), isTrue);
    expect(container.read(openLayerProvider), isNull);
  }, variant: onWindows);

  testWidgets('Esc takes away a question that its folder hides, and the focus '
      'is on the folder', (tester) async {
    const house = (spot: NotesSpot.folder, id: 'house');
    final container = await pumpNotes(tester);
    await tabTo(tester, (spot: NotesSpot.deleteNote, id: 'moving'));
    await _press(tester, LogicalKeyboardKey.enter);
    for (var tab = 0; tab < 100 && placeInFocus(tester) != house; tab++) {
      await pressWithShift(tester, LogicalKeyboardKey.tab);
      await tester.pump();
    }
    await _press(tester, LogicalKeyboardKey.enter);
    expect(container.read(notesPanelProvider).foldedFolders, {'house'});
    expect(placeInFocus(tester), house);

    await _press(tester, LogicalKeyboardKey.escape);

    expect(container.read(notesPanelProvider).prompt, isNull);
    expect(notesPanel, findsOneWidget);
    expect(placeInFocus(tester), house);
    // The focus is really there: the folder opens again.
    await _press(tester, LogicalKeyboardKey.enter);
    expect(container.read(notesPanelProvider).foldedFolders, isEmpty);
  }, variant: onWindows);

  for (final (asker, answer) in const [
    (_deleteFolder, (spot: NotesSpot.keep, id: 'house')),
    (_deleteNote, (spot: NotesSpot.keep, id: 'gifts')),
  ]) {
    for (final (name, key) in [
      ('manter', LogicalKeyboardKey.enter),
      ('Esc', LogicalKeyboardKey.escape),
    ]) {
      testWidgets('$name goes back to the ${asker.spot.name} that asked', (
        tester,
      ) async {
        await pumpNotes(tester);
        await tabTo(tester, asker);

        await _press(tester, LogicalKeyboardKey.enter);
        expect(placeInFocus(tester), answer);
        await _press(tester, key);

        expect(notesPanel, findsOneWidget);
        expect(listPart('question'), findsNothing);
        expect(placeInFocus(tester), asker);
      }, variant: onWindows);
    }
  }

  testWidgets(
    'a question stays open after a click on nothing, and Esc from the '
    'board does not answer it',
    (tester) async {
      await pumpNotes(tester);
      await tabTo(tester, _deleteNote);
      await _press(tester, LogicalKeyboardKey.enter);
      expect(placeInFocus(tester), (spot: NotesSpot.keep, id: 'gifts'));

      await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
      await tester.pump();
      await _press(tester, LogicalKeyboardKey.escape);

      expect(placeInFocus(tester), isNull);
      expect(notesPanel, findsOneWidget);
      expect(listPart('question'), findsOneWidget);
    },
    variant: onWindows,
  );

  testWidgets('a row whose button was given the focus, by the mouse, has its '
      'buttons', (tester) async {
    await pumpNotes(tester);
    expect(listPart('note:gifts', 'action:delete'), findsNothing);

    notesFocusOf(tester).give(_deleteNote);
    await tester.pump();
    await tester.pump();

    expect(listPart('note:gifts', 'action:delete'), findsOneWidget);
    expect(placeInFocus(tester), _deleteNote);
    // Without the focus, the row is as the others again.
    await tester.tapAt(blankOfPanel, kind: PointerDeviceKind.mouse);
    await tester.pump();
    expect(listPart('note:gifts', 'action:delete'), findsNothing);
  }, variant: onWindows);
}
