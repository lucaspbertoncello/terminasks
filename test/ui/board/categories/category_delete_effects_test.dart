import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/settings/settings_repository_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/saved_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/setting_key.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/categories/category_actions_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';

import '../../../support/database/board_container.dart';
import '../../../support/database/category_scene.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';
import '../../../support/tasks/sample_task.dart';

BoardFilter _choosing(List<String> categoryIds) {
  return categoryIds.fold(
    BoardFilter.empty,
    (filter, id) => filter.toggled(FilterFacet.category, id),
  );
}

void main() {
  test('deleting a chosen category takes it out of the filter, and saves the '
      'filter', () async {
    final container = await boardContainer(
      categories: [house, health],
      filter: _choosing(['cas', 'sau']),
    );
    await boardLoaded(container);
    container.listen(boardFilterProvider, (_, _) {});

    await container.read(categoryActionsProvider).delete('cas');
    await pumpEventQueue();

    final kept = _choosing(['sau']);
    expect(container.read(boardFilterProvider), kept);
    expect(
      await container
          .read(settingsRepositoryProvider)
          .read(SettingKey.boardFilter),
      saveFilter(kept),
    );
  });

  test('the tasks and the fixed tasks of a deleted category have none at once, '
      'also on a day that has passed', () async {
    final past = Day(2026, 12, 20);
    final container = await boardContainer(
      categories: [waterCategory],
      parts: [samplePart()],
      tasks: [
        sampleTask().copyWith(categoryId: () => 'c1'),
        sampleTask(id: 't2').copyWith(
          day: past,
          dueDay: past,
          status: TaskStatus.done,
          doneOnDay: () => past,
          categoryId: () => 'c1',
        ),
      ],
    );
    await boardLoaded(container);
    Map<String, String?> onTheBoard() => {
      for (final task in container.read(dayTasksProvider).value ?? <Task>[])
        task.id: task.categoryId,
    };
    expect(onTheBoard(), {'t1': 'c1', 'r1@2026-12-24': 'c1'});

    await container.read(categoryActionsProvider).delete('c1');
    await pumpEventQueue();

    expect(await container.read(categoriesRepositoryProvider).all(), isEmpty);
    expect(onTheBoard(), {'t1': null, 'r1@2026-12-24': null});
    final before = await container.read(tasksRepositoryProvider).ofDay(past);
    expect(
      {for (final task in before) task.id: task.categoryId},
      {'t2': null, 'r1@2026-12-20': null},
    );
  });
}
