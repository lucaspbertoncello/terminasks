import 'package:terminasks/domain/tasks/task.dart';

/// Which of [a] and [b] comes first by the deadline: the day, then the hour,
/// then the id.
int compareDeadlines(Task a, Task b) {
  final byDay = a.dueDay.compareTo(b.dueDay);
  if (byDay != 0) {
    return byDay;
  }
  final byTime = a.endTime.compareTo(b.endTime);
  return byTime != 0 ? byTime : a.id.compareTo(b.id);
}
