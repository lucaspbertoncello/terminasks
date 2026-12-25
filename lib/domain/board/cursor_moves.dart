import 'dart:math';

import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// The id of the task that is selected after [move], from the one that is
/// [selected] in [columns]. Null when there is no card to go to.
///
/// At the end of the way it is the same one. To the sides it stays at the same
/// height, or takes the last one of a shorter column, and goes over the empty
/// ones. With none selected, or with one that is not on the board, it starts at
/// the first card; the first and the last are then the ones of what is to do.
String? moveCursor(
  List<BoardColumn> columns,
  String? selected,
  CursorMove move,
) {
  final at = columns.indexWhere(
    (column) => column.tasks.any((task) => task.id == selected),
  );
  if (at < 0) {
    return _start(columns, move)?.id;
  }
  final tasks = columns[at].tasks;
  final row = tasks.indexWhere((task) => task.id == selected);
  final next = switch (move) {
    CursorMove.up => tasks[max(0, row - 1)],
    CursorMove.down => tasks[min(tasks.length - 1, row + 1)],
    CursorMove.left => _beside(columns.take(at).toList().reversed, row),
    CursorMove.right => _beside(columns.skip(at + 1), row),
    CursorMove.first => tasks.first,
    CursorMove.last => tasks.last,
  };
  return next?.id ?? selected;
}

Task? _start(List<BoardColumn> columns, CursorMove move) {
  final toDo = columns
      .where((column) => column.status == TaskStatus.todo)
      .expand((column) => column.tasks);
  return switch (move) {
    CursorMove.first => toDo.firstOrNull,
    CursorMove.last => toDo.lastOrNull,
    _ => columns.expand((column) => column.tasks).firstOrNull,
  };
}

/// The card at the height of [row] in the first of [columns] that has any.
Task? _beside(Iterable<BoardColumn> columns, int row) {
  final tasks = columns
      .where((column) => column.tasks.isNotEmpty)
      .firstOrNull
      ?.tasks;
  return tasks?[min(row, tasks.length - 1)];
}
