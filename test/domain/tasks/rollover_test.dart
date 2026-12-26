import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/rollover.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_tasks.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  final rules = readOracleFile('task_rules.json') as Map<String, Object?>;
  final cases = oracleEntries(rules['rollover']);

  test('there are 3 changes of day of today app to compare with', () {
    expect(cases, hasLength(3));
  });

  for (final (index, entry) in cases.indexed) {
    final tasks = oracleEntries(entry['tasks']).map(oracleTask).toList();
    final startPosition = (entry['startPosition'] as num).toDouble();

    test('rollover $index: ${tasks.length} tasks from $startPosition', () {
      expect(
        rollOver(
          tasks,
          today: oracleDay(entry['today']),
          startPosition: startPosition,
        ),
        oracleEntries(entry['moved']).map(oracleTask).toList(),
      );
    });
  }

  final yesterday = Day(2026, 12, 23);
  final today = Day(2026, 12, 24);

  test('keeps the day the delay started', () {
    final task = sampleTask().copyWith(
      day: yesterday,
      dueDay: Day(2026, 12, 20),
      lateFromDay: () => Day(2026, 11, 2),
    );

    expect(rollOver([task], today: today, startPosition: 0), [
      task.copyWith(day: today, status: TaskStatus.late),
    ]);
  });

  test('keeps the note', () {
    final task = sampleTask().copyWith(
      day: yesterday,
      dueDay: yesterday,
      noteId: () => 'n1',
    );

    final moved = rollOver([task], today: today, startPosition: 0);

    expect(moved.single.noteId, 'n1');
  });

  test('leaves a task of a routine on its day', () {
    final task = sampleTask().copyWith(
      day: yesterday,
      dueDay: yesterday,
      status: TaskStatus.doing,
      routineId: () => 'r1',
    );

    expect(rollOver([task], today: today, startPosition: 0), isEmpty);
  });

  test('puts the same deadline in the order of the id', () {
    final tasks = [
      for (final id in ['c', 'a', 'b'])
        sampleTask(id: id).copyWith(day: yesterday, dueDay: yesterday),
    ];
    final moved = rollOver(tasks, today: today, startPosition: 0);

    expect(moved.map((task) => task.id), ['a', 'b', 'c']);
  });

  test('finds nothing more after it was done', () {
    final task = sampleTask().copyWith(day: yesterday, dueDay: yesterday);
    final moved = rollOver([task], today: today, startPosition: 0);

    expect(moved, hasLength(1));
    expect(rollOver(moved, today: today, startPosition: 1), isEmpty);
  });
}
