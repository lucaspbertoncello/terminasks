import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/routines/sample_part.dart';

void main() {
  final day = Day(2026, 12, 24);

  test('is a task to do on its day, with what the part asks for', () {
    final occurrence = occurrenceOf(samplePart(), day);

    expect(
      occurrence,
      Task(
        id: 'r1@2026-12-24',
        title: 'Regar as plantas',
        description: 'As da varanda.',
        day: day,
        dueDay: day,
        startTime: ClockTime(9, 0),
        endTime: ClockTime(10, 0),
        hasNoTime: false,
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        position: 0,
        categoryId: 'c1',
        noteId: null,
        lateFromDay: null,
        doneOnDay: null,
        routineId: 'r1',
      ),
    );
  });

  test('points at the note of the part', () {
    expect(occurrenceOf(samplePart(noteId: 'n1'), day).noteId, 'n1');
  });

  for (final routineId in ['r1', '0b9c-41d2-a7', 'a@b']) {
    test('is named after the routine $routineId and the day', () {
      final routineDay = (routineId: routineId, day: day);
      final id = occurrenceId(routineDay);

      expect(id, '$routineId@2026-12-24');
      expect(routineDayOf(id), routineDay);
    });
  }

  for (final id in [
    't1',
    'r1@',
    '@2026-12-24',
    'r1@2026-02-30',
    'r1@2026-12-24x',
  ]) {
    test('does not read $id as the name of an occurrence', () {
      expect(routineDayOf(id), isNull);
    });
  }
}
