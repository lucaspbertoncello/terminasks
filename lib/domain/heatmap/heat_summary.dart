import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';

/// What a stretch of days adds up to, the days without a task too.
final class HeatSummary {
  /// Adds up the days of [stretch], each with what [days] has of it.
  factory HeatSummary.of(Map<Day, HeatDay> days, DaySpanOfYear stretch) {
    final length = stretch.first.daysUntil(stretch.last) + 1;
    // In the order of the calendar, which the best day of a tie follows.
    final calendar = List.generate(length, stretch.first.addDays);
    final byDay = {for (final day in calendar) day: days[day] ?? HeatDay.none};
    final sums = byDay.values;
    return HeatSummary._(
      done: sums.fold(0, (sum, day) => sum + day.done),
      total: sums.fold(0, (sum, day) => sum + day.total),
      minutes: sums.fold(0, (sum, day) => sum + day.minutes),
      days: length,
      activeDays: sums.where((day) => day.done > 0).length,
      best: _bestOf(byDay),
      doneByCategory: _doneByCategory(sums),
      doneByWeekday: _doneByWeekday(byDay),
    );
  }

  const HeatSummary._({
    required this.done,
    required this.total,
    required this.minutes,
    required this.days,
    required this.activeDays,
    required this.best,
    required this.doneByCategory,
    required this.doneByWeekday,
  });

  /// How many tasks are done.
  final int done;

  /// How many tasks there are, in any status.
  final int total;

  /// How long the done ones took.
  final int minutes;

  /// How many days the stretch has.
  final int days;

  /// How many of them have something done.
  final int activeDays;

  /// The day with the most done, the oldest one in a tie, or null when nothing
  /// is done.
  final ({Day day, int done})? best;

  /// How many are done in each category, by the code of the filter.
  final Map<String, int> doneByCategory;

  /// How many are done on each day of the week, Monday first.
  final List<int> doneByWeekday;

  /// The done ones over the total, in whole percent, and 0 without a task.
  int get percent => total == 0 ? 0 : (done / total * 100).round();
}

({Day day, int done})? _bestOf(Map<Day, HeatDay> byDay) {
  ({Day day, int done})? best;
  for (final MapEntry(key: day, value: sums) in byDay.entries) {
    if (sums.done > (best?.done ?? 0)) {
      best = (day: day, done: sums.done);
    }
  }
  return best;
}

Map<String, int> _doneByCategory(Iterable<HeatDay> days) {
  final counts = <String, int>{};
  for (final day in days) {
    for (final MapEntry(key: code, value: done) in day.doneByCategory.entries) {
      counts[code] = (counts[code] ?? 0) + done;
    }
  }
  return Map.unmodifiable(counts);
}

List<int> _doneByWeekday(Map<Day, HeatDay> byDay) {
  final counts = List.filled(DateTime.daysPerWeek, 0);
  for (final MapEntry(key: day, value: sums) in byDay.entries) {
    counts[day.weekday - DateTime.monday] += sums.done;
  }
  return List.unmodifiable(counts);
}
