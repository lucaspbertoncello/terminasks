import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// Takes what was left open on the days before [today] to its late ones, and
/// gives only the tasks that changed.
///
/// They come in the order of the deadline, with positions that go up one by one
/// from [startPosition]. A task of a routine stays on its day: it was skipped,
/// it is not owed.
List<Task> rollOver(
  Iterable<Task> tasks, {
  required Day today,
  required double startPosition,
}) {
  final left = tasks.where((task) => _isLeftBehind(task, today)).toList()
    ..sort(_compareDeadlines);
  return [
    for (final (index, task) in left.indexed)
      task.copyWith(
        day: today,
        status: TaskStatus.late,
        lateFromDay: () => task.lateFromDay ?? task.dueDay,
        position: startPosition + index,
      ),
  ];
}

bool _isLeftBehind(Task task, Day today) {
  return task.status != TaskStatus.done &&
      task.day.isBefore(today) &&
      !task.isRoutine;
}

int _compareDeadlines(Task a, Task b) {
  final byDay = a.dueDay.compareTo(b.dueDay);
  if (byDay != 0) {
    return byDay;
  }
  final byTime = a.endTime.compareTo(b.endTime);
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}
