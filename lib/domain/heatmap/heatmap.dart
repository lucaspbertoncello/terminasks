import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_counts.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_ids.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_row.dart';
import 'package:terminasks/domain/heatmap/heat_scale.dart';
import 'package:terminasks/domain/heatmap/heat_stat.dart';
import 'package:terminasks/domain/heatmap/heat_streaks.dart';
import 'package:terminasks/domain/heatmap/heat_summary.dart';
import 'package:terminasks/domain/heatmap/heat_text.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/heatmap/heat_year.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// Everything the heatmap shows, ready to be drawn.
final class Heatmap {
  /// The map of the year of [openDay], of which the tasks of other years and
  /// the ones after [today] are left out.
  factory Heatmap.of(
    Iterable<Task> tasks, {
    required List<Category> categories,
    required HeatChoice choice,
    required Day openDay,
    required Day today,
  }) {
    final ids = categoryIds(categories);
    final known = choice.copyWith(filter: choice.filter.onlyWith(ids));
    final past = [
      for (final task in tasks)
        if (task.day.year == openDay.year && !task.day.isAfter(today)) task,
    ];
    final chosen = _inCategories(past, known.filter, ids);
    final days = heatDays(chosen, categoryIds: ids);
    final stretch = known.unit.stretchOf(openDay);
    final summary = HeatSummary.of(days, stretch);
    final streaks = heatStreaks(days, year: openDay.year, today: today);
    final isOneDay = known.unit == HeatUnit.day;
    return Heatmap._(
      year: HeatYear(openDay.year),
      openDay: openDay,
      today: today,
      choice: known,
      days: days,
      scale: HeatScale.of(known.measure, days.values),
      stretch: stretch,
      stats: heatStats(summary, streaks, unit: known.unit),
      categoryRows: heatCategoryRows(summary.doneByCategory, categories),
      weekdayRows: isOneDay ? null : heatWeekdayRows(summary.doneByWeekday),
      dayTasks: isOneDay ? _tasksOf(openDay, chosen) : null,
      counts: _doneByOption(past, ids),
    );
  }

  const Heatmap._({
    required this.year,
    required this.openDay,
    required this.today,
    required this.choice,
    required this._days,
    required this._scale,
    required this._stretch,
    required this.stats,
    required this.categoryRows,
    required this.weekdayRows,
    required this.dayTasks,
    required this.counts,
  });

  /// The grid of the year of the open day.
  final HeatYear year;

  /// The day that is open.
  final Day openDay;

  /// The day of today.
  final Day today;

  /// What was chosen, without the categories that are gone.
  final HeatChoice choice;

  final Map<Day, HeatDay> _days;
  final HeatScale _scale;
  final DaySpanOfYear _stretch;

  /// The numbers of the summary of the stretch, from four to six.
  final List<HeatStat> stats;

  /// What is done in each category in the stretch; empty when nothing is.
  final List<HeatRow> categoryRows;

  /// What is done on each day of the week in the stretch, or null with the
  /// unit of a day.
  final List<HeatRow>? weekdayRows;

  /// The tasks of the open day, in the order of what is to do, or null with any
  /// unit but a day.
  final List<Task>? dayTasks;

  /// How many are done in the year by the code of each option of the
  /// categories, whatever is chosen.
  final Map<String, int> counts;

  /// The level of the color of [day], from 0 to 4.
  int levelOf(Day day) => _scale.levelOf(_days[day] ?? HeatDay.none);

  /// What the cell of [day] tells.
  String textOf(Day day) => heatDayText(day, _days[day] ?? HeatDay.none);

  /// Whether [day] has not come yet.
  bool isFuture(Day day) => day.isAfter(today);

  /// Whether [day] is among the ones that the unit covers around the open day.
  bool isInStretch(Day day) =>
      !day.isBefore(_stretch.first) && !day.isAfter(_stretch.last);

  /// The name of the stretch, as `dezembro de 2026`.
  String get title => stretchTitle(choice.unit, openDay);

  /// Whether the title also tells that it is today.
  bool get saysToday => choice.unit == HeatUnit.day && openDay == today;
}

// Only the categories of the choice count: the other facets are never used.
List<Task> _inCategories(
  List<Task> tasks,
  BoardFilter filter,
  Set<String> categoryIds,
) {
  const facet = FilterFacet.category;
  return [
    for (final task in tasks)
      if (filter.matchesFacet(facet, task, categoryIds: categoryIds)) task,
  ];
}

List<Task> _tasksOf(Day day, List<Task> tasks) {
  final ofDay = tasks.where((task) => task.day == day).toList()
    ..sort((a, b) => compareInColumn(TaskStatus.todo, a, b));
  return List.unmodifiable(ofDay);
}

Map<String, int> _doneByOption(List<Task> tasks, Set<String> categoryIds) {
  return Map.unmodifiable(
    filterCounts(
      tasks.where((task) => task.status == TaskStatus.done),
      BoardFilter.empty,
      FilterFacet.category,
      categoryIds: categoryIds,
    ),
  );
}
