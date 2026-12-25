import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/day_span.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../support/oracle/oracle_agenda.dart';
import '../../support/oracle/oracle_tasks.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  final spans = oracleAgenda('spans');

  test('there are 11 spans of today app to compare with', () {
    expect(spans, hasLength(11));
  });

  for (final entry in spans) {
    final start = oracleTime(entry['startTime']);
    final end = oracleTime(entry['endTime'])!;

    test('the minutes of a task from $start to $end', () {
      final task = sampleTask().copyWith(startTime: () => start, endTime: end);

      expect(spanOf(task), (start: entry['start'], end: entry['end']));
    });
  }

  test('the minutes of the hours of a form are the ones of the task', () {
    final times = TaskTimes(null, oracleTime('18:00'));

    expect(spanOfTimes(times), (start: 17 * 60, end: 18 * 60));
  });
}
