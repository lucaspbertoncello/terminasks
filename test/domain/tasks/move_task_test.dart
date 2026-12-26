import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/move_task.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_position.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/oracle/oracle_tasks.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  final rules = readOracleFile('task_rules.json') as Map<String, Object?>;
  final today = oracleDay(rules['today']);
  final neighbours = [
    for (final entry in oracleEntries(rules['neighbours'])) oracleTask(entry),
  ];
  final moves = oracleEntries(rules['move']);
  final toggles = oracleEntries(rules['toggle']);

  Task? onTop(Task? task) => task == null ? null : placeOnTop(task, neighbours);

  test('there are 117 moves and 39 toggles of today app to compare with', () {
    expect(moves, hasLength(117));
    expect(toggles, hasLength(39));
  });

  for (final (index, entry) in moves.indexed) {
    final task = oracleTask(entry['task']);
    final to = oracleStatus(entry['to']);

    test('move $index: ${task.status.code} → ${to.code}', () {
      final result = entry['result'];

      expect(
        onTop(moveTask(task, to, today: today)),
        result == null ? isNull : oracleTask(result),
      );
    });
  }

  for (final (index, entry) in toggles.indexed) {
    final task = oracleTask(entry['task']);

    test('toggle $index: ${task.status.code} → ${entry['to']}', () {
      expect(
        onTop(toggleTask(task, today: today)),
        oracleTask(entry['result']),
      );
    });
  }

  test('keeps the position, which who saves it decides', () {
    final task = sampleTask().copyWith(position: 4);

    expect(moveTask(task, TaskStatus.doing, today: today)?.position, 4);
    expect(moveTask(task, TaskStatus.done, today: today)?.position, 4);
    expect(toggleTask(task, today: today).position, 4);
  });

  test('keeps the note, whatever the move', () {
    final task = sampleTask().copyWith(noteId: () => 'n1');
    final done = toggleTask(task, today: today);

    expect(done.noteId, 'n1');
    expect(toggleTask(done, today: today).noteId, 'n1');
    expect(moveTask(task, TaskStatus.doing, today: today)?.noteId, 'n1');
  });

  for (final status in TaskStatus.values) {
    test('a ${status.code} task moved to its own column stays the same', () {
      final yesterday = Day(2026, 12, 23);
      final task = sampleTask().copyWith(
        day: yesterday,
        dueDay: yesterday,
        status: status,
        doneOnDay: () => status == TaskStatus.done ? yesterday : null,
      );

      expect(moveTask(task, status, today: today), task);
    });
  }

  test('completing a task of a routine keeps it on its day', () {
    final yesterday = Day(2026, 12, 23);
    final task = sampleTask().copyWith(
      day: yesterday,
      dueDay: yesterday,
      routineId: () => 'r1',
    );
    final done = task.copyWith(status: TaskStatus.done, doneOnDay: () => today);

    expect(toggleTask(task, today: today), done);
    expect(moveTask(task, TaskStatus.done, today: today), done);
  });

  test('reopening a task of a routine keeps it on its day', () {
    final task = sampleTask().copyWith(
      day: Day(2026, 12, 23),
      dueDay: Day(2026, 12, 25),
      status: TaskStatus.done,
      doneOnDay: () => today,
      routineId: () => 'r1',
    );

    expect(
      toggleTask(task, today: today),
      task.copyWith(status: TaskStatus.todo, doneOnDay: () => null),
    );
  });

  test('reopening keeps the day the delay started', () {
    final task = sampleTask().copyWith(
      dueDay: Day(2026, 12, 20),
      status: TaskStatus.done,
      lateFromDay: () => Day(2026, 11, 2),
      doneOnDay: () => today,
    );

    expect(
      toggleTask(task, today: today),
      task.copyWith(status: TaskStatus.late, doneOnDay: () => null),
    );
  });
}
