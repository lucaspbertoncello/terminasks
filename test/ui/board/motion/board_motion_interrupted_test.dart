import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/motion/change_board.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _instant = Duration(milliseconds: 1);
const Duration _exit = Duration(milliseconds: 200);
const Duration _room = Duration(milliseconds: 320);
const Duration _whole = Duration(seconds: 1);

/// Puts a new task on top of the column of [status].
Future<void> _add(
  WidgetTester tester,
  ProviderContainer container,
  String id, {
  double position = -1,
  TaskStatus status = TaskStatus.doing,
}) {
  return changeBoard(
    tester,
    container,
    (tasks) => tasks.add(
      sampleTask(id: id).copyWith(status: status, position: position),
    ),
  );
}

Future<void> _delete(
  WidgetTester tester,
  ProviderContainer container,
  String id,
) {
  return changeBoard(tester, container, (tasks) => tasks.delete(id));
}

void main() {
  testWidgets('a task created 100 ms after another moves every card from where '
      'it is seen', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 3),
    );
    const ids = ['task0', 'task1', 'task2', 'first'];
    await _add(tester, container, 'first');
    await tester.pump(const Duration(milliseconds: 100));
    final before = {for (final id in ids) id: shownOf(tester, id)};
    expect(before['task0']!.top, lessThan(slotOf(tester, 'task0').top - 1));
    final slot = slotOf(tester, 'task0');

    await _add(tester, container, 'second', position: -2);

    expect(slotOf(tester, 'task0').top, greaterThan(slot.top + 50));
    for (final id in ids) {
      expect(shownOf(tester, id), rectMoreOrLessEquals(before[id]!));
    }
    await tester.pump(_whole);
    for (final id in [...ids, 'second']) {
      expect(tester.getRect(cardPart(id)), slotOf(tester, id));
      expect(opacityOf(tester, id), 1);
    }
  });

  testWidgets('two cards that leave one after the other keep their places '
      'until each one is gone', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 4),
    );
    final tops = [
      for (var card = 0; card < 4; card++) topOf(tester, 'task$card'),
    ];

    await _delete(tester, container, 'task1');
    await tester.pump(_exit * 0.5);
    await _delete(tester, container, 'task2');
    expect([
      for (var card = 0; card < 4; card++) slotOf(tester, 'task$card').top,
    ], tops);

    await tester.pump(_exit * 0.5 + _instant);
    expect(cardPart('task1'), findsNothing);
    expect(opacityOf(tester, 'task2'), inExclusiveRange(0, 1));
    expect(slotOf(tester, 'task2').top, tops[1]);
    await tester.pump(_exit * 0.5);
    expect(cardPart('task2'), findsNothing);
    await tester.pump(_whole);
    expect(topOf(tester, 'task3'), tops[1]);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a task that comes back while its card leaves is seen again from '
      'how it was', (tester) async {
    final tasks = tasksInARow(TaskStatus.doing, 2);
    final container = await pumpDay(tester, tasks: tasks);
    final place = tester.getRect(cardPart('task0'));
    await _delete(tester, container, 'task0');
    await tester.pump(_exit * 0.75);
    final seen = opacityOf(tester, 'task0');

    await changeBoard(tester, container, (board) => board.add(tasks.first));

    expect(opacityOf(tester, 'task0'), seen);
    await tester.pump(_whole);
    expect(opacityOf(tester, 'task0'), 1);
    expect(tester.getRect(cardPart('task0')), place);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('a late column that appears takes the room of the others at '
      'once, and their cards slide; so it is when it goes away', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: [
        ...tasksInARow(TaskStatus.todo, 1, name: 'todo'),
        ...tasksInARow(TaskStatus.done, 1, name: 'done'),
      ],
    );
    final before = shownOf(tester, 'todo0');

    await _add(tester, container, 'late', status: TaskStatus.late);
    final beside = slotOf(tester, 'todo0');
    expect(beside.left, greaterThan(before.left + 300));
    expect(beside.width, lessThan(before.width - 50));
    expect(
      shownOf(tester, 'todo0').topLeft,
      offsetMoreOrLessEquals(before.topLeft),
    );
    await tester.pump(_whole);
    expect(tester.getRect(cardPart('todo0')), beside);

    await _delete(tester, container, 'late');
    expect(columnOf(TaskStatus.late), findsOneWidget);
    expect(shownOf(tester, 'todo0'), beside);
    await tester.pump(_exit + _instant);
    expect(columnOf(TaskStatus.late), findsNothing);
    expect(slotOf(tester, 'todo0'), before);
    expect(
      shownOf(tester, 'todo0').topLeft,
      offsetMoreOrLessEquals(beside.topLeft),
    );
    await tester.pump(_room);
    expect(tester.getRect(cardPart('todo0')), before);
  });

  testWidgets('a column that scrolls takes the cards along on their way', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 30),
    );
    await _add(tester, container, 'new');
    await tester.pump(_room * 0.1);
    final (seen, slot) = (shownOf(tester, 'task2'), slotOf(tester, 'task2'));
    expect(seen.top, lessThan(slot.top - 1));

    Scrollable.of(tester.element(cardPart('task2'))).position.jumpTo(40);
    await tester.pump();

    expect(shownOf(tester, 'task2'), seen.translate(0, -40));
    await tester.pump(_whole);
    expect(tester.getRect(cardPart('task2')), slot.translate(0, -40));
  });
}
