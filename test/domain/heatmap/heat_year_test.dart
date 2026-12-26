import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_year.dart';

import '../../support/oracle/oracle_heatmap.dart';

/// The days of the grid of [year], column by column.
List<Day?> _cells(HeatYear year) {
  return [
    for (var column = 0; column < year.columns; column++)
      for (var row = 0; row < DateTime.daysPerWeek; row++)
        year.dayAt(column, row),
  ];
}

/// How many columns go from each month of [year] to the next one.
List<int> _spansOf(HeatYear year) {
  final edges = [for (final month in year.months) month.column, year.columns];
  return [
    for (var month = 0; month < year.months.length; month++)
      edges[month + 1] - edges[month],
  ];
}

/// Checks that each day of [year] has one cell, and only one.
void _expectOneCellForEachDay(HeatYear year) {
  final days = [
    for (var i = 0; i <= year.first.daysUntil(year.last); i++)
      year.first.addDays(i),
  ];

  expect(_cells(year).nonNulls.toList(), days);
  for (final day in days) {
    final place = year.placeOf(day);
    expect(year.dayAt(place.column, place.row), day);
  }
}

void main() {
  test('the 14 years of today app have the same grid', () {
    final cases = oracleHeat('years');

    expect(cases, hasLength(14));
    for (final entry in cases) {
      final year = HeatYear(entry['year'] as int);
      final cells = _cells(year);

      expect(year.columns, entry['columns'], reason: '${year.year}');
      expect(
        cells.take(7).where((day) => day == null),
        hasLength(entry['emptyBefore'] as int),
        reason: 'before ${year.year}',
      );
      expect(
        cells.skip(cells.length - 7).where((day) => day == null),
        hasLength(entry['emptyAfter'] as int),
        reason: 'after ${year.year}',
      );
      expect(
        [
          for (final (index, month) in year.months.indexed)
            [month.column, _spansOf(year)[index]],
        ],
        entry['months'],
        reason: 'months of ${year.year}',
      );
    }
  });

  test('a year goes from 1 January to 31 December', () {
    const year = HeatYear(2026);

    expect(year.first, Day(2026, 1, 1));
    expect(year.last, Day(2026, 12, 31));
  });

  test('the months start on their first day', () {
    expect(
      [for (final month in const HeatYear(2026).months) month.first],
      [for (var month = 1; month <= 12; month++) Day(2026, month, 1)],
    );
  });

  test('each day of 2024 and of 2026 has one cell, and only one', () {
    _expectOneCellForEachDay(const HeatYear(2024));
    _expectOneCellForEachDay(const HeatYear(2026));
  });

  test('a leap year that starts on a Sunday has 54 columns', () {
    const year = HeatYear(2040);
    final cells = _cells(year);

    expect(year.columns, 54);
    expect(cells.take(7).where((day) => day == null), hasLength(6));
    expect(cells.skip(53 * 7).where((day) => day == null), hasLength(6));
    expect(year.dayAt(53, 0), Day(2040, 12, 31));
    expect(year.placeOf(Day(2040, 12, 31)), (column: 53, row: 0));
    expect(year.months.last.column + _spansOf(year).last, 54);
    _expectOneCellForEachDay(year);
  });

  test('the first and the last year of the heatmap work', () {
    for (final year in const [HeatYear(1), HeatYear(9998)]) {
      _expectOneCellForEachDay(year);
      expect(year.months, hasLength(12));
    }
  });
}
