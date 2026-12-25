import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import 'sample_task.dart';

/// One task in each of [statuses], in this order.
List<Task> tasksIn(List<TaskStatus> statuses) {
  return [
    for (final (index, status) in statuses.indexed)
      sampleTask(id: '$index').copyWith(status: status),
  ];
}
