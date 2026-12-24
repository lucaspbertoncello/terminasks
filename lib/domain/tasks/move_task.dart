import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// Completes [task], or reopens it when it is done.
///
/// The position stays: who saves the task calls `placeOnTop`.
Task toggleTask(Task task, {required Day today}) {
  return task.status == TaskStatus.done
      ? _reopened(task, today)
      : _completed(task, today);
}

/// [task] in the column [to], or null when that column refuses it: only a task
/// with a delay goes to the late ones.
///
/// A done task is reopened on its way to another column. The position stays:
/// who saves the task calls `placeOnTop`.
Task? moveTask(Task task, TaskStatus to, {required Day today}) {
  if (to == task.status) {
    return task;
  }
  if (to == TaskStatus.done) {
    return _completed(task, today);
  }
  final open = task.status == TaskStatus.done ? _reopened(task, today) : task;
  if (to == TaskStatus.late && open.lateFromDay == null) {
    return null;
  }
  return open.copyWith(status: to);
}

// A task of a routine never leaves its day; the others go to the day on which
// they were done.
Task _completed(Task task, Day today) {
  return task.copyWith(
    day: task.isRoutine ? task.day : today,
    status: TaskStatus.done,
    doneOnDay: () => today,
  );
}

// Back to the day of the deadline or, when it is gone, to the late ones of
// today, with the delay it already had.
Task _reopened(Task task, Day today) {
  final isLate = !task.isRoutine && task.dueDay.isBefore(today);
  if (isLate) {
    return task.copyWith(
      day: today,
      status: TaskStatus.late,
      lateFromDay: () => task.lateFromDay ?? task.dueDay,
      doneOnDay: () => null,
    );
  }
  return task.copyWith(
    day: task.isRoutine ? task.day : task.dueDay,
    status: TaskStatus.todo,
    lateFromDay: () => null,
    doneOnDay: () => null,
  );
}
