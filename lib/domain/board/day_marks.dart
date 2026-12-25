import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// What the tab of a day tells: how many tasks are open there, and how many of
/// them are late. A late task counts in both.
typedef DayMark = ({int openCount, int lateCount});

/// The mark of each day of [tasks] that has something open.
///
/// The tasks of routines are left out: they would mark every day of theirs.
Map<Day, DayMark> dayMarks(Iterable<Task> tasks) {
  final marks = <Day, DayMark>{};
  for (final task in tasks) {
    if (task.isRoutine || task.status == TaskStatus.done) {
      continue;
    }
    final mark = marks[task.day] ?? (openCount: 0, lateCount: 0);
    final isLate = task.status == TaskStatus.late;
    marks[task.day] = (
      openCount: mark.openCount + 1,
      lateCount: mark.lateCount + (isLate ? 1 : 0),
    );
  }
  return marks;
}
