import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_moves.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_heatmap.dart';
import '../../support/oracle/oracle_tasks.dart';

void main() {
  test('the same day in another year is the one of today app', () {
    final cases = oracleHeat('yearShifts');

    expect(cases, hasLength(6));
    for (final entry in cases) {
      final day = oracleDay(entry['day']);
      final year = day.year + (entry['years'] as int);

      expect(
        sameDayInYear(day, year: year),
        oracleDay(entry['result']),
        reason: '$day to $year',
      );
    }
  });

  test('there is no same day out of the years 1 to 9998', () {
    final day = Day(2026, 12, 24);

    expect(sameDayInYear(day, year: 0), isNull);
    expect(sameDayInYear(day, year: 9999), isNull);
    expect(sameDayInYear(day, year: 1), Day(1, 12, 24));
    expect(sameDayInYear(day, year: 9998), Day(9998, 12, 24));
  });

  test('the arrows move as in today app', () {
    final cases = oracleHeat('moves');

    expect(cases, hasLength(9));
    for (final entry in cases) {
      final columns = entry['columns'] as int;
      final rows = entry['rows'] as int;
      final day = oracleDay(entry['day']);

      expect(
        heatMove(day, columns: columns, rows: rows),
        oracleDayOrNull(entry['result']),
        reason: '$day by $columns columns and $rows rows',
      );
    }
  });

  test('no way leaves the years 1 to 9998', () {
    expect(heatMove(Day(1, 1, 1), columns: -1), isNull);
    expect(heatMove(Day(9998, 12, 31), columns: 1), isNull);
    expect(heatMove(Day(1, 1, 1), rows: -1), isNull);
    expect(heatMove(Day(9998, 12, 31), rows: 1), isNull);
    expect(heatMove(Day(1, 1, 8), columns: -1), Day(1, 1, 1));
    expect(heatMove(Day(9998, 12, 24), columns: 1), Day(9998, 12, 31));
  });
}
