import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_tasks.dart';

void main() {
  final rules = readOracleFile('task_rules.json') as Map<String, Object?>;
  final cases = oracleEntries(rules['formHours']);

  test('there are 12 pairs of hours of today app to compare with', () {
    expect(cases, hasLength(12));
  });

  for (final (index, entry) in cases.indexed) {
    test('formHours $index: "${entry['start']}" to "${entry['end']}"', () {
      final times = TaskTimes(
        oracleTime(entry['start']),
        oracleTime(entry['end']),
      );

      expect(times.start, oracleTime(entry['startTime']));
      expect(times.end, oracleTime(entry['endTime']));
      expect(times.hasNoTime, entry['hasNoTime']);
    });
  }

  test('drops a start at 23:59, which no end of the day comes after', () {
    final times = TaskTimes(ClockTime(23, 59), null);

    expect(times.start, isNull);
    expect(times.end, ClockTime(23, 59));
    expect(times.hasNoTime, isFalse);
  });

  test('any time goes from 08:00 to 23:59', () {
    expect(TaskTimes.anyTime.start, ClockTime(8, 0));
    expect(TaskTimes.anyTime.end, ClockTime(23, 59));
    expect(TaskTimes.anyTime.hasNoTime, isTrue);
    expect(TaskTimes(ClockTime(8, 0), ClockTime(23, 59)), TaskTimes.anyTime);
  });

  test('is equal to another one with the same start and end', () {
    final times = TaskTimes(ClockTime(9, 0), ClockTime(10, 0));

    expect(times, TaskTimes(ClockTime(9, 0), null));
    expect(times.hashCode, TaskTimes(ClockTime(9, 0), null).hashCode);
    expect(times, isNot(TaskTimes(ClockTime(9, 30), ClockTime(10, 0))));
    expect(times, isNot(TaskTimes(ClockTime(9, 0), ClockTime(10, 30))));
    expect(times, isNot(TaskTimes(null, ClockTime(10, 0))));
  });

  test('shows its hours when written', () {
    expect(
      '${TaskTimes(ClockTime(9, 0), ClockTime(10, 0))}',
      'TaskTimes(09:00, 10:00)',
    );
  });
}
