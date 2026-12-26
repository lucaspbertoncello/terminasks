import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/heatmap/year_tasks_provider.dart';

import '../../support/database/heatmap_container.dart';
import '../../support/tasks/sample_task.dart';

final Day _tomorrow = Day(2026, 12, 25);

Task _taskOn(Day day) => sampleTask(id: day.code).copyWith(day: day);

/// The days that have a task in [year], as somebody who watches it knows them.
Future<List<String>> _daysOf(ProviderContainer container, int year) async {
  final tasks = container.listen(yearTasksProvider(year), (_, _) {});
  await pumpEventQueue();
  return [for (final task in tasks.read().requireValue) task.day.code]..sort();
}

void main() {
  test('has the year of today up to today, and the whole of one that is '
      'over', () async {
    final container = await heatmapContainer(
      tasks: [
        for (final day in [
          Day(2024, 12, 31),
          Day(2025, 1, 1),
          Day(2025, 12, 31),
          Day(2026, 1, 1),
          Day(2026, 12, 24),
          _tomorrow,
        ])
          _taskOn(day),
      ],
    );

    expect(await _daysOf(container, 2026), ['2026-01-01', '2026-12-24']);
    expect(await _daysOf(container, 2025), ['2025-01-01', '2025-12-31']);
  });

  test('a year that did not start has nothing, and reads nothing', () async {
    final container = await heatmapContainer(tasks: [_taskOn(Day(2027, 1, 1))]);

    expect(await _daysOf(container, 2027), isEmpty);
    expect(container.readsOf(2027), 0);
  });

  test('when the day turns, only the year of today is read again', () async {
    final container = await heatmapContainer(tasks: [_taskOn(_tomorrow)]);
    expect(await _daysOf(container, 2026), isEmpty);
    expect(await _daysOf(container, 2025), isEmpty);

    container.read(todayProvider.notifier).turnTo(_tomorrow);
    await pumpEventQueue();

    expect(await _daysOf(container, 2026), ['2026-12-25']);
    expect(container.readsOf(2026), 2);
    expect(container.readsOf(2025), 1);
  });

  test('is let go when nobody watches it', () async {
    final container = await heatmapContainer();
    final watched = container.listen(yearTasksProvider(2026), (_, _) {});
    await pumpEventQueue();
    expect(container.letGoOf(2026), 0);

    watched.close();
    await pumpEventQueue();

    expect(container.letGoOf(2026), 1);
  });

  test('a write that leaves the year the same tells no one', () async {
    final task = _taskOn(Day(2026, 3, 2));
    final container = await heatmapContainer(tasks: [task]);
    var tellings = 0;
    container.listen(yearTasksProvider(2026), (_, _) => tellings++);
    await pumpEventQueue();
    tellings = 0;
    final tasks = container.read(tasksRepositoryProvider);

    await tasks.save(task);
    await tasks.add(_taskOn(_tomorrow));
    await pumpEventQueue();
    expect(tellings, 0);

    await tasks.save(task.copyWith(title: 'Podar a roseira'));
    await pumpEventQueue();
    expect(tellings, 1);
  });
}
