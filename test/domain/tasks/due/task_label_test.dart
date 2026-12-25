import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/due/task_label.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/oracle/oracle_cards.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  for (final (index, card) in oracleCards().indexed) {
    test('label $index: ${card.task.id}, ${card.kind.name}', () {
      expect(
        taskLabel(card.task, now: card.now, category: card.category),
        card.label,
      );
    });
  }

  final now = DateTime(2026, 12, 24, 14, 36, 59);

  test('a done task is read as done, even with a delay', () {
    final task = sampleTask().copyWith(
      status: TaskStatus.done,
      lateFromDay: () => Day(2026, 12, 22),
    );

    expect(
      taskLabel(task, now: now, category: null),
      'Regar as plantas. Prioridade média. Concluída.',
    );
  });

  test('a skipped task for any time is read as skipped', () {
    final task = sampleTask().copyWith(
      day: Day(2026, 12, 23),
      dueDay: Day(2026, 12, 23),
      startTime: () => ClockTime(8, 0),
      endTime: ClockTime(23, 59),
      hasNoTime: true,
      routineId: () => 'r1',
    );

    expect(
      taskLabel(task, now: now, category: null),
      'Regar as plantas. Tarefa fixa. Prioridade média. Horário pulada.',
    );
  });

  test('the delay counts from the day it started', () {
    final task = sampleTask().copyWith(
      dueDay: Day(2026, 12, 3),
      status: TaskStatus.late,
      lateFromDay: () => Day(2026, 11, 2),
    );

    expect(
      taskLabel(task, now: now, category: null),
      'Regar as plantas. Prioridade média. '
      'Horário venceu qui 3, 10:00, há 1 mês.',
    );
  });

  test('a delay that starts today has no distance yet', () {
    final task = sampleTask().copyWith(
      status: TaskStatus.late,
      lateFromDay: () => Day(2026, 12, 24),
    );

    expect(
      taskLabel(task, now: now, category: null),
      'Regar as plantas. Prioridade média. Horário venceu qui 24, 10:00.',
    );
  });

  test('the minutes of an extreme are rounded up', () {
    final task = sampleTask().copyWith(
      startTime: () => ClockTime(14, 0),
      endTime: ClockTime(15, 0),
      priority: TaskPriority.extreme,
    );

    expect(
      taskLabel(task, now: now, category: null),
      'Regar as plantas. Prioridade extreme. '
      'Horário das 14:00 às 15:00. Faltam 24 min.',
    );
  });
}
