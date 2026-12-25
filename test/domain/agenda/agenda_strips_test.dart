import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/agenda/build_agenda_week.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/tasks/sample_task.dart';

final Day _monday = Day(2026, 12, 21);
final Day _today = Day(2026, 12, 24);
const int _todayIndex = 3;

Task _untimed(Task task) => task.copyWith(
  startTime: () => ClockTime(8, 0),
  endTime: ClockTime(23, 59),
  hasNoTime: true,
);

AgendaWeek _week(List<Task> tasks) =>
    agendaWeek(tasks, openDay: _today, today: _today);

void main() {
  test('a late one without a start time is not on the day it came from', () {
    final late = _untimed(sampleTask()).copyWith(
      status: TaskStatus.late,
      lateFromDay: () => _monday,
      dueDay: _monday,
    );

    final week = _week([late]);

    expect(week.days[0].blocks, isEmpty);
    expect(week.days[0].anyTime, isEmpty);
    expect(week.days[_todayIndex].anyTime, isEmpty);
    expect(week.days[_todayIndex].late, [late]);
  });

  test('on a day that is over an open untimed task is a common item', () {
    final open = _untimed(sampleTask()).copyWith(day: _monday);

    final chip = _week([open]).days[0].anyTime.single;

    expect(chip.outcome, isNull);
  });

  test('on a day that is over a done item and a routine one are badges', () {
    final done = _untimed(sampleTask(id: 'a'))
        .copyWith(day: _monday, status: TaskStatus.done);
    final skipped = _untimed(sampleTask(id: 'b'))
        .copyWith(day: _monday, routineId: () => 'r1');

    expect(
      [
        for (final chip in _week([done, skipped]).days[0].anyTime) chip.outcome,
      ],
      [AgendaOutcome.done, AgendaOutcome.skipped],
    );
  });

  test('today a done item and a routine one are common items', () {
    final done = _untimed(sampleTask(id: 'a'))
        .copyWith(status: TaskStatus.done);
    final ofRoutine = _untimed(sampleTask(id: 'b'))
        .copyWith(routineId: () => 'r1');

    final chips = _week([done, ofRoutine]).days[_todayIndex].anyTime;

    expect([for (final chip in chips) chip.outcome], [null, null]);
  });
}
