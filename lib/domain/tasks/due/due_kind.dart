import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/due/task_deadline.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// How a task stands before its deadline.
enum DueKind {
  /// It was done.
  done,

  /// It came from a routine, and its day went by without it.
  skipped,

  /// It was left open on a day before today.
  late,

  /// Its deadline has come.
  over,

  /// It is for today, and its deadline is still to come.
  soon,

  /// It is for another day.
  future;

  /// Whether the task is overdue or late: its deadline went by, and it is
  /// still owed.
  bool get isOverdue => this == late || this == over;
}

/// How [task] stands at [now]: the first kind that fits, in the order in which
/// they are declared.
DueKind dueKind(Task task, {required DateTime now}) {
  final today = Day.of(now);
  if (task.status == TaskStatus.done) {
    return DueKind.done;
  }
  if (task.isRoutine && task.day.isBefore(today)) {
    return DueKind.skipped;
  }
  if (task.lateFromDay != null) {
    return DueKind.late;
  }
  if (!deadlineOf(task).isAfter(now)) {
    return DueKind.over;
  }
  return task.day == today ? DueKind.soon : DueKind.future;
}
