import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/day_shift.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';

import '../../support/oracle/oracle_board.dart';
import '../../support/tasks/sample_task.dart';

void main() {
  final tasks = {for (final task in oracleBoardTasks()) task.id: task};

  for (final (index, entry) in oracleBoardCases('shifts').indexed) {
    test('shift $index: ${entry['id']} is ${entry['shift']}', () {
      final task = tasks[entry['id']] ?? fail('unknown task');

      expect(shiftOf(task), oracleShifts[entry['shift']]);
    });
  }

  for (final (start, end, shift) in [
    (ClockTime(11, 59), ClockTime(13, 0), DayShift.morning),
    (ClockTime(12, 0), ClockTime(13, 0), DayShift.afternoon),
    (ClockTime(17, 59), ClockTime(19, 0), DayShift.afternoon),
    (ClockTime(18, 0), ClockTime(19, 0), DayShift.evening),
    (null, ClockTime(11, 59), DayShift.morning),
    (null, ClockTime(18, 0), DayShift.evening),
  ]) {
    test('from $start to $end is ${shift.name}', () {
      final task = sampleTask().copyWith(startTime: () => start, endTime: end);

      expect(shiftOf(task), shift);
    });
  }

  test('a task for any time has no shift of the clock', () {
    final task = sampleTask().copyWith(hasNoTime: true);

    expect(shiftOf(task), DayShift.any);
  });

  test('the time of a task is its start, or its end without one', () {
    final task = sampleTask();

    expect(workTimeOf(task), ClockTime(9, 0));
    expect(workTimeOf(task.copyWith(startTime: () => null)), ClockTime(10, 0));
  });

  test('each shift has a code and a name', () {
    expect(DayShift.values.map((shift) => (shift.code, shift.label)), [
      ('morning', 'manhã'),
      ('afternoon', 'tarde'),
      ('evening', 'noite'),
      ('any', 'qualquer momento'),
    ]);
  });
}
