import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/tasks/task_times.dart';

/// [task] with its deadline on [day], at [times].
///
/// An open task goes to the board of that day and is no longer late; when the
/// day is gone, it goes to the late ones of [today]. A done task stays where it
/// is, and one of a routine never leaves its day: only the hours change.
Task rescheduleTask(
  Task task, {
  required Day day,
  required TaskTimes times,
  required Day today,
}) {
  final rescheduled = task.copyWith(
    dueDay: task.isRoutine ? task.day : day,
    startTime: () => times.start,
    endTime: times.end,
    hasNoTime: times.hasNoTime,
  );
  if (task.isRoutine || task.status == TaskStatus.done) {
    return rescheduled;
  }
  if (day.isBefore(today)) {
    return rescheduled.copyWith(
      day: today,
      status: TaskStatus.late,
      lateFromDay: () => day,
    );
  }
  return rescheduled.copyWith(
    day: day,
    status: task.status == TaskStatus.late ? TaskStatus.todo : task.status,
    lateFromDay: () => null,
  );
}
