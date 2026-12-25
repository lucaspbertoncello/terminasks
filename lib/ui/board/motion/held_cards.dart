import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// A card that is leaving, which keeps its place until it is gone: the [task]
/// as it was, the column it was in, and the ids [above] it when it began to
/// leave, the nearest first.
typedef HeldCard = ({Task task, TaskStatus status, List<String> above});

/// The cards of [ids], by their ids, as they begin to leave [columns].
Map<String, HeldCard> heldCards(List<BoardColumn> columns, Set<String> ids) {
  return {
    for (final (:status, :tasks) in columns)
      for (final (index, task) in tasks.indexed)
        if (ids.contains(task.id))
          task.id: (
            task: task,
            status: status,
            above: [for (var at = index - 1; at >= 0; at--) tasks[at].id],
          ),
  };
}

/// [columns] with the cards of [held], in the order in which they began to
/// leave.
///
/// Each one goes below the nearest card that was above it and is still there,
/// or on top. A column that is gone comes back for the ones that leave it.
List<BoardColumn> columnsWithHeld(
  List<BoardColumn> columns,
  Iterable<HeldCard> held,
) {
  final shown = {
    for (final (:status, :tasks) in columns) status: [...tasks],
  };
  for (final (:task, :status, :above) in held) {
    final tasks = shown.putIfAbsent(status, () => []);
    final neighbor = above
        .map((id) => tasks.indexWhere((other) => other.id == id))
        .firstWhere((index) => index >= 0, orElse: () => -1);
    tasks.insert(neighbor + 1, task);
  }
  return [
    for (final status in TaskStatus.values)
      if (shown[status] case final tasks?) (status: status, tasks: tasks),
  ];
}
