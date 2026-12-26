import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_character.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// A note that no test has until it is created.
const NotesPlace _late = (spot: NotesSpot.note, id: 'late');

/// A point of the board with nothing on it.
const Offset _blankOfBoard = Offset(300, 950);

Finder _inTodo(String id) =>
    find.descendant(of: columnOf(TaskStatus.todo), matching: cardPart(id));

/// Shows the panel with `task0` selected, and gives the focus to a note that is
/// still to be created.
Future<ProviderContainer> _awaitNote(WidgetTester tester) async {
  final container = await pumpNotes(
    tester,
    tasks: tasksInARow(TaskStatus.todo, 1),
  );
  container.read(selectedTaskProvider.notifier).select('task0');
  await tester.pump();
  notesFocusOf(tester).give(_late);
  await tester.pump();
  return container;
}

Future<void> _create(WidgetTester tester, ProviderContainer container) async {
  unawaited(container.read(notesRepositoryProvider).add(NewNote(id: 'late')));
  await waitForDatabase(tester);
  await tester.pump();
  expect(listPart('note:late'), findsOneWidget);
}

void main() {
  testWidgets(
    'Enter on a note goes to its text, Esc on the folder to the first row of '
    'the list, and another Esc closes the panel',
    (tester) async {
      await pumpNotes(tester);
      await tabTo(tester, (spot: NotesSpot.note, id: 'gifts'));

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(placeInFocus(tester), textPlace);

      await tabTo(tester, folderOfNotePlace);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(notesPanel, findsOneWidget);
      expect(placeInFocus(tester), (spot: NotesSpot.folder, id: 'archive'));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(notesPanel, findsNothing);
    },
    variant: onWindows,
  );

  testWidgets(
    '‹ goes to the first row too, and the panel that opens again on a '
    'note, to its text',
    (tester) async {
      await pumpNotes(tester);
      await clickOn(tester, listPart('note:gifts', 'name'));
      await tester.pump();
      expect(placeInFocus(tester), textPlace);

      await clickOn(tester, notesButton);
      await tester.pump();
      await clickOn(tester, notesButton);
      await settleLayer(tester);
      expect(placeInFocus(tester), textPlace);

      await tabTo(tester, backPlace);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(placeInFocus(tester), (spot: NotesSpot.folder, id: 'archive'));
    },
    variant: onWindows,
  );

  testWidgets('a note that opens before it is saved gets the focus on its '
      'text when it is, and the first row gets it when the note goes', (
    tester,
  ) async {
    final container = await pumpNotes(tester);
    container.read(notesPanelProvider.notifier).openNote('late');
    await tester.pump();
    expect(placeInFocus(tester), addNotePlace);

    final notes = container.read(notesRepositoryProvider);
    unawaited(notes.add(NewNote(id: 'late', body: 'um')));
    await waitForDatabase(tester);
    await tester.pump();
    expect(placeInFocus(tester), textPlace);

    unawaited(notes.delete('late'));
    await waitForDatabase(tester);
    await tester.pump();
    expect(placeInFocus(tester), (spot: NotesSpot.folder, id: 'archive'));
  }, variant: onWindows);

  testWidgets('a note that is saved while the person is on the board does not '
      'take the focus', (tester) async {
    final container = await pumpNotes(tester);
    container.read(notesPanelProvider.notifier).openNote('late');
    await tester.pump();
    expect(placeInFocus(tester), addNotePlace);
    await tester.tapAt(_blankOfBoard, kind: PointerDeviceKind.mouse);
    await tester.pump();

    unawaited(container.read(notesRepositoryProvider).add(NewNote(id: 'late')));
    await waitForDatabase(tester);
    await tester.pump();

    expect(find.text('‹').hitTestable(), findsWidgets);
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);

  testWidgets('while a row is awaited the keys are not of the board, and it '
      'gets the focus as it appears', (tester) async {
    final container = await _awaitNote(tester);
    expect(placeInFocus(tester), isNull);

    expect(await pressCharacter(tester, 'x'), isFalse);
    await waitForDatabase(tester);
    expect(_inTodo('task0'), findsOneWidget);

    await _create(tester, container);
    expect(placeInFocus(tester), _late);
  }, variant: onWindows);

  testWidgets('after a click on the board, the row that appears does not take '
      'the focus, and the keys are of the board', (tester) async {
    final container = await _awaitNote(tester);
    expect(await pressCharacter(tester, 'x'), isFalse);
    await tester.tapAt(_blankOfBoard, kind: PointerDeviceKind.mouse);
    await tester.pump();

    await _create(tester, container);

    expect(placeInFocus(tester), isNull);
    expect(isWithFrame(), isTrue);
    expect(await pressCharacter(tester, 'x'), isTrue);
    await settleLayer(tester);
  }, variant: onWindows);
}
