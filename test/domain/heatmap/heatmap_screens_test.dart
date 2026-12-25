import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/filter_options.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_categories.dart';
import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_heat_tasks.dart';
import '../../support/oracle/oracle_heatmap.dart';

final _categories = oracleCategories(oracleHeatValue('categories'));
final _tasks = oracleHeatTasks();

Heatmap _mapOf(Map<String, Object?> entry, {Day? openDay, Day? today}) {
  return Heatmap.of(
    _tasks,
    categories: _categories,
    choice: oracleHeatChoice(entry),
    openDay: openDay ?? oracleDay(entry['openDay']),
    today: today ?? oracleDay(entry['today']),
  );
}

List<Day> _daysOf(Heatmap map) {
  final count = map.year.first.daysUntil(map.year.last) + 1;
  return [for (var at = 0; at < count; at++) map.year.first.addDays(at)];
}

void _expectScreen(Map<String, Object?> entry) {
  final map = _mapOf(entry);

  expect(map.title, entry['title']);
  expect(map.saysToday, entry['saysToday']);
  expect(
    filterSummary(FilterFacet.category, map.choice.filter, _categories),
    entry['filter'],
  );
  expect([
    for (final stat in map.stats) [stat.name, stat.value, stat.note],
  ], entry['stats']);
  expect([
    for (final row in map.categoryRows) [row.name, row.count, row.sixteenths],
  ], entry['categories']);
  expect(
    map.weekdayRows?.map((row) => [row.count, row.sixteenths]).toList(),
    entry['weekdays'],
  );
  expect(
    map.dayTasks
        ?.map((task) => [task.title, task.status == TaskStatus.done])
        .toList(),
    entry['tasks'],
  );
  expect(_daysOf(map).map(map.levelOf).join(), entry['levels']);

  final from = oracleDay(entry['from']);
  final to = oracleDay(entry['to']);
  expect(
    _daysOf(map).where(map.isInStretch).toList(),
    _daysOf(map)
        .where((day) => !day.isBefore(from) && !day.isAfter(to))
        .toList(),
  );
}

void main() {
  final screens = oracleHeat('screens');
  final filters = oracleHeat('filters');

  test('there are 35 screens and 4 filters of today app', () {
    expect(screens, hasLength(35));
    expect(filters, hasLength(4));
  });

  for (final (index, entry) in screens.indexed) {
    final about =
        '${entry['openDay']}, ${entry['unit']}, ${entry['measure']}, '
        '${entry['chosen']}';
    test('screen $index ($about) is the one of today', () {
      _expectScreen(entry);
    });
  }

  for (final entry in filters) {
    final chosen = entry['chosen'] as List<Object?>;
    test('the count of each option does not change with $chosen', () {
      final map = _mapOf(
        {'measure': 'done', 'unit': 'month', 'chosen': chosen},
        openDay: Day(2026, 12, 24),
        today: Day(2026, 12, 24),
      );
      final rows = (entry['rows'] as List<Object?>).cast<List<Object?>>();

      expect(map.counts, {
        for (final [code as String?, _, _, count] in rows) ?code: count,
      });
      // With only a category that is gone, today app marks no row: here
      // nothing stays chosen, which is `todas`.
      expect(map.choice.filter.chosen(FilterFacet.category), {
        for (final [code as String?, _, isMarked, _] in rows)
          if (code != null && isMarked == true) code,
      });
    });
  }
}
