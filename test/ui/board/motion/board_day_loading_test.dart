import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';

import '../../../support/fakes/watched_tasks_repository.dart';
import '../../../support/motion/day_scene.dart';
import '../../../support/motion/trip_scene.dart';
import '../../../support/pump/pump_cards.dart';
import '../../../support/pump/pump_day.dart';

const Duration _reading = Duration(milliseconds: 300);

void main() {
  for (final (name, tasks) in [
    ('with cards', tasksOn(today, TaskStatus.doing, 1, 'old')),
    ('without any', const <Task>[]),
  ]) {
    for (final (isLater, side) in [(true, 22.0), (false, -22.0)]) {
      final day = today.addDays(isLater ? 7 : -7);
      final when = isLater ? 'later' : 'earlier';

      testWidgets('from a day $name, an $when week that takes 300 ms to be '
          'read brings its cards from its side when it comes', (tester) async {
        final answers = [
          Stream.value(tasks),
          Stream.fromFuture(
            Future.delayed(
              _reading,
              () => tasksOn(day, TaskStatus.todo, 2, 'new'),
            ),
          ),
        ];
        final container = await pumpDay(
          tester,
          overrides: [
            watchedTasksRepository(answer: () => answers.removeAt(0)),
          ],
        );

        container.open(day);
        await tester.pump();
        await tester.pump(dayInDelay);
        expect(cardPart('old0'), findsNothing);
        expect(cardPart('new0'), findsNothing);
        await tester.pump(_reading - dayInDelay);
        await waitForDatabase(tester);

        expectSeen(tester, 'new0', aside: side, opacity: 0);
        await tester.pump(const Duration(milliseconds: 34) + dayIn * 0.5);
        final seen = glide.transform(0.5);
        expectSeen(tester, 'new0', aside: side * (1 - seen), opacity: seen);
        await tester.pump(const Duration(seconds: 1));
        expectAllAtRest(tester, ['new0', 'new1']);
      });
    }
  }

  testWidgets('a week that was read while the cards went away waits for them', (
    tester,
  ) async {
    final day = today.addDays(7);
    final container = await pumpDay(
      tester,
      tasks: [
        ...tasksOn(today, TaskStatus.doing, 1, 'old'),
        ...tasksOn(day, TaskStatus.todo, 1, 'new'),
      ],
    );

    container.open(day);
    await waitForDatabase(tester);
    expect(cardPart('old0'), findsOneWidget);
    expect(cardPart('new0'), findsNothing);
    await tester.pump(dayInDelay);

    expectSeen(tester, 'new0', aside: 22, opacity: 0);
  });

  testWidgets('a filter written while the week is read still lets its cards '
      'come from their side', (tester) async {
    final day = today.addDays(7);
    final answers = [
      Stream.value(const <Task>[]),
      Stream.fromFuture(
        Future.delayed(_reading, () => tasksOn(day, TaskStatus.todo, 1, 'new')),
      ),
    ];
    final container = await pumpDay(
      tester,
      overrides: [watchedTasksRepository(answer: () => answers.removeAt(0))],
    );
    container.open(day);
    await tester.pump();

    container.read(boardFilterProvider.notifier).search('regar');
    await tester.pump(_reading);
    await waitForDatabase(tester);

    expectSeen(tester, 'new0', aside: 22, opacity: 0);
  });
}
