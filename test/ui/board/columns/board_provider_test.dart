import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/board/tasks/day_marks_provider.dart';
import 'package:terminasks/ui/board/tasks/day_progress_provider.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/look/today_scene.dart';
import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);

/// The ids of each column on screen, from the top.
Map<TaskStatus, List<String>> _idsOn(ProviderContainer container) {
  final columns = container.read(boardProvider).value?.columns ?? const [];
  return {
    for (final (:status, :tasks) in columns)
      status: [for (final task in tasks) task.id],
  };
}

void main() {
  group('follows the database', () {
    late ProviderContainer container;

    setUp(() async {
      container = await boardContainer(tasks: [sampleTask()]);
      await boardLoaded(container);
    });

    test('when a task is added', () async {
      await container
          .read(tasksRepositoryProvider)
          .add(sampleTask(id: 't2').copyWith(position: 1));
      await pumpEventQueue();

      expect(_idsOn(container)[TaskStatus.todo], ['t1', 't2']);
      expect(container.read(dayMarksProvider)[_today]?.openCount, 2);
      expect(container.read(dayProgressProvider).total, 2);
    });

    test('when a task changes', () async {
      await container
          .read(tasksRepositoryProvider)
          .save(
            sampleTask().copyWith(
              status: TaskStatus.done,
              doneOnDay: () => _today,
            ),
          );
      await pumpEventQueue();

      expect(_idsOn(container), {
        TaskStatus.todo: <String>[],
        TaskStatus.doing: <String>[],
        TaskStatus.done: ['t1'],
      });
      expect(container.read(dayMarksProvider), isEmpty);
      expect(container.read(dayProgressProvider).done, 1);
    });

    test('when a task is deleted', () async {
      await container.read(tasksRepositoryProvider).delete('t1');
      await pumpEventQueue();

      expect(container.read(boardProvider).value?.dayCount, 0);
      expect(container.read(dayMarksProvider), isEmpty);
      expect(container.read(dayProgressProvider).total, 0);
    });

    test('and a task of another week changes nothing', () async {
      final told = <Object?>[];
      container
        ..listen(boardProvider, (_, board) => told.add(board))
        ..listen(dayMarksProvider, (_, marks) => told.add(marks))
        ..listen(dayProgressProvider, (_, progress) => told.add(progress));

      await container
          .read(tasksRepositoryProvider)
          .add(sampleTask(id: 't2').copyWith(day: Day(2026, 12, 30)));
      await pumpEventQueue();

      expect(told, isEmpty);
    });
  });

  test('another week goes through loading and arrives', () async {
    final scene = todayScene();
    final container = await boardContainer(
      categories: scene.categories,
      tasks: scene.tasks,
    );
    await boardLoaded(container);

    container.read(openDayProvider.notifier).open(Day(2026, 12, 30));
    expect(container.read(boardProvider), isA<AsyncLoading<BoardView>>());
    expect(container.read(boardProvider).value, isNull);

    await boardLoaded(container);
    expect(_idsOn(container)[TaskStatus.todo], ['cake']);
  });

  test('is loading until the categories come', () async {
    final scene = todayScene();
    final categories = StreamController<List<Category>>();
    addTearDown(categories.close);
    final container = await boardContainer(
      categories: scene.categories,
      tasks: scene.tasks,
      filter: BoardFilter.empty.toggled(FilterFacet.category, 'sau'),
      overrides: [categoriesProvider.overrideWith((ref) => categories.stream)],
    );
    await pumpEventQueue();
    expect(container.read(dayTasksProvider).value, hasLength(12));
    expect(container.read(boardProvider), isA<AsyncLoading<BoardView>>());

    categories.add(scene.categories);
    await boardLoaded(container);

    expect(_idsOn(container)[TaskStatus.done], ['run']);
  });

  test('shows what the filter keeps and counts the whole day', () async {
    final scene = todayScene();
    final container = await boardContainer(
      categories: scene.categories,
      tasks: scene.tasks,
    );
    await boardLoaded(container);
    final whole = container.read(boardProvider).value;
    expect(whole?.isFiltered, isFalse);
    expect(whole?.shownCount, 12);

    container.read(boardFilterProvider.notifier)
      ..toggle(FilterFacet.priority, '3')
      ..toggle(FilterFacet.category, 'pes');

    final filtered = container.read(boardProvider).value;
    expect(filtered?.isFiltered, isTrue);
    expect(filtered?.shownCount, 2);
    expect(filtered?.dayCount, 12);
    expect(_idsOn(container), {
      TaskStatus.late: ['books'],
      TaskStatus.todo: ['dinner'],
      TaskStatus.doing: <String>[],
      TaskStatus.done: <String>[],
    });
  });

  test('is filtered by the words of the search alone', () async {
    final scene = todayScene();
    final container = await boardContainer(
      categories: scene.categories,
      tasks: scene.tasks,
    );
    await boardLoaded(container);

    container.read(boardFilterProvider.notifier).search('ceia');

    final found = container.read(boardProvider).value;
    expect(found?.isFiltered, isTrue);
    expect(found?.shownCount, 2);
    expect(found?.dayCount, 12);
  });

  test('a task on a trip passes the filter until the trip ends', () async {
    final task = sampleTask();
    final container = await boardContainer(
      tasks: [task],
      filter: BoardFilter.empty.withText('nada disso'),
    );
    await boardLoaded(container);
    expect(_idsOn(container)[TaskStatus.todo], isEmpty);
    final trips = container.read(taskTripsProvider.notifier);

    final number = trips.start(
      before: task,
      after: task.copyWith(status: TaskStatus.done),
    );
    expect(_idsOn(container)[TaskStatus.todo], ['t1']);

    trips.end('t1', number);
    expect(_idsOn(container)[TaskStatus.todo], isEmpty);
  });
}
