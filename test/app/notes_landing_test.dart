import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notes/focus/notes_place.dart';

import '../support/input/press_character.dart';
import '../support/motion/flying_cards.dart';
import '../support/notes/notes_places.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_columns.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_notes.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// Completes `task0` with `x`, and opens the panel while its card flies.
Future<void> _flyUnderPanel(WidgetTester tester) async {
  await pumpNotes(
    tester,
    tasks: tasksInARow(TaskStatus.todo, 2),
    isOpen: false,
  );
  await pressCharacter(tester, 'j');
  await tester.pump();
  await pressCharacter(tester, 'x');
  await waitForDatabase(tester);
  await pressCharacter(tester, 'b');
  await tester.pump(const Duration(milliseconds: 100));
  expect(flyingCopy('task0'), findsOneWidget);
}

/// Expects `task0` to have landed, done and selected.
void _expectLanded(WidgetTester tester) {
  final container = tester.container();
  expectAllLanded(tester, container);
  expect(
    find.descendant(of: columnOf(TaskStatus.done), matching: cardPart('task0')),
    findsOneWidget,
  );
  expect(container.read(selectedTaskProvider), 'task0');
}

void main() {
  testWidgets('a card that lands with the focus in the panel is selected, and '
      'the focus stays', (tester) async {
    await _flyUnderPanel(tester);
    tester.container().read(selectedTaskProvider.notifier).select('task1');

    await tester.pump(wholeFlight);
    await tester.pump();

    _expectLanded(tester);
    expect(placeInFocus(tester), addNotePlace);
  }, variant: onWindows);

  testWidgets('also while the name of a folder is written', (tester) async {
    await _flyUnderPanel(tester);
    await tabTo(tester, addFolderPlace);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(flyingCopy('task0'), findsOneWidget);
    tester.container().read(selectedTaskProvider.notifier).select('task1');

    await tester.pump(wholeFlight);
    await tester.pump();

    _expectLanded(tester);
    expect(placeInFocus(tester)?.spot, NotesSpot.folderName);
  }, variant: onWindows);

  testWidgets('the card that takes the place of a deleted one is selected, and '
      'the focus stays in the panel', (tester) async {
    final container = await pumpNotes(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 2),
      isOpen: false,
    );
    await pressCharacter(tester, 'j');
    await tester.pump();
    await pressCharacter(tester, 'd');
    await pressCharacter(tester, 's');
    await waitForDatabase(tester);
    await pressCharacter(tester, 'b');
    await tester.pump(const Duration(milliseconds: 50));
    expect(cardPart('task0'), findsOneWidget);
    await settleLayer(tester);

    expect(cardPart('task0'), findsNothing);
    expect(container.read(selectedTaskProvider), 'task1');
    expect(placeInFocus(tester), addNotePlace);
  }, variant: onWindows);
}
