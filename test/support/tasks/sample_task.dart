import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// An ordinary task to do on 24/12/2026, from 09:00 to 10:00: each test changes
/// what it is about.
Task sampleTask({String id = 't1'}) {
  return Task(
    id: id,
    title: 'Regar as plantas',
    description: '',
    day: Day(2026, 12, 24),
    dueDay: Day(2026, 12, 24),
    startTime: ClockTime(9, 0),
    endTime: ClockTime(10, 0),
    hasNoTime: false,
    status: TaskStatus.todo,
    priority: TaskPriority.medium,
    position: 0,
    categoryId: null,
    noteId: null,
    lateFromDay: null,
    doneOnDay: null,
    routineId: null,
  );
}
