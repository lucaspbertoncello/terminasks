import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_content.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

import '../../support/oracle/oracle_tasks.dart';

TaskDraft _draft({String? start, String? end}) {
  return TaskDraft(
    title: '  Regar as plantas ',
    description: ' As da varanda. ',
    day: Day(2026, 12, 24),
    times: TaskTimes(oracleTime(start), oracleTime(end)),
    priority: TaskPriority.high,
    categoryId: 'c1',
    note: (id: 'n1', isNew: true),
  );
}

void main() {
  // The hours of the form, and the ones of the routine.
  const cases = [
    (start: '09:00', end: '10:00', from: '09:00', to: '10:00', any: false),
    (start: null, end: '18:00', from: '17:00', to: '18:00', any: false),
    (start: null, end: null, from: '17:00', to: '18:00', any: false),
    (start: null, end: '00:30', from: '00:00', to: '00:30', any: false),
    (start: null, end: '00:00', from: '00:00', to: '00:15', any: false),
    (start: null, end: '23:59', from: '22:59', to: '23:59', any: false),
    (start: '08:00', end: '23:59', from: '08:00', to: '23:59', any: true),
    (start: '23:59', end: null, from: '22:59', to: '23:59', any: false),
    (start: '23:59', end: '10:00', from: '22:59', to: '23:59', any: false),
  ];

  for (final entry in cases) {
    test('goes from ${entry.from} to ${entry.to} when the form says '
        '${entry.start} and ${entry.end}', () {
      final content = RoutineContent.of(
        _draft(start: entry.start, end: entry.end),
        Weekdays.workdays,
      );

      expect(content.startTime, oracleTime(entry.from));
      expect(content.endTime, oracleTime(entry.to));
      expect(content.hasNoTime, entry.any);
    });
  }

  test('asks for what the form says, on the chosen days', () {
    final content = RoutineContent.of(
      _draft(start: '09:00', end: '10:00'),
      Weekdays([1, 3]),
    );

    expect(content.title, 'Regar as plantas');
    expect(content.description, 'As da varanda.');
    expect(content.categoryId, 'c1');
    expect(content.noteId, 'n1');
    expect(content.priority, TaskPriority.high);
    expect(content.weekdays, Weekdays([1, 3]));
  });

  test('refuses to fall on no day', () {
    expect(
      () => RoutineContent.of(_draft(), Weekdays(const [])),
      throwsArgumentError,
    );
  });

  test('is equal only to a content with every field the same', () {
    RoutineContent content({
      String title = 'Regar',
      String description = '',
      String? categoryId = 'c1',
      String? noteId = 'n1',
      TaskPriority priority = TaskPriority.medium,
      int start = 9,
      int end = 10,
      bool hasNoTime = false,
      int weekday = 1,
    }) {
      return RoutineContent(
        title: title,
        description: description,
        categoryId: categoryId,
        noteId: noteId,
        priority: priority,
        startTime: ClockTime(start, 0),
        endTime: ClockTime(end, 0),
        hasNoTime: hasNoTime,
        weekdays: Weekdays([weekday]),
      );
    }

    expect(content(), content());
    expect(content().hashCode, content().hashCode);
    expect('${content()}', contains('noteId: n1'));
    for (final other in [
      content(title: 'Podar'),
      content(description: 'As da sala.'),
      content(categoryId: null),
      content(noteId: null),
      content(priority: TaskPriority.low),
      content(start: 8),
      content(end: 11),
      content(hasNoTime: true),
      content(weekday: 2),
    ]) {
      expect(content(), isNot(other));
    }
  });
}
