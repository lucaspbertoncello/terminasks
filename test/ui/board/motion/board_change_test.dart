import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';

import '../../../support/motion/board_pictures.dart';

BoardPicture _without(BoardPicture picture) {
  return (day: picture.day, filter: picture.filter, columns: null);
}

BoardPicture _on(Day day, {List<BoardColumn>? columns}) {
  return (day: day, filter: BoardFilter.empty, columns: columns);
}

void main() {
  final ab = pictureOf(['a', 'b']);

  for (final (name, before, after, change) in [
    ('the same cards', ab, pictureOf(['a', 'b']), nothingMoves),
    ('other words on the cards', ab, retitled(ab), nothingMoves),
    ('a card more', ab, pictureOf(['a', 'c', 'b']), moves(added: {'c'})),
    ('the first card', pictureOf([]), ab, moves(added: {'a', 'b'})),
    ('a card less', ab, pictureOf(['b']), moves(removed: {'a'})),
    (
      'one that comes and one that goes',
      ab,
      pictureOf(['b', 'c']),
      moves(added: {'c'}, removed: {'a'}),
    ),
    ('another order', ab, pictureOf(['b', 'a']), moves()),
    (
      'a card in another column',
      ab,
      pictureOf(['a'], done: ['b']),
      nothingMoves,
    ),
    (
      'a card in another column, and one more',
      ab,
      pictureOf(['a', 'c'], done: ['b']),
      moves(added: {'c'}),
    ),
    (
      'another filter',
      ab,
      pictureOf(['a'], filter: searchFilter),
      nothingMoves,
    ),
    (
      'another order inside a filter',
      pictureOf(['a', 'b'], filter: searchFilter),
      pictureOf(['b', 'a'], filter: searchFilter),
      nothingMoves,
    ),
    (
      'a card that leaves a filter',
      pictureOf(['a', 'b'], filter: searchFilter),
      pictureOf(['a'], filter: searchFilter),
      moves(removed: {'b'}),
    ),
    (
      'a card that enters a filter',
      pictureOf(['a'], filter: searchFilter),
      pictureOf(['a', 'b'], filter: searchFilter),
      moves(added: {'b'}),
    ),
    ('columns that are not there anymore', ab, _without(ab), nothingMoves),
    ('columns that arrive', _without(ab), ab, nothingMoves),
  ]) {
    test('$name on the same day', () {
      expect(boardChange(before, after), change);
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
