import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/due/due_kind.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/oracle/oracle_cards.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  for (final (index, card) in oracleCards().indexed) {
    test('kind $index: ${card.task.id} is ${card.kind.name}', () {
      expect(dueKind(card.task, now: card.now), card.kind);
    });
  }

  final now = DateTime(2026, 12, 24, 14, 36, 59);

  test('a task is over from the minute of its deadline on', () {
    final task = sampleTask();

    expect(
      dueKind(task.copyWith(endTime: ClockTime(14, 37)), now: now),
      DueKind.soon,
    );
    expect(
      dueKind(task.copyWith(endTime: ClockTime(14, 36)), now: now),
      DueKind.over,
    );
  });

  test('a done task is done, even with a delay', () {
    final task = sampleTask().copyWith(
      status: TaskStatus.done,
      lateFromDay: () => Day(2026, 12, 22),
    );

    expect(dueKind(task, now: now), DueKind.done);
  });

  test('a done task of a routine was not skipped', () {
    final task = sampleTask().copyWith(
      day: Day(2026, 12, 23),
      dueDay: Day(2026, 12, 23),
      status: TaskStatus.done,
      routineId: () => 'r1',
    );

    expect(dueKind(task, now: now), DueKind.done);
  });

  test('a task of a routine under way was skipped when its day is gone', () {
    final task = sampleTask().copyWith(
      day: Day(2026, 12, 23),
      dueDay: Day(2026, 12, 23),
      status: TaskStatus.doing,
      routineId: () => 'r1',
    );

    expect(dueKind(task, now: now), DueKind.skipped);
  });

  test('a task with a delay is late, whatever its column', () {
    final task = sampleTask().copyWith(
      status: TaskStatus.doing,
      priority: TaskPriority.extreme,
      dueDay: Day(2026, 12, 22),
      lateFromDay: () => Day(2026, 12, 22),
    );

    expect(dueKind(task, now: now), DueKind.late);
  });

  test('only a late one and one whose deadline came are overdue', () {
    expect(DueKind.values.where((kind) => kind.isOverdue), [
      DueKind.late,
      DueKind.over,
    ]);
  });
}
