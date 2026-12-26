import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/notice/announce_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';

import '../../../support/drag/card_in_hand.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/motion/box_scale_of.dart';
import '../../../support/motion/flying_cards.dart';
import '../../../support/motion/moving_card.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

/// Shows [tasks], writing down in [announced] what the screen reader is told.
Future<ProviderContainer> _pump(
  WidgetTester tester,
  List<Task> tasks,
  List<String> announced,
) {
  return pumpDay(
    tester,
    tasks: tasks,
    overrides: [announceProvider.overrideWithValue(announced.add)],
  );
}

Future<Task?> _find(
  WidgetTester tester,
  ProviderContainer container,
  String id,
) {
  return pumpUntilDone(
    tester,
    () => container.read(tasksRepositoryProvider).find(id),
  );
}

void main() {
  testWidgets('in the same column only the order changes, to between the ones '
      'beside it, and nothing is said', (tester) async {
    final said = <String>[];
    final tasks = tasksInARow(TaskStatus.doing, 4);
    final container = await _pump(tester, tasks, said);
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringOver(TaskStatus.doing, 'task2', above: 5);
    await hand.drop();
    await settleDrop(tester);

    expect(cardsIn(tester, TaskStatus.doing), [
      'task1',
      'task2',
      'task0',
      'task3',
    ]);
    final saved = await _find(tester, container, 'task0');
    expect(saved, tasks.first.copyWith(position: 2.5));
    expect(said, isEmpty);
    expect(container.read(toastProvider), isEmpty);
    expect(container.selected, 'task0');
    expect(hasFocus(tester, cardPart('task0')), isTrue);
    expectAllLanded(tester, container);
  });

  testWidgets('in another column, after passing over one more, it stays '
      'where it was dropped, selected, and the column is announced', (
    tester,
  ) async {
    final said = <String>[];
    final container = await _pump(tester, [
      ...tasksInARow(TaskStatus.todo, 1),
      ...tasksInARow(TaskStatus.doing, 2, name: 'busy'),
    ], said);
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringTo(const Offset(1600, 500));
    expect(cardsIn(tester, TaskStatus.done), ['task0']);
    await hand.bringOver(TaskStatus.doing, 'busy0', above: -5);
    await hand.drop();
    await settleDrop(tester);

    expect(cardsIn(tester, TaskStatus.doing), ['busy0', 'task0', 'busy1']);
    final saved = await _find(tester, container, 'task0');
    expect((saved?.status, saved?.position), (TaskStatus.doing, 0.5));
    expect(said, ['Regar as plantas: Fazendo.']);
    expect(container.selected, 'task0');
    expect(hasFocus(tester, cardPart('task0')), isTrue);
    expectAllLanded(tester, container);
  });

  testWidgets('among what is to do it slides to where its hour puts it', (
    tester,
  ) async {
    Task at(String id, int hour) => sampleTask(id: id).copyWith(
      startTime: () => ClockTime(hour, 0),
      endTime: ClockTime(hour + 1, 0),
    );
    final container = await _pump(tester, [
      for (var index = 0; index < 3; index++) at('t$index', 9 + index),
    ], []);
    final tops = [
      for (final id in ['t0', 't1', 't2']) topOf(tester, id),
    ];
    final hand = await CardInHand.take(tester, 't0');

    await hand.bringOver(TaskStatus.todo, 't2', above: -5);
    await hand.drop();
    await tester.pump(fallTime);
    expect(cardsIn(tester, TaskStatus.todo), ['t1', 't2', 't0']);
    await tester.pump(const Duration(milliseconds: 1));

    expect(cardsIn(tester, TaskStatus.todo), ['t0', 't1', 't2']);
    expect(topOf(tester, 't0'), tops.last);
    await tester.pump(const Duration(milliseconds: 80));
    expect(topOf(tester, 't0'), inExclusiveRange(tops.first, tops.last));
    await settleDrop(tester);
    expect(topOf(tester, 't0'), tops.first);
    expectAllLanded(tester, container);
  });

  testWidgets('among what is done its box pops, once it falls', (tester) async {
    final container = await _pump(tester, tasksInARow(TaskStatus.doing, 2), []);
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringTo(const Offset(1600, 500));
    await hand.drop();
    await tester.pump(fallTime);
    expect(boxScaleOf(tester, 'task0'), 1);

    await tester.pump(const Duration(milliseconds: 1));
    expect(boxScaleOf(tester, 'task0'), greaterThan(1.05));
    await tester.pump(const Duration(milliseconds: 301));
    await tester.pump();
    expect(boxScaleOf(tester, 'task0'), 1);
    await settleDrop(tester);
    expectAllLanded(tester, container);
  });

  testWidgets('the box of a card that was already done does not pop', (
    tester,
  ) async {
    await _pump(tester, tasksInARow(TaskStatus.done, 2), []);
    final hand = await CardInHand.take(tester, 'task0');

    await hand.bringOver(TaskStatus.done, 'task1', above: -5);
    await hand.drop();
    await tester.pump(wholeFall);

    for (var step = 0; step < 14; step++) {
      await tester.pump(const Duration(milliseconds: 20));
      expect(boxScaleOf(tester, 'task0'), closeTo(1, 1e-6));
    }
    await settleDrop(tester);
  });

  testWidgets('dropped in the very place it came from, nothing is saved', (
    tester,
  ) async {
    final tasks = [
      for (final task in tasksInARow(TaskStatus.doing, 3))
        task.copyWith(position: task.position * task.position),
    ];
    final container = await _pump(tester, tasks, []);
    final hand = await CardInHand.take(tester, 'task1');
    await hand.bringOver(TaskStatus.doing, 'task1', above: 4);

    await hand.drop();
    await settleDrop(tester);

    expect(await _find(tester, container, 'task1'), tasks[1]);
    expect(container.selected, 'task1');
  });
}
