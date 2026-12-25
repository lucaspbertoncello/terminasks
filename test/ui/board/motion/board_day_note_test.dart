import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';

import '../../../support/fakes/watched_tasks_repository.dart';
import '../../../support/motion/change_board.dart';
import '../../../support/motion/day_scene.dart';
import '../../../support/motion/reduce_motion.dart';
import '../../../support/motion/seen_through_fades.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_columns.dart';
import '../../../support/pump/pump_day.dart';

Finder _noteOf(TaskStatus status) {
  return find.descendant(
    of: columnOf(status),
    matching: find.byKey(const ValueKey('empty')),
  );
}

/// How much is seen of the text of the empty column of [status].
double _seenOf(WidgetTester tester, TaskStatus status) {
  return seenThroughFades(tester, _noteOf(status));
}

/// Opens friday, up to when its cards begin to come in.
Future<void> _enterFriday(
  WidgetTester tester,
  ProviderContainer container,
) async {
  container.open(friday);
  await tester.pump();
  await tester.pump(dayInDelay);
}

void main() {
  testWidgets('the text of an empty column of the new day comes from '
      'transparent, in 320 ms after 80', (tester) async {
    final container = await pumpTwoDays(tester);
    expect(_seenOf(tester, TaskStatus.todo), 1);

    await _enterFriday(tester, container);

    expect(_seenOf(tester, TaskStatus.doing), 0);
    await tester.pump(const Duration(milliseconds: 80));
    expect(_seenOf(tester, TaskStatus.doing), 0);
    await tester.pump(const Duration(milliseconds: 160));
    expect(_seenOf(tester, TaskStatus.doing), closeTo(0.5, 0.001));
    await tester.pump(const Duration(milliseconds: 150));
    expect(_seenOf(tester, TaskStatus.doing), closeTo(310 / 320, 0.001));
    await tester.pump(const Duration(milliseconds: 10));
    expect(_seenOf(tester, TaskStatus.doing), 1);
  });

  testWidgets('a column that is empty on both days says it until the new one '
      'comes, and then again', (tester) async {
    final container = await pumpDay(
      tester,
      tasks: [
        ...tasksOn(today, TaskStatus.doing, 1, 'old'),
        ...tasksOn(friday, TaskStatus.doing, 1, 'new'),
      ],
    );

    container.open(friday);
    await tester.pump();
    await tester.pump(dayOut * 0.5);
    expect(_seenOf(tester, TaskStatus.todo), 1);
    await tester.pump(dayInDelay - dayOut * 0.5);

    expect(_seenOf(tester, TaskStatus.todo), 0);
    await tester.pump(const Duration(milliseconds: 400));
    expect(_seenOf(tester, TaskStatus.todo), 1);
  });

  testWidgets('while another week is read, a day that was empty says nothing', (
    tester,
  ) async {
    final answers = [
      Stream.value(const <Task>[]),
      Stream.fromFuture(
        Future.delayed(const Duration(milliseconds: 300), () => <Task>[]),
      ),
    ];
    final container = await pumpDay(
      tester,
      overrides: [watchedTasksRepository(answer: () => answers.removeAt(0))],
    );

    container.open(today.addDays(7));
    await tester.pump();
    expect(_noteOf(TaskStatus.todo), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    await waitForDatabase(tester);

    expect(_seenOf(tester, TaskStatus.todo), 0);
    await tester.pump(const Duration(milliseconds: 400));
    expect(_seenOf(tester, TaskStatus.todo), 1);
  });

  testWidgets('a column that gets empty for another reason says it at once', (
    tester,
  ) async {
    final container = await pumpTwoDays(tester);
    await _enterFriday(tester, container);
    await tester.pump(const Duration(seconds: 1));

    await changeBoard(tester, container, (tasks) => tasks.delete('done0'));
    await tester.pump(const Duration(milliseconds: 201));
    await tester.pump();
    expect(_seenOf(tester, TaskStatus.done), 1);

    container.read(boardFilterProvider.notifier).search('nada disso');
    await tester.pump();
    expect(_seenOf(tester, TaskStatus.todo), 1);
  });

  testWidgets('with motion reduced the text is whole at once', (tester) async {
    reduceMotion(tester);
    final container = await pumpTwoDays(tester);

    container.open(friday);
    await tester.pump();

    expect(_seenOf(tester, TaskStatus.doing), 1);
  });
}
