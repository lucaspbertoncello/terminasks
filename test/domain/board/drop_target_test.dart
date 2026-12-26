import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/drop_target.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/oracle/oracle_file.dart';
import '../../support/tasks/sample_task.dart';
import '../../support/tasks/standing_tasks.dart';

// Where the lists start in the measured window, and the room between two cards.
const double _listTop = 264;
const double _gap = 10;

const List<ColumnSpan> _columns = [
  (status: TaskStatus.late, left: 16, right: 476),
  (status: TaskStatus.todo, left: 492, right: 952),
  (status: TaskStatus.doing, left: 968, right: 1428),
  (status: TaskStatus.done, left: 1444, right: 1904),
];

double _number(Object? value) => (value as num).toDouble();

void main() {
  final file = readOracleFile('motion.json') as Map<String, Object?>;

  test('the column is the one of today, wherever the mouse is', () {
    final cases = oracleEntries(file['dropColumn']);
    expect(cases, hasLength(21));
    for (final measured in cases) {
      final x = _number(measured['x']);
      expect(
        dropColumn(x, _columns)?.code,
        measured['column'],
        reason: 'at $x',
      );
    }
  });

  test('without columns there is none', () {
    expect(dropColumn(500, const []), isNull);
  });

  test('the place is the one of today, for each card, scroll and height of the '
      'mouse', () {
    final cases = oracleEntries(file['dropPlace']);
    expect(cases, hasLength(88));
    for (final measured in cases) {
      final heights = (measured['heights'] as List<Object?>).map(_number);
      final place = dropPlace(
        _number(measured['centerY']),
        heights: heights.toList(),
        origin: measured['origin'] as int?,
        top: _listTop - _number(measured['scrolled']),
        gap: _gap,
      );
      expect(place, measured['index'], reason: '$measured');
    }
  });

  test('only the column of the late ones refuses tasks: the ones without a '
      'delay', () {
    final delayed = lateTask.copyWith(status: TaskStatus.todo);
    for (final column in TaskStatus.values) {
      final isLate = column == TaskStatus.late;
      expect(takesTask(column, sampleTask()), !isLate);
      expect(takesTask(column, delayed), isTrue);
      expect(takesTask(column, lateTask), isTrue);
    }
  });

  test('in an empty column the place is the first', () {
    expect(
      dropPlace(900, heights: const [], origin: null, top: 264, gap: 10),
      0,
    );
  });
}
