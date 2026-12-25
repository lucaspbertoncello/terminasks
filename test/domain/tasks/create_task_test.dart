import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/create_task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_tasks.dart';

void main() {
  final rules = readOracleFile('task_rules.json') as Map<String, Object?>;
  final today = oracleDay(rules['today']);
  final cases = oracleEntries(rules['create']);

  test('there are 15 new tasks of today app to compare with', () {
    expect(cases, hasLength(15));
  });

  for (final (index, entry) in cases.indexed) {
    final day = oracleDay(entry['day']);
    final start = oracleTime(entry['startTime']);
    final end = oracleTime(entry['endTime']);

    test('create $index: $day, $start to $end', () {
      final task = createTask(
        TaskDraft(
          title: '  Regar as plantas ',
          description: ' As da varanda. ',
          day: day,
          times: TaskTimes(start, end),
          priority: TaskPriority.high,
          categoryId: 'c1',
        ),
        id: 'novo',
        today: today,
      );

      expect(task, oracleTask(entry['result']));
    });
  }

  for (final title in ['', ' \t\n ']) {
    test('refuses the title "${title.replaceAll('\n', r'\n')}"', () {
      final task = createTask(
        TaskDraft(
          title: title,
          description: 'As da varanda.',
          day: Day(2026, 12, 24),
          times: TaskTimes.anyTime,
          priority: TaskPriority.medium,
          categoryId: null,
        ),
        id: 'novo',
        today: today,
      );

      expect(task, isNull);
    });
  }
}
