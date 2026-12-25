import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/due/task_deadline.dart';

import '../../../support/tasks/sample_task.dart';

void main() {
  // The board has it today, but it was for another day.
  final task = sampleTask().copyWith(
    dueDay: Day(2026, 12, 20),
    startTime: () => ClockTime(9, 5),
    endTime: ClockTime(16, 45),
  );

  test('the deadline is the end, on the day of the deadline', () {
    expect(deadlineOf(task), DateTime(2026, 12, 20, 16, 45));
  });

  test('the start is on the day of the deadline too', () {
    expect(startOf(task), DateTime(2026, 12, 20, 9, 5));
  });

  test('a task with only a deadline has no start', () {
    expect(startOf(task.copyWith(startTime: () => null)), isNull);
  });

  group('minutesUntil', () {
    final now = DateTime(2026, 12, 24, 10, 40);

    test('counts the minutes to a moment ahead', () {
      expect(minutesUntil(DateTime(2026, 12, 24, 12), now: now), 80);
    });

    test('is negative for a moment gone by', () {
      expect(minutesUntil(DateTime(2026, 12, 24, 10), now: now), -40);
    });

    test('is the same through the whole minute of the clock', () {
      for (final second in [0, 1, 30, 59]) {
        final later = now.add(Duration(seconds: second));

        expect(minutesUntil(DateTime(2026, 12, 24, 12), now: later), 80);
        expect(minutesUntil(DateTime(2026, 12, 24, 10), now: later), -40);
      }
    });
  });
}
