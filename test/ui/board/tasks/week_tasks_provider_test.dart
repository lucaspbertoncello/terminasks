import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/tasks/week_tasks_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/fakes/watched_tasks_repository.dart';
import '../../../support/tasks/sample_task.dart';

final Day _monday = Day(2026, 12, 21);
final Day _nextMonday = Day(2026, 12, 28);

Task _taskOn(Day day) => sampleTask(id: day.code).copyWith(day: day);

WatchedTasksRepository _repositoryOf(ProviderContainer container) {
  return container.read(tasksRepositoryProvider) as WatchedTasksRepository;
}

void main() {
  test('has the tasks from Monday to Sunday', () async {
    final container = await boardContainer(
      tasks: [
        for (final day in [
          _monday.addDays(-1),
          _monday,
          _monday.addDays(6),
          _nextMonday,
        ])
          _taskOn(day),
      ],
    );
    await boardLoaded(container);

    final tasks = container.read(weekTasksProvider(_monday)).value;

    expect(tasks?.map((task) => task.day.code), ['2026-12-21', '2026-12-27']);
  });

  test('is read once for all the days of the week', () async {
    final container = await boardContainer(
      overrides: [watchedTasksRepository()],
    );
    await boardLoaded(container);

    for (var count = 0; count < 7; count++) {
      container.read(openDayProvider.notifier).open(_monday.addDays(count));
      await pumpEventQueue();
    }

    expect(_repositoryOf(container).asked, [_monday]);
    expect(_repositoryOf(container).letGo, isEmpty);
  });

  test('is let go when another week opens', () async {
    final container = await boardContainer(
      overrides: [watchedTasksRepository()],
    );
    await boardLoaded(container);

    container.read(openDayProvider.notifier).open(_nextMonday);
    await boardLoaded(container);
    await pumpEventQueue();

    expect(_repositoryOf(container).asked, [_monday, _nextMonday]);
    expect(_repositoryOf(container).letGo, [_monday]);
  });

  test('a write that leaves the week the same tells no one', () async {
    final container = await boardContainer(tasks: [_taskOn(_monday)]);
    await boardLoaded(container);
    var tellings = 0;
    container.listen(weekTasksProvider(_monday), (_, _) => tellings++);
    final tasks = container.read(tasksRepositoryProvider);

    await tasks.save(_taskOn(_monday));
    await tasks.add(_taskOn(_nextMonday));
    await pumpEventQueue();
    expect(tellings, 0);

    await tasks.save(_taskOn(_monday).copyWith(title: 'Podar a roseira'));
    await pumpEventQueue();
    expect(tellings, 1);
  });
}
