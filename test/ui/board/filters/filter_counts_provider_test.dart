import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/filters/filter_counts_provider.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/look/today_scene.dart';

void main() {
  final scene = todayScene();

  test('counts what each option would bring of the open day', () async {
    final container = await boardContainer(
      categories: scene.categories,
      tasks: scene.tasks,
      filter: BoardFilter.empty
          .toggled(FilterFacet.category, 'pes')
          .toggled(FilterFacet.priority, '3'),
    );
    await boardLoaded(container);

    expect(container.read(filterCountsProvider(FilterFacet.category)), {
      'pes': 2,
      'tra': 1,
    });
    expect(container.read(filterCountsProvider(FilterFacet.status)), {
      'late': 1,
      'todo': 1,
    });

    container.read(boardFilterProvider.notifier).clearAll();
    container.read(openDayProvider.notifier).open(Day(2026, 12, 26));
    expect(container.read(filterCountsProvider(FilterFacet.category)), {
      noCategoryCode: 1,
      'est': 1,
    });
  });

  test('is empty while the categories load', () async {
    final categories = StreamController<List<Category>>();
    addTearDown(categories.close);
    final container = await boardContainer(
      categories: scene.categories,
      tasks: scene.tasks,
      overrides: [categoriesProvider.overrideWith((ref) => categories.stream)],
    );
    await pumpEventQueue();

    expect(container.read(dayTasksProvider).value, hasLength(12));
    expect(container.read(filterCountsProvider(FilterFacet.category)), isEmpty);
  });
}
