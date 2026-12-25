import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/cursor_move.dart';
import 'package:terminasks/domain/board/cursor_moves.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/tasks/sample_task.dart';

/// The columns of [board], in which each status has the ids of its tasks.
List<BoardColumn> _columnsOf(Map<TaskStatus, List<String>> board) {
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

List<BoardColumn> _oracleColumns(Object? json) {
  final board = json as Map<String, Object?>;
  return _columnsOf({
    for (final status in TaskStatus.values)
      status: (board[status.code] as List<Object?>).cast<String>(),
  });
}

void main() {
  final file = readOracleFile('motion.json') as Map<String, Object?>;
  final cases = oracleEntries(file['cursor']);

  test('all the cases of today are here', () => expect(cases, hasLength(14)));

  for (final (index, entry) in cases.indexed) {
    test('goes where today it does from ${entry['selected']}, case $index', () {
      final columns = _oracleColumns(entry['board']);
      final selected = entry['selected'] as String?;

      expect(
        {
          for (final move in CursorMove.values)
            move.name: moveCursor(columns, selected, move),
        },
        {for (final move in CursorMove.values) move.name: entry[move.name]},
      );
    });
  }

  test('without the late column, the first and the last with nothing selected '
      'are still the ones to do', () {
    final columns = _columnsOf({
      TaskStatus.todo: ['b1', 'b2'],
      TaskStatus.doing: ['c1'],
      TaskStatus.done: [],
    });

    expect(moveCursor(columns, null, CursorMove.first), 'b1');
    expect(moveCursor(columns, null, CursorMove.last), 'b2');
  });

  test('with the ones to do out of the filter, they go nowhere', () {
    final columns = _columnsOf({
      TaskStatus.doing: ['c1'],
    });

    expect(moveCursor(columns, null, CursorMove.first), isNull);
    expect(moveCursor(columns, null, CursorMove.last), isNull);
    expect(moveCursor(columns, null, CursorMove.down), 'c1');
  });

  test('without any column there is nowhere to go', () {
    for (final move in CursorMove.values) {
      expect(moveCursor(const [], 'b1', move), isNull);
    }
  });
}
