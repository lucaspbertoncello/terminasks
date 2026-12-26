import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/day_shift.dart';
import 'package:terminasks/domain/tasks/due/task_deadline.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// A column of the board, with its tasks from the top.
typedef BoardColumn = ({TaskStatus status, List<Task> tasks});

/// Which of [a] and [b] comes first in the column of [status].
///
/// What is to do follows the clock, after what is extreme; the other columns
/// follow the position. Two tasks that tie go by their ids.
int compareInColumn(TaskStatus status, Task a, Task b) {
  final byRule = status == TaskStatus.todo
      ? _compareToDo(a, b)
      : a.position.compareTo(b.position);
  return byRule != 0 ? byRule : a.id.compareTo(b.id);
}

/// The columns to show for [dayTasks], in their order, with what [filter]
/// keeps.
///
/// A status left out of the filter has no column. The late one also goes when
/// it has nothing to show, unless [showsEmptyLate]. In a column that is there,
/// the tasks of [alwaysKept] are shown whatever the filter says.
List<BoardColumn> boardColumns(
  Iterable<Task> dayTasks,
  BoardFilter filter, {
  required Set<String> categoryIds,
  Set<String> alwaysKept = const {},
  bool showsEmptyLate = false,
}) {
  final kept = dayTasks
      .where(
        (task) =>
            alwaysKept.contains(task.id) ||
            filter.matches(task, categoryIds: categoryIds),
      )
      .toList();
  final columns = <BoardColumn>[
    for (final status in TaskStatus.values)
      if (filter.showsColumn(status))
        (status: status, tasks: _columnOf(status, kept)),
  ];
  return columns
      .where(
        (column) =>
            column.status != TaskStatus.late ||
            showsEmptyLate ||
            column.tasks.isNotEmpty,
      )
      .toList();
}

/// The columns that have these [tasks], in their order. A status without a list
/// has no column.
List<BoardColumn> columnsInOrder(Map<TaskStatus, List<Task>> tasks) {
  return [
    for (final status in TaskStatus.values)
      if (tasks[status] case final tasks?) (status: status, tasks: tasks),
  ];
}

/// The task [id] as it is in [columns], or null when it is in none.
Task? taskIn(List<BoardColumn> columns, String id) {
  return columns
      .expand((column) => column.tasks)
      .where((task) => task.id == id)
      .firstOrNull;
}

List<Task> _columnOf(TaskStatus status, List<Task> tasks) {
  return tasks.where((task) => task.status == status).toList()
    ..sort((a, b) => compareInColumn(status, a, b));
}

int _compareToDo(Task a, Task b) {
  final byRank = _rank(a).compareTo(_rank(b));
  if (byRank != 0) {
    return byRank;
  }
  final byTime = workTimeOf(a).compareTo(workTimeOf(b));
  if (byTime != 0) {
    return byTime;
  }
  final byDeadline = deadlineOf(a).compareTo(deadlineOf(b));
  return byDeadline != 0 ? byDeadline : a.position.compareTo(b.position);
}

// The extremes first and, among equals, the ones with a set hour.
int _rank(Task task) {
  final byPriority = task.priority == TaskPriority.extreme ? 0 : 2;
  return byPriority + (task.hasNoTime ? 1 : 0);
}
