import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/motion/change_board.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/platform/window_visibility.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

const Duration _exit = Duration(milliseconds: 200);

/// Puts a new task on top of the column of what is under way.
Future<void> _addNew(WidgetTester tester, ProviderContainer container) {
  return changeBoard(
    tester,
    container,
    (tasks) => tasks.add(
      sampleTask(id: 'new').copyWith(status: TaskStatus.doing, position: -1),
    ),
  );
}

/// Expects the cards of [ids] to be whole, one below the other from [tops], and
/// nothing to be moving.
void _expectAtRest(WidgetTester tester, List<String> ids, List<double> tops) {
  expect([for (final id in ids) topOf(tester, id)], tops.take(ids.length));
  for (final id in ids) {
    expect(tester.getRect(cardPart(id)), slotOf(tester, id));
    expect(opacityOf(tester, id), 1);
  }
  expect(tester.hasRunningAnimations, isFalse);
}

void main() {
  testWidgets('what changes while the window is hidden is in its place in the '
      'first frame that is seen, and then the cards move again', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.doing, 3),
    );
    final tops = [
      for (final id in ['task0', 'task1', 'task2']) topOf(tester, id),
    ];

    hideWindow(tester);
    await changeBoard(tester, container, (tasks) => tasks.delete('task0'));
    await _addNew(tester, container);
    showWindow(tester);
    await tester.pump();

    expect(cardPart('task0'), findsNothing);
    _expectAtRest(tester, ['new', 'task1', 'task2'], tops);

    await changeBoard(tester, container, (tasks) => tasks.delete('new'));
    await tester.pump(_exit * 0.5);
    expect(opacityOf(tester, 'new'), inExclusiveRange(0, 1));
  });

  for (final time in [Duration.zero, const Duration(seconds: 5)]) {
    testWidgets('the window hidden for $time in the middle of a movement shows '
        'the end of it in the first frame', (tester) async {
      final tasks = tasksInARow(TaskStatus.doing, 4);
      final container = await pumpDay(tester, tasks: tasks);
      final tops = [for (final task in tasks) topOf(tester, task.id)];
      await changeBoard(tester, container, (board) => board.delete('task0'));
      await tester.pump(_exit * 0.75);
      await changeBoard(tester, container, (board) => board.add(tasks.first));
      await _addNew(tester, container);
      await tester.pump(_exit * 0.1);
      await changeBoard(tester, container, (board) => board.delete('task1'));
      await tester.pump(_exit * 0.5);
      // One comes back, one comes in, one leaves, and the others slide.
      expect(opacityOf(tester, 'task0'), inExclusiveRange(0, 1));
      expect(opacityOf(tester, 'task1'), inExclusiveRange(0, 1));
      expect(tester.getRect(cardPart('new')), isNot(slotOf(tester, 'new')));
      expect(shownOf(tester, 'task3'), isNot(slotOf(tester, 'task3')));

      hideWindow(tester);
      await tester.binding.delayed(time);
      showWindow(tester);
      await tester.pump();

      expect(cardPart('task1'), findsNothing);
      _expectAtRest(tester, ['new', 'task0', 'task2', 'task3'], tops);
    });
  }
}
