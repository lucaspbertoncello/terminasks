import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/place_in_agenda.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../support/tasks/sample_task.dart';

void main() {
  final today = Day(2026, 12, 24);
  final friday = Day(2026, 12, 25);
  final times = TaskTimes(ClockTime(14, 0), ClockTime(15, 0));

  test('from 08:00 to 23:59 it keeps its hours', () {
    final wholeDayTimes = TaskTimes(ClockTime(8, 0), ClockTime(23, 59));

    final placed = placeInAgenda(
      sampleTask(),
      day: today,
      times: wholeDayTimes,
      today: today,
    );

    expect(placed.hasNoTime, isFalse);
    expect(placed.startTime, ClockTime(8, 0));
    expect(placed.endTime, ClockTime(23, 59));
  });

  test('a common task goes to the day where it is left', () {
    final placed = placeInAgenda(
      sampleTask(),
      day: friday,
      times: times,
      today: today,
    );

    expect(placed.day, friday);
    expect(placed.dueDay, friday);
    expect(placed.status, TaskStatus.todo);
  });

  test('a task of a routine does not leave its day', () {
    final task = sampleTask().copyWith(routineId: () => 'r1');

    final placed = placeInAgenda(task, day: friday, times: times, today: today);

    expect(placed.day, today);
    expect(placed.dueDay, today);
    expect(placed.startTime, ClockTime(14, 0));
  });

  test('on a day that is gone it becomes late, from that day', () {
    final monday = Day(2026, 12, 21);

    final placed = placeInAgenda(
      sampleTask(),
      day: monday,
      times: times,
      today: today,
    );

    expect(placed.day, today);
    expect(placed.status, TaskStatus.late);
    expect(placed.lateFromDay, monday);
    expect(placed.dueDay, monday);
  });

  test('the one that had only a deadline gets a start', () {
    final task = sampleTask().copyWith(startTime: () => null);

    final placed = placeInAgenda(task, day: today, times: times, today: today);

    expect(placed.startTime, ClockTime(14, 0));
  });
}
