import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/due/due_text.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/oracle/oracle_cards.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  for (final (index, card) in oracleCards().indexed) {
    final line = card.due.map((part) => part.text).join();

    test('due $index: ${card.task.id} says "$line"', () {
      expect(dueTexts(card.task, now: card.now), card.due);
    });
  }

  final now = DateTime(2026, 12, 24, 14, 36, 59);

  for (final (start, distance) in [
    (ClockTime(15, 0), 'em 24 min'),
    (ClockTime(16, 36), 'em 2h'),
    (ClockTime(15, 36), 'em 1h'),
    (ClockTime(14, 36), 'agora'),
  ]) {
    test('at 14:36:59, a task that starts at $start says "$distance"', () {
      final task = sampleTask().copyWith(
        startTime: () => start,
        endTime: ClockTime(18, 0),
      );

      expect(dueTexts(task, now: now), [
        (text: '$start–18:00 ', kind: DueTextKind.plain),
        (text: distance, kind: DueTextKind.relative),
      ]);
    });
  }

  test('without a start, the distance goes to the deadline', () {
    final task = sampleTask().copyWith(
      startTime: () => null,
      endTime: ClockTime(15, 41),
    );

    expect(dueTexts(task, now: now), [
      (text: '15:41 ', kind: DueTextKind.plain),
      (text: 'em 1h05', kind: DueTextKind.relative),
    ]);
  });

  group('an extreme from 14:00 to 15:00', () {
    final task = sampleTask().copyWith(
      startTime: () => ClockTime(14, 0),
      endTime: ClockTime(15, 0),
      priority: TaskPriority.extreme,
    );

    test('counts the seconds left', () {
      expect(dueTexts(task, now: now), [
        (text: '14:00–15:00 ', kind: DueTextKind.plain),
        (text: 'T−00:23:01', kind: DueTextKind.countdown),
      ]);
    });

    test('counts the seconds past the deadline', () {
      expect(dueTexts(task, now: DateTime(2026, 12, 24, 15, 0, 30)), [
        (text: '14:00–15:00 ', kind: DueTextKind.plain),
        (text: 'T+00:00:30', kind: DueTextKind.overtime),
      ]);
    });
  });

  group('a task for any time', () {
    final anyTime = sampleTask().copyWith(
      startTime: () => ClockTime(8, 0),
      endTime: ClockTime(23, 59),
      hasNoTime: true,
    );

    test('says so when it is done', () {
      final task = anyTime.copyWith(status: TaskStatus.done);

      expect(dueTexts(task, now: now), [
        (text: 'qualquer momento', kind: DueTextKind.plain),
      ]);
    });

    test('says that it was skipped', () {
      final task = anyTime.copyWith(
        day: Day(2026, 12, 23),
        dueDay: Day(2026, 12, 23),
        routineId: () => 'r1',
      );

      expect(dueTexts(task, now: now), [
        (text: 'pulada', kind: DueTextKind.plain),
      ]);
    });
  });

  test('the delay counts from the day it started', () {
    final task = sampleTask().copyWith(
      dueDay: Day(2026, 12, 3),
      status: TaskStatus.late,
      lateFromDay: () => Day(2026, 11, 2),
    );

    expect(delayText(task, now: now), 'há 1 mês');
    expect(dueTexts(task, now: now), [
      (text: '03/12 10:00 ', kind: DueTextKind.plain),
      (text: 'há 1 mês', kind: DueTextKind.relative),
    ]);
  });

  test('the day and the month of a late task have two digits', () {
    final task = sampleTask().copyWith(
      dueDay: Day(2026, 1, 5),
      status: TaskStatus.late,
      lateFromDay: () => Day(2026, 1, 5),
    );

    expect(dueTexts(task, now: now), [
      (text: '05/01 10:00 ', kind: DueTextKind.plain),
      (text: 'há 11 meses', kind: DueTextKind.relative),
    ]);
  });

  test('a done task that was never late has no delay', () {
    final task = sampleTask().copyWith(
      dueDay: Day(2026, 12, 23),
      status: TaskStatus.done,
    );

    expect(delayText(task, now: now), isNull);
  });

  test('a delay that starts today has no distance yet', () {
    final task = sampleTask().copyWith(
      status: TaskStatus.late,
      lateFromDay: () => Day(2026, 12, 24),
    );

    expect(delayText(task, now: now), isNull);
    expect(dueTexts(task, now: now), [
      (text: '24/12 10:00', kind: DueTextKind.plain),
    ]);
  });
}
