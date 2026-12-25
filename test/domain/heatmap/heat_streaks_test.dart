import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_streaks.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_heatmap.dart';

const HeatDay _done = HeatDay(
  total: 1,
  done: 1,
  minutes: 0,
  doneByCategory: {},
);

const HeatDay _open = HeatDay(
  total: 1,
  done: 0,
  minutes: 0,
  doneByCategory: {},
);

void main() {
  final cases = oracleHeat('streaks');

  test('there are 11 cases of today app to compare with', () {
    expect(cases, hasLength(11));
  });

  for (final entry in cases) {
    final done = (entry['done'] as List<Object?>).map(oracleDay);
    final year = entry['year'] as int;
    final today = oracleDay(entry['today']);
    test('the streaks of $year on $today are the ones of today app', () {
      final days = {for (final day in done) day: _done};

      expect(heatStreaks(days, year: year, today: today), (
        current: entry['current'],
        longest: entry['longest'],
      ));
    });
  }

  test('a day with tasks and none done breaks the run', () {
    final days = {
      Day(2026, 3, 1): _done,
      Day(2026, 3, 2): _open,
      Day(2026, 3, 3): _done,
    };

    expect(heatStreaks(days, year: 2026, today: Day(2026, 3, 3)), (
      current: 1,
      longest: 1,
    ));
  });

  test('the current run goes on from yesterday while today is open', () {
    final days = {Day(2026, 3, 2): _done, Day(2026, 3, 3): _open};

    expect(heatStreaks(days, year: 2026, today: Day(2026, 3, 3)), (
      current: 1,
      longest: 1,
    ));
  });
}
