import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/tasks/sample_task.dart';

/// A task with no empty field, each with a value of its own.
Task _fullTask() {
  return Task(
    id: 't1',
    title: 'Regar as plantas',
    description: 'As da varanda.',
    day: Day(2026, 12, 24),
    dueDay: Day(2026, 12, 23),
    startTime: ClockTime(9, 0),
    endTime: ClockTime(10, 0),
    hasNoTime: false,
    status: TaskStatus.done,
    priority: TaskPriority.high,
    position: 1.5,
    categoryId: 'c1',
    noteId: 'n1',
    lateFromDay: Day(2026, 12, 22),
    doneOnDay: Day(2026, 12, 21),
    routineId: 'r1',
  );
}

void main() {
  test('copyWith with nothing gives an equal task', () {
    expect(_fullTask().copyWith(), _fullTask());
    expect(_fullTask().copyWith().hashCode, _fullTask().hashCode);
    expect(sampleTask().copyWith(), sampleTask());
  });

  test('differs by the id', () {
    expect(sampleTask(), isNot(sampleTask(id: 't2')));
  });

  final day = Day(2027, 1, 4);
  final time = ClockTime(9, 30);
  for (final (field, change, read, value)
      in <(String, Task Function(Task), Object? Function(Task), Object)>[
        ('title', (t) => t.copyWith(title: 'x'), (t) => t.title, 'x'),
        (
          'description',
          (t) => t.copyWith(description: 'x'),
          (t) => t.description,
          'x',
        ),
        ('day', (t) => t.copyWith(day: day), (t) => t.day, day),
        ('dueDay', (t) => t.copyWith(dueDay: day), (t) => t.dueDay, day),
        (
          'startTime',
          (t) => t.copyWith(startTime: () => time),
          (t) => t.startTime,
          time,
        ),
        ('endTime', (t) => t.copyWith(endTime: time), (t) => t.endTime, time),
        (
          'hasNoTime',
          (t) => t.copyWith(hasNoTime: true),
          (t) => t.hasNoTime,
          true,
        ),
        (
          'status',
          (t) => t.copyWith(status: TaskStatus.late),
          (t) => t.status,
          TaskStatus.late,
        ),
        (
          'priority',
          (t) => t.copyWith(priority: TaskPriority.low),
          (t) => t.priority,
          TaskPriority.low,
        ),
        ('position', (t) => t.copyWith(position: 7), (t) => t.position, 7.0),
        (
          'categoryId',
          (t) => t.copyWith(categoryId: () => 'x'),
          (t) => t.categoryId,
          'x',
        ),
        ('noteId', (t) => t.copyWith(noteId: () => 'x'), (t) => t.noteId, 'x'),
        (
          'lateFromDay',
          (t) => t.copyWith(lateFromDay: () => day),
          (t) => t.lateFromDay,
          day,
        ),
        (
          'doneOnDay',
          (t) => t.copyWith(doneOnDay: () => day),
          (t) => t.doneOnDay,
          day,
        ),
        (
          'routineId',
          (t) => t.copyWith(routineId: () => 'x'),
          (t) => t.routineId,
          'x',
        ),
      ]) {
    test('copyWith changes $field, and the task is another one', () {
      final changed = change(_fullTask());

      expect(read(changed), value);
      expect(changed, isNot(_fullTask()));
    });
  }

  test('copyWith empties each field that may be empty', () {
    final task = _fullTask();

    expect(task.copyWith(startTime: () => null).startTime, isNull);
    expect(task.copyWith(categoryId: () => null).categoryId, isNull);
    expect(task.copyWith(noteId: () => null).noteId, isNull);
    expect(task.copyWith(lateFromDay: () => null).lateFromDay, isNull);
    expect(task.copyWith(doneOnDay: () => null).doneOnDay, isNull);
    expect(task.copyWith(routineId: () => null).routineId, isNull);
  });

  test('comes from a routine only when it has one', () {
    expect(_fullTask().isRoutine, isTrue);
    expect(sampleTask().isRoutine, isFalse);
  });

  test('shows its fields when written', () {
    expect(
      '${_fullTask()}',
      'Task(id: t1, title: Regar as plantas, description: As da varanda., '
          'day: 2026-12-24, dueDay: 2026-12-23, startTime: 09:00, '
          'endTime: 10:00, hasNoTime: false, status: done, priority: high, '
          'position: 1.5, categoryId: c1, noteId: n1, '
          'lateFromDay: 2026-12-22, doneOnDay: 2026-12-21, routineId: r1)',
    );
  });

  test('takes up to 90 letters of title and 280 of description', () {
    expect(maxTaskTitleLength, 90);
    expect(maxTaskDescriptionLength, 280);
  });
}
