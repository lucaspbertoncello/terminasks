import 'dart:math';

import 'package:terminasks/domain/tasks/task.dart';

/// [task] above the ones of [dayTasks] that have its day and its status.
///
/// The task itself may be among them: it does not count.
Task placeOnTop(Task task, Iterable<Task> dayTasks) {
  final positions = [
    for (final other in dayTasks)
      if (other.id != task.id &&
          other.day == task.day &&
          other.status == task.status)
        other.position,
  ];
  final topmost = positions.isEmpty ? null : positions.reduce(min);
  return task.copyWith(position: positionBetween(null, topmost));
}

/// The position between the one above, [before], and the one below, [after];
/// null when there is none on that side.
double positionBetween(double? before, double? after) {
  return switch ((before, after)) {
    (null, null) => 0,
    (null, final after?) => after - 1,
    (final before?, null) => before + 1,
    (final before?, final after?) => (before + after) / 2,
  };
}
