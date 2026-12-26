import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/dragged_columns.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/tasks/columns_of.dart';
import '../../support/tasks/sample_task.dart';

final Map<TaskStatus, List<String>> _board = {
  TaskStatus.todo: ['a', 'b', 'c'],
  TaskStatus.doing: ['d'],
  TaskStatus.done: [],
};

/// The ids of each column with `b` dragged to [place] of [over].
Map<TaskStatus, List<String>> _dragged(
  TaskStatus over,
  int place, {
  bool showsEmptyLate = false,
}) {
  final columns = draggedColumns(
    columnsOf(_board),
    sampleTask(id: 'b'),
    over: over,
    place: place,
    showsEmptyLate: showsEmptyLate,
  );
  return {
    for (final (:status, :tasks) in columns)
      status: [for (final task in tasks) task.id],
  };
}

void main() {
  for (final (place, order) in [
    (0, ['b', 'a', 'c']),
    (1, ['a', 'b', 'c']),
    (2, ['a', 'c', 'b']),
    (9, ['a', 'c', 'b']),
  ]) {
    test('at the place $place of its column the order is $order', () {
      expect(_dragged(TaskStatus.todo, place), {
        ..._board,
        TaskStatus.todo: order,
      });
    });
  }

  test('it leaves its column for another one, also for an empty one', () {
    expect(_dragged(TaskStatus.doing, 1), {
      TaskStatus.todo: ['a', 'c'],
      TaskStatus.doing: ['d', 'b'],
      TaskStatus.done: <String>[],
    });
    expect(_dragged(TaskStatus.done, 0)[TaskStatus.done], ['b']);
  });

  test('the column of the late ones comes first, only when asked for or when '
      'it is there', () {
    expect(_dragged(TaskStatus.todo, 1), isNot(contains(TaskStatus.late)));
    final empty = _dragged(TaskStatus.todo, 1, showsEmptyLate: true);
    expect(empty.keys.first, TaskStatus.late);
    expect(empty[TaskStatus.late], isEmpty);
    expect(_dragged(TaskStatus.late, 0)[TaskStatus.late], ['b']);
  });
}
