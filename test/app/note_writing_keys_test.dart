import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/state/notes_panel_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_shift.dart';
import '../support/input/write_in_note.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_note_reading.dart';
import '../support/pump/pump_note_text.dart';
import '../support/pump/pump_notes.dart';
import '../support/pump/pump_writing.dart';
import '../support/tasks/tasks_in_a_row.dart';

void main() {
  testWidgets('what is a key of the board is a letter while a note is written, '
      'and of the panel again while it is read', (tester) async {
    final container = await pumpNotes(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 1),
    );
    container.read(selectedTaskProvider.notifier).select('task0');
    container.read(notesPanelProvider.notifier).openNote('gifts');
    await settleLayer(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    final before = shownInNote(tester);

    for (final letter in ['x', 'd', ':', 'b', '/', '?', ' ']) {
      expect(await pressCharacter(tester, letter), isFalse, reason: letter);
      await insertInNote(tester, letter);
    }
    await waitForDatabase(tester);
    expect(shownInNote(tester), '${before}xd:b/? ');
    expect(isInField(tester), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    for (final letter in ['x', 'd', ':']) {
      await pressCharacter(tester, letter);
    }
    await letSave(tester);
    expect(shownInNote(tester), '${before}xd:b/? ');
    expect(
      find.descendant(
        of: columnOf(TaskStatus.todo),
        matching: cardPart('task0'),
      ),
      findsOneWidget,
    );
    expect(notesPanel, findsOneWidget);
    expect(placeInFocus(tester), textPlace);
    expect(await pressCharacter(tester, 'i'), isTrue);
    await tester.pump();
    expect(isInField(tester), isTrue);
  }, variant: onWindows);

  testWidgets('Tab never goes to the field of a note that is read, and what is '
      'typed changes nothing', (tester) async {
    await pumpNoteText(tester, '[ ] um\ndois');

    await pressTab(tester);
    expect(hasFocus(tester, boxOfLine(0)), isTrue);
    await pressTab(tester);
    expect(placeInFocus(tester), isNull);
    expect(hasFocus(tester, boxOfLine(0)), isFalse);
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pump();
    expect(hasFocus(tester, boxOfLine(0)), isTrue);
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pump();
    expect(placeInFocus(tester), textPlace);

    await pressCharacter(tester, 'z');
    tester.testTextInput.enterText('z');
    await tester.pump();
    expect(shownInNote(tester), '[ ] um\ndois');
  }, variant: onWindows);

  testWidgets('Tab leaves the writing for what comes after the panel, and '
      'Shift+Tab for what comes before the text', (tester) async {
    await pumpWriting(tester, 'um');

    await pressTab(tester);
    expect(isInField(tester), isFalse);
    expect(noteField, findsNothing);
    expect(placeInFocus(tester), isNull);

    await tabTo(tester, textPlace);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await pressWithShift(tester, LogicalKeyboardKey.tab);
    await tester.pump();
    expect(placeInFocus(tester), deleteOpenPlace);
    expect(noteField, findsNothing);
    expect(shownInNote(tester), 'um');
  }, variant: onWindows);

  testWidgets('asking for the open note again leaves who writes it in the '
      'field, at the same place', (tester) async {
    await pumpWriting(tester, 'um dois');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();

    tester.container().read(notesPanelProvider.notifier).openNote('gifts');
    await settleLayer(tester);

    expect(isInField(tester), isTrue);
    expect(noteFieldText(tester).selection.extentOffset, 6);
  }, variant: onWindows);
}
