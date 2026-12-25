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
final Day _tuesday = Day(2026, 12, 22);
final Day _today = Day(2026, 12, 24);
const int _todayIndex = 3;

Task _late(String id, {required Day from, ClockTime? start, ClockTime? end}) {
  return sampleTask(id: id).copyWith(
    status: TaskStatus.late,
    lateFromDay: () => from,
    dueDay: from,
    startTime: () => start,
    endTime: end,
  );
}

Task _untimed(Task task) => task.copyWith(
  startTime: () => ClockTime(8, 0),
  endTime: ClockTime(23, 59),
  hasNoTime: true,
);

AgendaWeek _week(List<Task> tasks, {Day? openDay}) =>
    agendaWeek(tasks, openDay: openDay ?? _today, today: _today);

List<String> _blockIds(AgendaWeek week, int day) => [
  for (final block in week.days[day].blocks) block.task.id,
];

void main() {
  test('the order of the list does not matter, and the ties go by id', () {
    final tasks = [
      sampleTask(id: 'c'),
      sampleTask(id: 'a'),
      sampleTask(id: 'b'),
      _untimed(sampleTask(id: 'y')),
      _untimed(sampleTask(id: 'x')),
      _late('n', from: _monday),
      _late('m', from: _monday),
    ];

    for (final list in [tasks, tasks.reversed.toList()]) {
      final day = _week(list).days[_todayIndex];

      expect(_blockIds(_week(list), _todayIndex), ['a', 'b', 'c']);
      expect([for (final chip in day.anyTime) chip.task.id], ['x', 'y']);
      expect([for (final task in day.late) task.id], ['m', 'n']);
    }
  });

  test('the same task twice gives one block', () {
    final week = _week([sampleTask(), sampleTask()]);

    expect(_blockIds(week, _todayIndex), ['t1']);
  });

  test('two late ones with a deadline on the same day go by the hour', () {
    final week = _week([
      _late('a', from: _monday, end: ClockTime(17, 0)),
      _late('b', from: _monday, end: ClockTime(9, 0)),
    ]);

    expect(
      [for (final task in week.days[_todayIndex].late) task.id],
      ['b', 'a'],
    );
  });

  test('a late one from another week does not move the first hour', () {
    final week = _week([
      _late(
        'a',
        from: Day(2026, 12, 17),
        start: ClockTime(3, 0),
        end: ClockTime(4, 0),
      ),
    ]);

    expect(week.firstHour, 6);
    expect(week.blockOf('a'), isNull);
  });

  test('a late one that was done is a common block on its day', () {
    final done = _late(
      'a',
      from: _monday,
      end: ClockTime(10, 0),
    ).copyWith(status: TaskStatus.done, doneOnDay: () => _today);

    final week = _week([done]);

    expect(week.days[0].blocks, isEmpty);
    expect(week.days[_todayIndex].blocks.single.outcome, isNull);
    expect(week.hasLate, isFalse);
  });

  test('a late one is drawn where it left only when that day is over', () {
    final friday = Day(2026, 12, 25);

    final week = _week([_late('a', from: friday, end: ClockTime(10, 0))]);

    expect(week.days[4].blocks, isEmpty);
  });

  test('on a day that is over an open block is still owed', () {
    final week = _week([sampleTask().copyWith(day: _tuesday)]);

    expect(week.days[1].blocks.single.outcome, AgendaOutcome.late);
  });

  test('today a done task and one of a routine are common blocks', () {
    final week = _week([
      sampleTask(id: 'a').copyWith(status: TaskStatus.done),
      sampleTask(id: 'b').copyWith(routineId: () => 'r1'),
    ]);

    expect(
      [for (final block in week.days[_todayIndex].blocks) block.outcome],
      [null, null],
    );
  });

  test('in a gone week a late one is only on the day it left', () {
    final week = _week([
      _late('a', from: Day(2026, 12, 17), end: ClockTime(10, 0)),
    ], openDay: Day(2026, 12, 17));

    expect(_blockIds(week, _todayIndex), ['a']);
    expect(week.hasLate, isFalse);
    expect(week.hasAnyTime, isFalse);
  });

  test('the first hour is the one of the earliest block before 06:00', () {
    final early = sampleTask().copyWith(
      startTime: () => ClockTime(4, 30),
      endTime: ClockTime(5, 0),
    );

    expect(_week([early]).firstHour, 4);
    expect(_week(const []).firstHour, 6);
  });

  test('a badge before 06:00 moves the first hour too', () {
    final done = sampleTask().copyWith(
      day: _tuesday,
      status: TaskStatus.done,
      startTime: () => ClockTime(4, 30),
      endTime: ClockTime(5, 0),
    );
    final late = _late(
      'a',
      from: _monday,
      start: ClockTime(3, 30),
      end: ClockTime(5, 0),
    );

    expect(_week([done]).firstHour, 4);
    expect(_week([late]).firstHour, 3);
  });
}
