import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/heatmap/heat_choice_provider.dart';
import 'package:terminasks/ui/heatmap/heatmap_provider.dart';

import '../../support/database/category_scene.dart' show health, house;
import '../../support/database/heatmap_container.dart';
import '../../support/database/save_parts.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';
import '../../support/tasks/sample_task.dart';

final Day _march = Day(2026, 3, 2);

Task _done(Day day, {String? categoryId}) {
  return sampleTask(
    id: 'done ${day.code}',
  ).copyWith(day: day, status: TaskStatus.done, categoryId: () => categoryId);
}

void main() {
  test('a task of the year that is saved, completed or deleted changes the '
      'map', () async {
    final container = await heatmapContainer();
    final heatmap = container.watchHeatmap();
    final tasks = container.read(tasksRepositoryProvider);
    await pumpEventQueue();
    String text() => heatmap().requireValue.textOf(_march);
    expect(text(), endsWith('nada feito'));
    final task = sampleTask().copyWith(day: _march);

    await tasks.add(task);
    await pumpEventQueue();
    expect(text(), contains('nada feito de 1'));

    await tasks.save(task.copyWith(status: TaskStatus.done));
    await pumpEventQueue();
    expect(text(), contains('1 feita de 1'));

    await tasks.delete('t1');
    await pumpEventQueue();
    expect(text(), endsWith('nada feito'));
  });

  test('a routine that is saved changes the map', () async {
    final container = await heatmapContainer(categories: [waterCategory]);
    final heatmap = container.watchHeatmap();
    await pumpEventQueue();
    expect(heatmap().requireValue.stats.first.note, 'de 0');

    await saveParts(container.database, [
      samplePart(sinceDay: Day(2026, 12, 20)),
    ], now: () => measuredMoment);
    await pumpEventQueue();

    expect(heatmap().requireValue.stats.first.note, 'de 5');
  });

  test('a category that is renamed or deleted changes the map', () async {
    final container = await heatmapContainer(
      tasks: [_done(Day(2026, 12, 2), categoryId: house.id)],
      categories: [house, health],
    );
    final heatmap = container.watchHeatmap();
    final categories = container.read(categoriesRepositoryProvider);
    await pumpEventQueue();
    String name() => heatmap().requireValue.categoryRows.single.name;
    expect(name(), contains('casa'));

    await categories.save(
      Category(id: house.id, name: 'Lar', color: house.color),
    );
    await pumpEventQueue();
    expect(name(), contains('lar'));

    await categories.delete(house.id);
    await pumpEventQueue();
    expect(name(), 'sem categoria');
  });

  test('another day of the year, another measure and another stretch read '
      'nothing again', () async {
    final container = await heatmapContainer(tasks: [_done(_march)]);
    final heatmap = container.watchHeatmap();
    await pumpEventQueue();

    container.read(openDayProvider.notifier).open(_march);
    await pumpEventQueue();
    expect(heatmap().requireValue.openDay, _march);
    container.read(heatChoiceProvider.notifier)
      ..chooseMeasure(HeatMeasure.rate)
      ..chooseUnit(HeatUnit.day);
    await pumpEventQueue();

    final Heatmap(:choice, :title) = heatmap().requireValue;
    expect(choice.measure, HeatMeasure.rate);
    expect(title, 'segunda-feira, 2 de março');
    expect(container.readsOf(2026), 1);
    expect(container.letGoOf(2026), 0);
  });

  test('another year is loading until it is read, and the one before is let '
      'go', () async {
    final container = await heatmapContainer(tasks: [_done(Day(2025, 12, 2))]);
    final heatmap = container.watchHeatmap();
    await pumpEventQueue();

    container.read(openDayProvider.notifier).open(Day(2025, 12, 24));
    expect(heatmap(), isA<AsyncLoading<Heatmap>>());
    await pumpEventQueue();

    expect(heatmap().requireValue.year.year, 2025);
    expect(heatmap().requireValue.stats.first.value, '1');
    expect(container.readsOf(2025), 1);
    expect(container.letGoOf(2026), 1);
  });

  test('when the day turns, the map has the new today', () async {
    final tomorrow = Day(2026, 12, 25);
    final container = await heatmapContainer(tasks: [_done(tomorrow)]);
    final heatmap = container.watchHeatmap();
    await pumpEventQueue();
    expect(heatmap().requireValue.isFuture(tomorrow), isTrue);

    container.read(todayProvider.notifier).turnTo(tomorrow);
    await pumpEventQueue();

    expect(heatmap().requireValue.isFuture(tomorrow), isFalse);
    expect(heatmap().requireValue.textOf(tomorrow), contains('1 feita'));
  });

  test('leaving the view lets the reading go', () async {
    final container = await heatmapContainer();
    final watched = container.listen(heatmapProvider, (_, _) {});
    await pumpEventQueue();

    watched.close();
    await pumpEventQueue();

    expect(container.letGoOf(2026), 1);
  });

  test('a write that changes nothing of the year does not make the map '
      'again', () async {
    final task = _done(_march);
    final container = await heatmapContainer(
      tasks: [task],
      categories: [waterCategory],
    );
    final heatmap = container.watchHeatmap();
    await pumpEventQueue();
    final before = heatmap().requireValue;

    await container.read(tasksRepositoryProvider).save(task);
    await saveParts(container.database, [
      samplePart(sinceDay: Day(2027, 1, 1)),
    ], now: () => measuredMoment);
    await pumpEventQueue();

    expect(heatmap().requireValue, same(before));
  });
}
