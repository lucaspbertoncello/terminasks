import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// What scrolls the board and each of its columns, for who does it without the
/// mouse being over a bar.
class BoardScrolls {
  /// Scrolls the board sideways.
  final ScrollController board = ScrollController();

  final Map<TaskStatus, ScrollController> _lists = {};

  /// Scrolls the cards of the column of [status].
  ScrollController listOf(TaskStatus status) {
    return _lists.putIfAbsent(status, ScrollController.new);
  }

  /// Lets everything go.
  void dispose() {
    board.dispose();
    for (final list in _lists.values) {
      list.dispose();
    }
  }
}
