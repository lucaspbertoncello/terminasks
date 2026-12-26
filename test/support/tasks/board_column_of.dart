import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import 'tasks_in_a_row.dart';

/// The column of [status] with [count] tasks, called [name] and a number.
BoardColumn boardColumnOf(
  TaskStatus status,
  String name,
  int count, {
  String description = '',
}) {
  return (
    status: status,
    tasks: tasksInARow(status, count, name: name, description: description),
  );
}
