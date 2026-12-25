import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import 'sample_task.dart';

/// [count] tasks one below the other in the column of [status], called [name]
/// and a number: `task0`, `task1`...
List<Task> tasksInARow(
  TaskStatus status,
  int count, {
  String name = 'task',
  String description = '',
}) {
  return [
    for (var index = 0; index < count; index++)
      sampleTask(id: '$name$index').copyWith(
        status: status,
        position: index.toDouble(),
        description: description,
      ),
  ];
}
