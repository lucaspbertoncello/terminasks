import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';
import 'package:terminasks/ui/notes/list/notes_prompt.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/press_with_shift.dart';
import '../support/look/notes_scene.dart';
import '../support/notes/notes_list_scene.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// Asks with the keyboard about what [asker] deletes, and answers `excluir`.
Future<void> _deleteByKeyboard(WidgetTester tester, NotesPlace asker) async {
  await tabTo(tester, asker);
  await pressAndWait(tester, LogicalKeyboardKey.enter);
  // `excluir` comes before `manter`, which has the focus.
  await pressWithShift(tester, LogicalKeyboardKey.tab);
  await tester.pump();
  await pressAndWait(tester, LogicalKeyboardKey.enter);
}

/// Asks [prompt] and clicks on `excluir` in the row keyed [row].
Future<void> _deleteByMouse(
  WidgetTester tester,
  ProviderContainer container,
  NotesPrompt prompt, {
  required String row,
}) async {
  container.read(notesPanelProvider.notifier).ask(prompt);
  await tester.pump();
  await clickOn(tester, listPart(row, 'confirm'));
  await waitForWrite(tester);
}

void main() {
  for (final (note, next) in const [
    ('gifts', (spot: NotesSpot.note, id: 'recipes')),
    ('recipes', (spot: NotesSpot.note, id: 'gifts')),
    ('paint', (spot: NotesSpot.folder, id: 'trip')),
  ]) {
    testWidgets('excluir deletes $note and leaves the focus on its neighbour, '
        '${next.id}', (tester) async {
      await pumpNotes(tester);

      await _deleteByKeyboard(tester, (spot: NotesSpot.deleteNote, id: note));

      final saved = await savedRows(tester, 'notes');
      expect([for (final row in saved) row['id']], isNot(contains(note)));
      expect(listPart('note:$note'), findsNothing);
      expect(placeInFocus(tester), next);
    }, variant: onWindows);
  }

  testWidgets('the focus is on the neighbour before the note is deleted', (
    tester,
  ) async {
    final container = await pumpNotes(tester);
    final turn = holdWrites(tester);

    await _deleteByMouse(
      tester,
      container,
      const AskingAboutNote('gifts'),
      row: 'note:gifts',
    );

    final saved = await savedRows(tester, 'notes');
    expect([for (final row in saved) row['id']], contains('gifts'));
    expect(listPart('note:gifts'), findsOneWidget);
    expect(listPart('question'), findsNothing);
    expect(placeInFocus(tester), (spot: NotesSpot.note, id: 'recipes'));

    turn.complete();
    await waitForWrite(tester);
    expect(listPart('note:gifts'), findsNothing);
    expect(placeInFocus(tester), (spot: NotesSpot.note, id: 'recipes'));
  }, variant: onWindows);

  testWidgets('a folder with two notes leaves them loose, with their dates, '
      'and the focus on the row after them', (tester) async {
    final container = await pumpNotes(tester);
    final before = await savedRows(tester, 'notes');

    await _deleteByMouse(
      tester,
      container,
      const AskingAboutFolder('house'),
      row: 'folder:house',
    );

    expect(listPart('folder:house'), findsNothing);
    expect(listPart('note:moving'), findsOneWidget);
    expect(listPart('note:paint'), findsOneWidget);
    expect(placeInFocus(tester), (spot: NotesSpot.folder, id: 'trip'));
    final after = await savedRows(tester, 'notes');
    for (final note in after) {
      final old = before.singleWhere((row) => row['id'] == note['id']);
      expect(note['updated_at'], old['updated_at']);
      if (old['folder_id'] == 'house') {
        expect(note['folder_id'], isNull);
      }
    }
  }, variant: onWindows);

  testWidgets('the last row leaves the focus on + nota', (tester) async {
    final only = NoteBook(
      folders: const [],
      notes: [notesScene().book.loose.first],
    );
    await pumpNotes(tester, book: only);

    await _deleteByKeyboard(tester, (spot: NotesSpot.deleteNote, id: 'gifts'));

    expect(
      find.textContaining('nenhuma nota ainda.', findRichText: true),
      findsOneWidget,
    );
    expect(placeInFocus(tester), addNotePlace);
  }, variant: onWindows);

  testWidgets('a deleted note leaves its tasks without a note at once', (
    tester,
  ) async {
    final container = await pumpNotes(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 1),
    );
    await onDatabase(
      tester,
      (database) =>
          database.customStatement("UPDATE tasks SET note_id = 'gifts'"),
    );

    await _deleteByMouse(
      tester,
      container,
      const AskingAboutNote('gifts'),
      row: 'note:gifts',
    );

    final tasks = await savedRows(tester, 'tasks');
    expect(tasks.single['note_id'], isNull);
  }, variant: onWindows);
}
