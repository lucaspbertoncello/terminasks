import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/starting_categories.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/columns/board_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';

import '../fakes/watched_tasks_repository.dart';
import '../look/today_scene.dart';
import '../oracle/measured_moment.dart';
import '../routines/sample_part.dart';
import '../routines/water_category.dart';
import '../tasks/sample_task.dart';
import 'board_container.dart';

void main() {
  test('starts loading, with the clock stopped at the measured '
      'moment', () async {
    final container = await boardContainer(tasks: [sampleTask()]);

    expect(container.read(boardProvider).isLoading, isTrue);
    expect(container.read(readNowProvider)(), measuredMoment);
    expect(container.read(todayProvider), Day.of(measuredMoment));
    await boardLoaded(container);
    expect(container.read(boardProvider).value?.dayCount, 1);
  });

  test('has the categories of a new database, or the ones given', () async {
    final fresh = await boardContainer();
    final scene = todayScene();
    final given = await boardContainer(categories: scene.categories);
    await boardLoaded(fresh);
    await boardLoaded(given);

    expect(
      fresh.read(categoriesProvider).value?.map((category) => category.name),
      startingCategories.map((category) => category.name),
    );
    expect(given.read(categoriesProvider).value, scene.categories);
  });

  test('has the routines of the parts, without the days that were '
      'removed', () async {
    final part = samplePart(sinceDay: Day(2026, 12, 24));
    final container = await boardContainer(
      tasks: [
        sampleTask(),
        occurrenceOf(part, Day(2026, 12, 24)),
        occurrenceOf(part, Day(2026, 12, 25)),
      ],
      parts: [
        part,
        samplePart(id: 'p2', routineId: 'r2'),
      ],
      removed: {'r1@2026-12-24'},
      categories: [waterCategory],
    );
    await boardLoaded(container);

    List<String>? idsOf(Day day) {
      container.read(openDayProvider.notifier).open(day);
      final tasks = container.read(dayTasksProvider).value;
      return tasks?.map((task) => task.id).toList();
    }

    expect(idsOf(Day(2026, 12, 24)), unorderedEquals(['t1', 'r2@2026-12-24']));
    expect(
      idsOf(Day(2026, 12, 25)),
      unorderedEquals(['r1@2026-12-25', 'r2@2026-12-25']),
    );
  });

  test('takes the moment and the filter given', () async {
    final filter = BoardFilter.empty.toggled(FilterFacet.status, 'done');
    final container = await boardContainer(
      now: DateTime(2026, 3, 2, 8),
      filter: filter,
    );

    expect(container.read(todayProvider), Day(2026, 3, 2));
    expect(container.read(boardFilterProvider), filter);
  });

  test('a board that failed is loaded too', () async {
    final container = await boardContainer(
      overrides: [
        watchedTasksRepository(answer: () => throw Exception('locked')),
      ],
    );

    await boardLoaded(container);

    expect(container.read(boardProvider).hasError, isTrue);
  });
}
