import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/due/fuse.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../../support/oracle/oracle_cards.dart';
import '../../../support/tasks/sample_task.dart';

const double _slack = 0.0001;

void _expectFuse(Fuse? fuse, OracleFuse? expected) {
  if (expected == null) {
    expect(fuse, isNull);
    return;
  }
  expect(fuse?.left, closeTo(expected.left, _slack));
  expect(fuse?.isLit, expected.isLit);
  expect(fuse?.isOver, expected.isOver);
  expect(fuse?.text, expected.text);
}

void main() {
  for (final (index, card) in oracleCards().indexed) {
    final expected = card.fuse;
    final shown = expected == null ? 'none' : expected.text ?? 'whole';

    test('fuse $index: ${card.task.id} has $shown', () {
      _expectFuse(Fuse.of(card.task, now: card.now), expected);
    });
  }

  final extreme = sampleTask().copyWith(
    startTime: () => ClockTime(14, 0),
    endTime: ClockTime(15, 0),
    priority: TaskPriority.extreme,
  );

  for (final moment in oracleFuseSeconds()) {
    test('second by second: ${moment.fuse.text}', () {
      final fuse = Fuse.of(extreme, now: moment.now);

      _expectFuse(fuse, moment.fuse);
      expect(fuse?.spoken, moment.spoken);
    });
  }

  test('rounds to the closest second', () {
    String? textAt(int millisecond) {
      final now = DateTime(2026, 12, 24, 14, 30, 0, millisecond);
      return Fuse.of(extreme, now: now)?.text;
    }

    expect(textAt(400), 'T−00:30:00');
    expect(textAt(600), 'T−00:29:59');
  });

  test('is over when the last second rounds to none', () {
    final fuse = Fuse.of(extreme, now: DateTime(2026, 12, 24, 14, 59, 59, 600));

    _expectFuse(fuse, (
      left: 0,
      isLit: false,
      isOver: true,
      text: 'T+00:00:00',
    ));
    expect(fuse?.spoken, 'Prazo estourado.');
  });

  test('of a day to come is whole, unlit and silent', () {
    final tomorrow = Day(2026, 12, 25);
    final task = extreme.copyWith(day: tomorrow, dueDay: tomorrow);
    final fuse = Fuse.of(task, now: DateTime(2026, 12, 24, 23, 59, 59));

    _expectFuse(fuse, (left: 1, isLit: false, isOver: false, text: null));
    expect(fuse?.spoken, isEmpty);
  });

  for (final start in [ClockTime(15, 0), ClockTime(16, 0)]) {
    test('stays whole when the end, 15:00, is not after $start', () {
      final task = extreme.copyWith(startTime: () => start);
      final fuse = Fuse.of(task, now: DateTime(2026, 12, 24, 14, 30));

      _expectFuse(fuse, (
        left: 1,
        isLit: true,
        isOver: false,
        text: 'T−00:30:00',
      ));
    });
  }

  for (final priority in [
    TaskPriority.low,
    TaskPriority.medium,
    TaskPriority.high,
  ]) {
    test('a task of ${priority.name} priority has none', () {
      final task = extreme.copyWith(priority: priority);

      expect(Fuse.of(task, now: DateTime(2026, 12, 24, 14, 30)), isNull);
    });
  }

  test('burns under way and on a task of a routine too', () {
    final now = DateTime(2026, 12, 24, 14, 30);
    final underWay = extreme.copyWith(status: TaskStatus.doing);
    final fixed = extreme.copyWith(routineId: () => 'r1');

    expect(Fuse.of(underWay, now: now)?.isLit, isTrue);
    expect(Fuse.of(fixed, now: now)?.isLit, isTrue);
  });

  test('a late extreme has none, even under way', () {
    final task = extreme.copyWith(
      status: TaskStatus.doing,
      lateFromDay: () => Day(2026, 12, 22),
    );

    expect(Fuse.of(task, now: DateTime(2026, 12, 24, 14, 30)), isNull);
  });
}
