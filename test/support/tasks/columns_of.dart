import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import 'sample_task.dart';

/// The columns of [board], in which each status has the ids of its tasks, from
/// the top.
List<BoardColumn> columnsOf(Map<TaskStatus, List<String>> board) {
  return [
    for (final MapEntry(key: status, value: ids) in board.entries)
      (
        status: status,
        tasks: [
          for (final id in ids) sampleTask(id: id).copyWith(status: status),
        ],
      ),
  ];
}
