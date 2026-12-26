import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

import '../../../support/motion/board_pictures.dart';
import '../../../support/tasks/sample_task.dart';

/// The task [id] on its way to the last column of [day], which is the one of
/// the pictures when it is not given.
Map<String, TaskTrip> _tripOf(String id, {Day? day}) {
  return {
    id: (
      number: 1,
      before: sampleTask(id: id),
      after: sampleTask(id: id)
          .copyWith(day: day ?? thursday, status: TaskStatus.done),
    ),
  };
}

void main() {
  final ab = pictureOf(['a', 'b']);
  final aOnly = pictureOf(['a'], done: ['b']);
  for (final (name, before, after, trip, change) in [
    ('that is in its new column', ab, aOnly, 'b', moves(crossing: {'b'})),
    (
      'that is in its new column, inside a filter',
      pictureOf(['a', 'b'], filter: searchFilter),
      pictureOf(['a'], done: ['b'], filter: searchFilter),
      'b',
      moves(crossing: {'b'}),
    ),
    (
      'that is in its new column, and one more',
      ab,
      pictureOf(['a', 'c'], done: ['b']),
      'b',
      moves(added: {'c'}, crossing: {'b'}),
    ),
    ('that is on its way back', aOnly, ab, 'b', moves(crossing: {'b'})),
    (
      'that has another place in its column, inside a filter',
      pictureOf(['a', 'b'], filter: searchFilter),
      pictureOf(['b', 'a'], filter: searchFilter),
      'b',
      moves(),
    ),
    ('that did not leave yet', ab, retitled(ab), 'b', nothingMoves),
    ('that was already there', aOnly, retitled(aOnly), 'b', nothingMoves),
    ('that is gone', ab, pictureOf(['a']), 'b', moves(removed: {'b'})),
    ('that comes to the board', pictureOf(['a']), ab, 'b', moves(added: {'b'})),
    ('beside one that an edit moved', ab, aOnly, 'a', nothingMoves),
    (
      'that is in its new column under another filter',
      ab,
      pictureOf(['a'], done: ['b'], filter: searchFilter),
      'b',
      nothingMoves,
    ),
  ]) {
    test('a card on a trip $name', () {
      expect(boardChange(before, after, trips: _tripOf(trip)), change);
    });
  }

  for (final (name, before, after, change) in [
    ('that is gone', ab, pictureOf(['a']), moves(departed: {'b'})),
    (
      'that is gone with another one',
      ab,
      pictureOf([]),
      moves(removed: {'a'}, departed: {'b'}),
    ),
    ('that is still here', ab, retitled(ab), nothingMoves),
    (
      'that was not here',
      pictureOf(['a']),
      pictureOf([]),
      moves(removed: {'a'}),
    ),
  ]) {
    test('a card on a trip to another day $name', () {
      final trips = _tripOf('b', day: Day(2026, 12, 26));

      expect(boardChange(before, after, trips: trips), change);
    });
  }
}
