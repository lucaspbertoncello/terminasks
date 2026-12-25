import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/notes/notes_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/notes/book/note_book.dart';
import 'package:terminasks/domain/notes/new_note.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/state/saved_book_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_notes_list.dart';
import '../support/tasks/tasks_in_a_row.dart';

final Finder _mark = find.descendant(
  of: notesButton,
  matching: find.byKey(const ValueKey('mark')),
);

void main() {
  testWidgets('b opens the panel, in the mode INSERIR, and closes it', (
    tester,
  ) async {
    await pumpNotes(tester, isOpen: false);
    expect(find.text('NORMAL'), findsOneWidget);

    expect(await pressCharacter(tester, 'b'), isTrue);
    await settleLayer(tester);
    expect(notesPanel, findsOneWidget);
    expect(find.text('INSERIR'), findsOneWidget);

    expect(await pressCharacter(tester, 'b'), isTrue);
    await tester.pump();
    expect(notesPanel, findsNothing);
    expect(find.text('NORMAL'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('a held b opens it once', (tester) async {
    await pumpNotes(tester, isOpen: false);
    const key = LogicalKeyboardKey.keyB;

    await tester.sendKeyDownEvent(key, character: 'b');
    for (var repeat = 0; repeat < 3; repeat++) {
      await tester.pump(const Duration(milliseconds: 33));
      expect(await tester.sendKeyRepeatEvent(key, character: 'b'), isTrue);
    }
    await tester.sendKeyUpEvent(key);
    await tester.pump();

    expect(notesPanel, findsOneWidget);
  }, variant: onWindows);

  testWidgets('the button of the status bar opens it and closes it, and × '
      'closes it', (tester) async {
    await pumpNotes(tester, isOpen: false);
    expect(tester.getSemantics(notesButton), isSemantics(isToggled: false));

    await clickOn(tester, notesButton);
    await settleLayer(tester);
    expect(notesPanel, findsOneWidget);
    expect(tester.getSemantics(notesButton), isSemantics(isToggled: true));

    await clickOn(tester, notesButton);
    await tester.pump();
    expect(notesPanel, findsNothing);

    await clickOn(tester, notesButton);
    await settleLayer(tester);
    await clickOn(tester, find.byKey(const ValueKey('close')));
    await tester.pump();
    expect(notesPanel, findsNothing);
  }, variant: onWindows);

  testWidgets('the mark of the button comes and goes with the first note', (
    tester,
  ) async {
    final container = await pumpNotes(
      tester,
      book: NoteBook.empty,
      isOpen: false,
    );
    final notes = container.read(notesRepositoryProvider);
    expect(_mark, findsNothing);

    unawaited(notes.add(NewNote(id: 'n1')));
    await waitForDatabase(tester);
    expect(_mark, findsOneWidget);

    unawaited(notes.delete('n1'));
    await waitForDatabase(tester);
    expect(_mark, findsNothing);
  });

  testWidgets('a folder without notes does not bring the mark', (tester) async {
    final container = await pumpNotes(
      tester,
      book: NoteBook.empty,
      isOpen: false,
    );

    unawaited(
      container.read(notesRepositoryProvider).addFolder(id: 'f1', name: 'casa'),
    );
    await waitForDatabase(tester);

    expect(container.read(savedBookProvider).value?.folders, hasLength(1));
    expect(_mark, findsNothing);
  });

  testWidgets('it opens and closes without touching the focus, and the keys '
      'are still of the board', (tester) async {
    final container = await pumpNotes(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
      isOpen: false,
    );
    await pressCharacter(tester, 'j');
    await tester.pump();

    await pressCharacter(tester, 'b');
    await settleLayer(tester);
    expect(notesPanel, findsOneWidget);
    expect(hasFocus(tester, cardPart('task0')), isTrue);

    await pressCharacter(tester, 'j');
    await tester.pump();
    expect(container.read(selectedTaskProvider), 'task1');

    await pressCharacter(tester, 'b');
    await tester.pump();
    expect(notesPanel, findsNothing);
    expect(hasFocus(tester, cardPart('task1')), isTrue);
    expect(container.read(selectedTaskProvider), 'task1');
  }, variant: onWindows);

  testWidgets('another day and what opens over the board leave it as it was', (
    tester,
  ) async {
    final container = await pumpNotes(tester);
    await clickOn(tester, listPart('folder:house', 'name').first);
    await tester.pump();

    for (final (layer, mode) in const [
      (TaskFormLayer(), 'INSERIR'),
      (HelpLayer(), 'AJUDA'),
      (MonthCalendarLayer(), 'INSERIR'),
    ]) {
      layersOf(tester).open(layer);
      await settleLayer(tester);
      expect(find.text(mode), findsOneWidget, reason: '$layer');
      expect(notesPanel, findsOneWidget, reason: '$layer');

      layersOf(tester).close();
      await settleLayer(tester);
      expect(find.text('INSERIR'), findsOneWidget, reason: '$layer');
    }
    container.read(openDayProvider.notifier).open(Day(2026, 12, 25));
    await settleLayer(tester);

    expect(listPart('note:route'), findsOneWidget);
    expect(listPart('note:moving'), findsNothing);
  }, variant: onWindows);
}
