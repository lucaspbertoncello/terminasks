import 'dart:math';

import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// [columns] with [task] in the one [over] which it is dragged, at [place]
/// among the others, or last when they are fewer.
///
/// With [showsEmptyLate] the column of the late ones is there also without any.
List<BoardColumn> draggedColumns(
  List<BoardColumn> columns,
  Task task, {
  required TaskStatus over,
  required int place,
  bool showsEmptyLate = false,
}) {
  final shown = {
    for (final (:status, :tasks) in columns)
      status: [
        for (final other in tasks)
          if (other.id != task.id) other,
      ],
  };
  if (showsEmptyLate) {
    shown.putIfAbsent(TaskStatus.late, () => []);
  }
  final others = shown.putIfAbsent(over, () => []);
  others.insert(min(place, others.length), task);
  return columnsInOrder(shown);
}
