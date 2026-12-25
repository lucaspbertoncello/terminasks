import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_board.dart';
import '../../support/tasks/sample_task.dart';

List<BoardColumn> _columns(
  Iterable<Task> tasks, {
  BoardFilter filter = BoardFilter.empty,
  Set<String> alwaysKept = const {},
  bool showsEmptyLate = false,
}) {
  return boardColumns(
    tasks,
    filter,
    categoryIds: const {},
    alwaysKept: alwaysKept,
    showsEmptyLate: showsEmptyLate,
  );
}

/// Asserts that [above] comes before [below] in the column of [status].
void _expectAbove(TaskStatus status, Task above, Task below) {
  expect(compareInColumn(status, above, below), isNegative);
  expect(compareInColumn(status, below, above), isPositive);
}

void main() {
  for (final (index, entry) in oracleBoardCases('columns').indexed) {
    test('column $index: ${entry['status']}', () {
      final columns = boardColumns(
        oracleBoardTasks(),
        BoardFilter.empty,
        categoryIds: oracleBoardCategoryIds(),
      );
      final column = columns.singleWhere(
        (column) => column.status.code == entry['status'],
      );

      expect(column.tasks.map((task) => task.id), entry['ids']);
    });
  }

  group('a tie of the hour in the column to do', () {
    final first = sampleTask(id: 'a').copyWith(position: 1);
    final second = sampleTask(id: 'b').copyWith(position: 1);

    test('goes to the deadline of the earlier day', () {
      final yesterday = second.copyWith(
        dueDay: Day(2026, 12, 23),
        endTime: ClockTime(18, 0),
        position: 5,
      );

      _expectAbove(TaskStatus.todo, yesterday, first);
    });

    test('goes to the earlier end on the same day', () {
      final longer = first.copyWith(endTime: ClockTime(11, 0), position: 0);

      _expectAbove(TaskStatus.todo, second, longer);
    });

    test('goes to the lower position on the same deadline', () {
      _expectAbove(TaskStatus.todo, second.copyWith(position: 0), first);
    });

    test('goes to the lower id when all the rest is the same', () {
      _expectAbove(TaskStatus.todo, first, second);
    });
  });

  test('a task with no start is ordered by its end', () {
    final block = sampleTask(id: 'a');
    final deadline = sampleTask(id: 'b')
        .copyWith(startTime: () => null, endTime: ClockTime(8, 0));

    _expectAbove(TaskStatus.todo, deadline, block);
  });

  test('an extreme with no set hour comes before an earlier common one', () {
    final common = sampleTask(id: 'a')
        .copyWith(startTime: () => ClockTime(7, 0), endTime: ClockTime(8, 0));
    final extreme = sampleTask(id: 'b').copyWith(
      priority: TaskPriority.extreme,
      hasNoTime: true,
      startTime: () => ClockTime(8, 0),
      endTime: ClockTime(23, 59),
    );

    _expectAbove(TaskStatus.todo, extreme, common);
  });

  test('the column under way follows the position, and then the id', () {
    final first = sampleTask(id: 'a').copyWith(endTime: ClockTime(18, 0));
    final second = sampleTask(id: 'b');

    _expectAbove(TaskStatus.doing, first, second);
    _expectAbove(TaskStatus.doing, second.copyWith(position: -1), first);
  });

  test('the late column hides when empty, and the other three stay', () {
    final columns = _columns(const []);

    expect(columns.map((column) => column.status), [
      TaskStatus.todo,
      TaskStatus.doing,
      TaskStatus.done,
    ]);
    expect(columns.expand((column) => column.tasks), isEmpty);
  });

  test('the empty late column comes back when asked for', () {
    final columns = _columns(const [], showsEmptyLate: true);

    expect(columns.map((column) => column.status), TaskStatus.values);
  });

  test('a late column that the filter empties hides', () {
    final late = sampleTask().copyWith(status: TaskStatus.late);

    final columns = _columns([
      late,
    ], filter: BoardFilter.empty.withText('nada disso'));

    expect(columns.map((column) => column.status), [
      TaskStatus.todo,
      TaskStatus.doing,
      TaskStatus.done,
    ]);
  });

  test('a status out of the filter has no column, even the empty late', () {
    final columns = _columns(
      [sampleTask()],
      filter: BoardFilter.empty.toggled(FilterFacet.status, 'doing'),
      showsEmptyLate: true,
    );

    expect(columns.map((column) => column.status), [TaskStatus.doing]);
    expect(columns.single.tasks, isEmpty);
  });

  group('with the categories there are', () {
    final home = sampleTask(id: 'a').copyWith(categoryId: () => 'c1');
    final loose = sampleTask(id: 'b');

    Iterable<Task> keptBy(String code) {
      return boardColumns(
        [home, loose],
        BoardFilter.empty.toggled(FilterFacet.category, code),
        categoryIds: const {'c1'},
      ).expand((column) => column.tasks);
    }

    test('the filter of a category keeps only its tasks', () {
      expect(keptBy('c1'), [home]);
    });

    test('the filter of no category keeps only the tasks without one', () {
      expect(keptBy(noCategoryCode), [loose]);
    });
  });

  test('a task to keep always is shown whatever the filter says, unless it has '
      'no column', () {
    final other = sampleTask(id: 't2').copyWith(title: 'Lavar a louça');
    final done = other.copyWith(status: TaskStatus.done);
    final words = BoardFilter.empty.withText('plantas');

    for (final (task, filter, kept) in [
      (other, words, [other]),
      (done, words, [done]),
      (done, words.toggled(FilterFacet.status, 'todo'), isEmpty),
    ]) {
      final columns = _columns([task], filter: filter, alwaysKept: {'t2'});

      expect(columns.expand((column) => column.tasks), kept);
    }
  });

  test('only the tasks that the filter keeps are in the columns', () {
    final kept = sampleTask();
    final other = sampleTask(id: 't2').copyWith(title: 'Lavar a louça');

    final columns = _columns([
      kept,
      other,
    ], filter: BoardFilter.empty.withText('plantas'));

    expect(columns.expand((column) => column.tasks), [kept]);
  });
}
