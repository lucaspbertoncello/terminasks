import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/held_cards.dart';

import '../../../support/tasks/columns_of.dart';

const TaskStatus _todo = TaskStatus.todo;
const TaskStatus _late = TaskStatus.late;

/// The ids of each column of [columns], from the top.
Map<TaskStatus, List<String>> _idsOf(List<BoardColumn> columns) {
  return {
    for (final (:status, :tasks) in columns)
      status: [for (final task in tasks) task.id],
  };
}

/// What is shown once [leaving] go away from [before], which leaves [after].
Map<TaskStatus, List<String>> _shown(
  Map<TaskStatus, List<String>> before,
  Set<String> leaving,
  Map<TaskStatus, List<String>> after,
) {
  final held = heldCards(columnsOf(before), leaving);
  return _idsOf(columnsWithHeld(columnsOf(after), held.values));
}

void main() {
  test('a card is held with its task, its column and what is over it, the '
      'nearest first', () {
    final columns = columnsOf({
      _late: ['z'],
      _todo: ['a', 'b', 'c', 'd'],
    });

    final held = heldCards(columns, {'c'});

    expect(held.keys, ['c']);
    expect(held['c']?.task, columns.last.tasks[2]);
    expect(held['c']?.status, _todo);
    expect(held['c']?.above, ['b', 'a']);
  });

  for (final (name, before, leaving, after, shown) in [
    ('stays below its neighbor', 'abc', {'b'}, 'ac', 'abc'),
    ('stays on top', 'abc', {'a'}, 'bc', 'abc'),
    ('stays at the end', 'abc', {'c'}, 'ab', 'abc'),
    ('stays alone', 'a', {'a'}, '', 'a'),
    ('goes along with its neighbor', 'abcd', {'b'}, 'cad', 'cabd'),
    ('stays below its neighbor when one comes', 'abc', {'b'}, 'anc', 'abnc'),
    ('two together keep their order', 'abcd', {'b', 'c'}, 'ad', 'abcd'),
    ('two on top keep their order', 'abc', {'a', 'b'}, 'c', 'abc'),
    ('two apart keep their places', 'abcd', {'b', 'd'}, 'ac', 'abcd'),
  ]) {
    test('what leaves $name', () {
      expect(
        _shown({_todo: before.split('')}, leaving, {_todo: after.split('')}),
        {_todo: shown.split('')},
      );
    });
  }

  test('without its nearest neighbor, it stays below the next one', () {
    final held = heldCards(
      columnsOf({
        _todo: ['a', 'b', 'c'],
      }),
      {'c'},
    );
    final after = columnsOf({
      _todo: ['a', 'd'],
    });

    expect(_idsOf(columnsWithHeld(after, held.values)), {
      _todo: ['a', 'c', 'd'],
    });
  });

  test('one that leaves after another keeps its place below it', () {
    final first = heldCards(
      columnsOf({
        _todo: ['a', 'b', 'c'],
      }),
      {'b'},
    );
    final after = columnsWithHeld(
      columnsOf({
        _todo: ['a', 'c'],
      }),
      first.values,
    );
    final held = {
      ...first,
      ...heldCards(after, {'c'}),
    };

    expect(
      _idsOf(
        columnsWithHeld(
          columnsOf({
            _todo: ['a'],
          }),
          held.values,
        ),
      ),
      {
        _todo: ['a', 'b', 'c'],
      },
    );
  });

  test(
    'a column that is gone comes back, in its place, for what leaves it',
    () {
      expect(
        _shown(
          {
            _late: ['z'],
            _todo: ['a'],
          },
          {'z'},
          {
            _todo: ['a'],
          },
        ),
        {
          _late: ['z'],
          _todo: ['a'],
        },
      );
      expect(
        columnsWithHeld(
          columnsOf({_todo: []}),
          heldCards(
            columnsOf({
              _late: ['z'],
            }),
            {'z'},
          ).values,
        ).first.status,
        _late,
      );
    },
  );
}
