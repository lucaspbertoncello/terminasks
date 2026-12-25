import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/focus/new_task_focus_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../support/cursor/framed_card.dart';
import '../support/input/has_focus.dart';
import '../support/input/press_character.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_cursor.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/tasks/sample_task.dart';
import '../support/tasks/tasks_in_a_row.dart';

String? _selected(WidgetTester tester) {
  return tester.container().read(selectedTaskProvider);
}

void main() {
  testWidgets('from the last of the column the cursor goes to the one above, '
      'and from the only one, to none', (tester) async {
    await pumpCursor(tester);
    await pressCharacter(tester, 'j');
    await pressCharacter(tester, 'G');
    await pressCharacter(tester, 'd');
    await pressCharacter(tester, 's');
    await settleLayer(tester);
    expect(_selected(tester), 'task1');
    expect(hasFocus(tester, cardPart('task1')), isTrue);

    await pressCharacter(tester, 'l');
    await pressCharacter(tester, 'd');
    await pressCharacter(tester, 's');
    await settleLayer(tester);
    expect(cardPart('done0'), findsNothing);
    expect(_selected(tester), isNull);
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());

    await pressCharacter(tester, 'j');
    expect(_selected(tester), 'task0');
  }, variant: onWindows);

  testWidgets('the column shows the whole card that took the place', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 30),
    );
    container.read(selectedTaskProvider.notifier).select('task0');
    await tester.pump();
    final column = Scrollable.of(tester.element(cardPart('task0'))).position;
    column.jumpTo(300);
    await tester.pump();

    await pressCharacter(tester, 'd');
    await pressCharacter(tester, 's');
    await settleLayer(tester);
    // The column only scrolls once the card is gone.
    await settleLayer(tester);

    expect(_selected(tester), 'task1');
    expect(column.pixels, lessThan(5));
    expect(await isFramed(tester, 'task1'), isTrue);
  }, variant: onWindows);

  testWidgets('who walks on right after the answer keeps the new card', (
    tester,
  ) async {
    await pumpCursor(tester, selected: 'task0');
    await pressCharacter(tester, 'j');
    await pressCharacter(tester, 'd');

    await pressCharacter(tester, 's');
    await pressCharacter(tester, 'k');
    await settleLayer(tester);

    expect(cardPart('task1'), findsNothing);
    expect(_selected(tester), 'task0');
    expect(hasFocus(tester, cardPart('task0')), isTrue);
  }, variant: onWindows);

  testWidgets('a button that has the focus keeps it, and the cursor still goes '
      'to the card below', (tester) async {
    final container = await pumpCursor(tester, selected: 'task1');
    container.read(newTaskFocusProvider).requestFocus();
    await tester.pump();

    await pressCharacter(tester, 'd');
    await pressCharacter(tester, 's');
    await settleLayer(tester);

    expect(cardPart('task1'), findsNothing);
    expect(_selected(tester), 'task2');
    expect(hasFocus(tester, newTaskButton), isTrue);
  }, variant: onWindows);

  testWidgets('with another day open, the task is deleted and the cursor goes '
      'to none', (tester) async {
    final tomorrow = Day(2026, 12, 25);
    final container = await pumpDay(
      tester,
      tasks: [
        sampleTask(),
        sampleTask(id: 't2').copyWith(day: tomorrow),
      ],
    );
    await pressCharacter(tester, 'j');
    await pressCharacter(tester, 'd');
    container.read(openDayProvider.notifier).open(tomorrow);
    await settleLayer(tester);
    expect(cardPart('t2'), findsOneWidget);

    await pressCharacter(tester, 's');
    await settleLayer(tester);

    expect(_selected(tester), isNull);
    expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    container.read(openDayProvider.notifier).open(Day(2026, 12, 24));
    await settleLayer(tester);
    expect(cardPart('t1'), findsNothing);
  }, variant: onWindows);
}
