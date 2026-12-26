import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/reschedule_task.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_tasks.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  final rules = readOracleFile('task_rules.json') as Map<String, Object?>;
  final today = oracleDay(rules['today']);
  final cases = oracleEntries(rules['reschedule']);

  test('there are 117 new deadlines of today app to compare with', () {
    expect(cases, hasLength(117));
  });

  for (final (index, entry) in cases.indexed) {
    final task = oracleTask(entry['task']);
    final day = oracleDay(entry['day']);
    final times = entry['hasNoTime'] == true
        ? TaskTimes.anyTime
        : TaskTimes(
            oracleTime(entry['startTime']),
            oracleTime(entry['endTime']),
          );

    test('reschedule $index: ${task.status.code} to $day, $times', () {
      expect(
        rescheduleTask(task, day: day, times: times, today: today),
        oracleTask(entry['result']),
      );
    });
  }

  for (final (name, days) in [('to come', 1), ('that is gone', -1)]) {
    test('keeps the note on a day $name', () {
      final rescheduled = rescheduleTask(
        sampleTask().copyWith(noteId: () => 'n1'),
        day: today.addDays(days),
        times: TaskTimes.anyTime,
        today: today,
      );

      expect(rescheduled.noteId, 'n1');
    });
  }
}
