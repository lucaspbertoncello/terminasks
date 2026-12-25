import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_board.dart';
import '../../support/oracle/oracle_tasks.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  final today = Day(2026, 12, 24);

  for (final (index, entry) in oracleBoardCases('dayMarks').indexed) {
    final statuses = entry['statuses'] as List<Object?>;

    test('day mark $index: ${statuses.join(', ')}', () {
      final tasks = [
        for (final (id, status) in statuses.indexed)
          sampleTask(id: 't$id').copyWith(status: oracleStatus(status)),
      ];
      final open = entry['open'] as int;

      expect(dayMarks(tasks), {
        if (open > 0) today: (openCount: open, lateCount: entry['late'] as int),
      });
    });
  }

  test('a task of a routine leaves no mark', () {
    final routine = sampleTask().copyWith(
      status: TaskStatus.late,
      routineId: () => 'r1',
    );

    expect(dayMarks([routine]), isEmpty);
  });

  test('each day counts its own, and a day with nothing open is left out', () {
    final tomorrow = Day(2026, 12, 25);

    final marks = dayMarks([
      sampleTask(),
      sampleTask(id: 't2').copyWith(day: tomorrow, status: TaskStatus.late),
      sampleTask(id: 't3').copyWith(day: tomorrow, status: TaskStatus.doing),
      sampleTask(id: 't4')
          .copyWith(day: Day(2026, 12, 26), status: TaskStatus.done),
    ]);

    expect(marks, {
      today: (openCount: 1, lateCount: 0),
      tomorrow: (openCount: 2, lateCount: 1),
    });
  });
}
