import 'dart:math';

import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// What one day adds up to.
final class HeatDay {
  /// Creates the day with the sums as they are: `heatDays` adds them up.
  const HeatDay({
    required this.total,
    required this.done,
    required this.minutes,
    required this.doneByCategory,
  });

  /// The day with no task.
  static const HeatDay none = HeatDay(
    total: 0,
    done: 0,
    minutes: 0,
    doneByCategory: {},
  );

  /// How many tasks are on the day, in any status.
  final int total;

  /// How many of them are done.
  final int done;

  /// How long the done ones that have a start and hours took.
  final int minutes;

  /// How many are done in each category, by the code of the filter: the id of
  /// the category, or `noCategoryCode`.
  final Map<String, int> doneByCategory;

  @override
  bool operator ==(Object other) =>
      other is HeatDay &&
      other.total == total &&
      other.done == done &&
      other.minutes == minutes &&
      other.doneByCategory.length == doneByCategory.length &&
      doneByCategory.entries.every(
        (entry) => other.doneByCategory[entry.key] == entry.value,
      );

  @override
  int get hashCode => Object.hash(
    total,
    done,
    minutes,
    Object.hashAllUnordered([
      for (final MapEntry(:key, :value) in doneByCategory.entries)
        Object.hash(key, value),
    ]),
  );

  @override
  String toString() =>
      'HeatDay(total: $total, done: $done, minutes: $minutes, '
      'doneByCategory: $doneByCategory)';
}

/// The days that have a task, each with what it adds up to.
///
/// A category that is not among [categoryIds] counts as none.
Map<Day, HeatDay> heatDays(
  Iterable<Task> tasks, {
  required Set<String> categoryIds,
}) {
  final tasksByDay = <Day, List<Task>>{};
  for (final task in tasks) {
    (tasksByDay[task.day] ??= []).add(task);
  }
  return {
    for (final MapEntry(:key, :value) in tasksByDay.entries)
      key: _heatDay(value, categoryIds),
  };
}

HeatDay _heatDay(List<Task> tasks, Set<String> categoryIds) {
  final done = [
    for (final task in tasks)
      if (task.status == TaskStatus.done) task,
  ];
  final doneByCategory = <String, int>{};
  var minutes = 0;
  for (final task in done) {
    final code = facetCode(
      FilterFacet.category,
      task,
      categoryIds: categoryIds,
    );
    doneByCategory[code] = (doneByCategory[code] ?? 0) + 1;
    minutes += _minutesOf(task);
  }
  return HeatDay(
    total: tasks.length,
    done: done.length,
    minutes: minutes,
    doneByCategory: Map.unmodifiable(doneByCategory),
  );
}

// An end before the start counts nothing: the database takes such a row.
int _minutesOf(Task task) {
  final start = task.startTime;
  if (task.hasNoTime || start == null) {
    return 0;
  }
  return max(0, task.endTime.minuteOfDay - start.minuteOfDay);
}
