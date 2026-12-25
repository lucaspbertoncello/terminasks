import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

import '../../../support/tasks/columns_of.dart';
import '../../../support/tasks/sample_task.dart';

final Day _thursday = Day(2026, 12, 24);
final BoardFilter _search = BoardFilter.empty.withText('plantas');

/// A picture of 24/12/2026 with [toDo] in the first column and [done] in the
/// last one.
BoardPicture _picture(
  List<String> toDo, {
  List<String> done = const [],
  BoardFilter? filter,
}) {
  return (
    day: _thursday,
    filter: filter ?? BoardFilter.empty,
    columns: columnsOf({TaskStatus.todo: toDo, TaskStatus.done: done}),
  );
}

BoardPicture _without(BoardPicture picture) {
  return (day: picture.day, filter: picture.filter, columns: null);
}

BoardPicture _on(Day day, {List<BoardColumn>? columns}) {
  return (day: day, filter: BoardFilter.empty, columns: columns);
}

/// [picture] with another title in every task.
BoardPicture _retitled(BoardPicture picture) {
  return (
    day: picture.day,
    filter: picture.filter,
    columns: [
      for (final (:status, :tasks) in picture.columns!)
        (
          status: status,
          tasks: [for (final task in tasks) task.copyWith(title: 'Outro')],
        ),
    ],
  );
}

Matcher _moves({
  Set<String> added = const {},
  Set<String> removed = const {},
  Set<String> crossing = const {},
}) {
  return isA<CardsMove>()
      .having((change) => change.added, 'added', added)
      .having((change) => change.removed, 'removed', removed)
      .having((change) => change.crossing, 'crossing', crossing);
}

/// The task [id] on its way to the last column.
Map<String, TaskTrip> _tripOf(String id) {
  return {
    id: (
      number: 1,
      after: sampleTask(id: id).copyWith(status: TaskStatus.done),
    ),
  };
}

final Matcher _nothing = isA<NothingMoves>();

void main() {
  final ab = _picture(['a', 'b']);

  for (final (name, before, after, change) in [
    ('the same cards', ab, _picture(['a', 'b']), _nothing),
    ('other words on the cards', ab, _retitled(ab), _nothing),
    ('a card more', ab, _picture(['a', 'c', 'b']), _moves(added: {'c'})),
    ('the first card', _picture([]), ab, _moves(added: {'a', 'b'})),
    ('a card less', ab, _picture(['b']), _moves(removed: {'a'})),
    (
      'one that comes and one that goes',
      ab,
      _picture(['b', 'c']),
      _moves(added: {'c'}, removed: {'a'}),
    ),
    ('another order', ab, _picture(['b', 'a']), _moves()),
    ('a card in another column', ab, _picture(['a'], done: ['b']), _nothing),
    (
      'a card in another column, and one more',
      ab,
      _picture(['a', 'c'], done: ['b']),
      _moves(added: {'c'}),
    ),
    ('another filter', ab, _picture(['a'], filter: _search), _nothing),
    (
      'another order inside a filter',
      _picture(['a', 'b'], filter: _search),
      _picture(['b', 'a'], filter: _search),
      _nothing,
    ),
    (
      'a card that leaves a filter',
      _picture(['a', 'b'], filter: _search),
      _picture(['a'], filter: _search),
      _moves(removed: {'b'}),
    ),
    (
      'a card that enters a filter',
      _picture(['a'], filter: _search),
      _picture(['a', 'b'], filter: _search),
      _moves(added: {'b'}),
    ),
    ('columns that are not there anymore', ab, _without(ab), _nothing),
    ('columns that arrive', _without(ab), ab, _nothing),
  ]) {
    test('$name on the same day', () {
      expect(boardChange(before, after), change);
    });
  }

  final aOnly = _picture(['a'], done: ['b']);
  for (final (name, before, after, trip, change) in [
    ('that is in its new column', ab, aOnly, 'b', _moves(crossing: {'b'})),
    (
      'that is in its new column, inside a filter',
      _picture(['a', 'b'], filter: _search),
      _picture(['a'], done: ['b'], filter: _search),
      'b',
      _moves(crossing: {'b'}),
    ),
    (
      'that is in its new column, and one more',
      ab,
      _picture(['a', 'c'], done: ['b']),
      'b',
      _moves(added: {'c'}, crossing: {'b'}),
    ),
    ('that is on its way back', aOnly, ab, 'b', _moves(crossing: {'b'})),
    ('that did not leave yet', ab, _retitled(ab), 'b', _nothing),
    ('that was already there', aOnly, _retitled(aOnly), 'b', _nothing),
    ('that is gone', ab, _picture(['a']), 'b', _moves(removed: {'b'})),
    ('that comes to the board', _picture(['a']), ab, 'b', _moves(added: {'b'})),
    ('beside one that an edit moved', ab, aOnly, 'a', _nothing),
    (
      'that is in its new column under another filter',
      ab,
      _picture(['a'], done: ['b'], filter: _search),
      'b',
      _nothing,
    ),
  ]) {
    test('a card on a trip $name', () {
      expect(boardChange(before, after, trips: _tripOf(trip)), change);
    });
  }

  for (final (day, isLater, isAnotherWeek) in [
    (Day(2026, 12, 25), true, false),
    (Day(2026, 12, 21), false, false),
    (Day(2026, 12, 28), true, true),
    (Day(2026, 12, 20), false, true),
  ]) {
    final another = isA<AnotherDay>()
        .having((change) => change.isLater, 'isLater', isLater)
        .having((change) => change.isAnotherWeek, 'week', isAnotherWeek);
    test('from 2026-12-24 to $day it is another day, also with no columns', () {
      expect(boardChange(ab, _on(day, columns: ab.columns)), another);
      expect(boardChange(ab, _on(day)), another);
      expect(boardChange(_without(ab), _on(day)), another);
    });
  }
}
