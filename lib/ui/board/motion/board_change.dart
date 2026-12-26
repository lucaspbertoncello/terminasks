import 'package:flutter/foundation.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

/// What moves when the board goes from one picture to another.
sealed class BoardChange {
  /// Creates a change.
  const BoardChange();
}

/// Everything takes its place at once.
final class NothingMoves extends BoardChange {
  /// Creates the change without a movement.
  const NothingMoves();
}

/// Another day opened.
final class AnotherDay extends BoardChange {
  /// Creates the change of day.
  const AnotherDay({required this.isLater, required this.isAnotherWeek});

  /// Whether the new day comes after the old one.
  final bool isLater;

  /// Whether the new day is of another week.
  final bool isAnotherWeek;
}

/// Cards come in, go away and fly to another column or to another day, and the
/// others slide to their new places.
final class CardsMove extends BoardChange {
  /// Creates the movement of the cards. Without any that comes, goes or flies,
  /// only their order is new.
  const CardsMove({
    this.added = const {},
    this.removed = const {},
    this.crossing = const {},
    this.departed = const {},
  });

  /// The ids of the tasks that were not on the board.
  final Set<String> added;

  /// The ids of the tasks that are not on the board anymore, without the ones
  /// that [departed].
  final Set<String> removed;

  /// The ids of the tasks on a trip that are now in another column. Their
  /// cards fly there.
  final Set<String> crossing;

  /// The ids of the tasks on a trip to another day, which are not on the board
  /// anymore. Their cards fly to that day.
  final Set<String> departed;
}

/// A card and the column it is in.
typedef PlacedCard = ({TaskStatus status, String id});

/// The cards of [columns], one column after the other, from the top.
List<PlacedCard> placedCards(List<BoardColumn>? columns) {
  return [
    for (final (:status, :tasks) in columns ?? const <BoardColumn>[])
      for (final task in tasks) (status: status, id: task.id),
  ];
}

/// Whether every card and every column of [before] is in the same place in
/// [after].
bool hasSamePlaces(BoardPicture before, BoardPicture after) {
  return after.filter == before.filter &&
      listEquals(placedCards(after.columns), placedCards(before.columns));
}

/// What moves from [before] to [after], with the [trips] under way.
///
/// As in today's app, a card that changes its column without a trip takes its
/// place at once, and so does what an edit changes while a filter is on. What
/// was dropped among cards in the order of their hours goes to its own place.
BoardChange boardChange(
  BoardPicture before,
  BoardPicture after, {
  Map<String, TaskTrip> trips = const {},
}) {
  if (after.day != before.day) {
    return AnotherDay(
      isLater: after.day.isAfter(before.day),
      isAnotherWeek: after.day.weekStart != before.day.weekStart,
    );
  }
  if (before.columns == null ||
      after.columns == null ||
      after.filter != before.filter) {
    return const NothingMoves();
  }
  final cardsBefore = placedCards(before.columns);
  final cardsAfter = placedCards(after.columns);
  final idsBefore = {for (final card in cardsBefore) card.id};
  final idsAfter = {for (final card in cardsAfter) card.id};
  final added = idsAfter.difference(idsBefore);
  final gone = idsBefore.difference(idsAfter);
  final departed = _departed(gone, trips, after.day);
  final crossing = _crossing(cardsBefore, cardsAfter, trips);
  if (added.isNotEmpty || gone.isNotEmpty || crossing.isNotEmpty) {
    return CardsMove(
      added: added,
      removed: gone.difference(departed),
      crossing: crossing,
      departed: departed,
    );
  }
  final isOnlyAnotherOrder =
      setEquals(cardsBefore.toSet(), cardsAfter.toSet()) &&
      !listEquals(cardsBefore, cardsAfter);
  return isOnlyAnotherOrder && (!after.filter.isActive || trips.isNotEmpty)
      ? const CardsMove()
      : const NothingMoves();
}

/// The tasks that are [gone] on a trip to a day that is not the [openDay].
Set<String> _departed(
  Set<String> gone,
  Map<String, TaskTrip> trips,
  Day openDay,
) {
  return {
    for (final id in gone)
      if (trips[id]?.after.day case final day? when day != openDay) id,
  };
}

/// The tasks of [trips] that are in one column in [before] and in another one
/// in [after]. Two actions in a row may show first the column of the first one,
/// when the trip already is the one of the second.
Set<String> _crossing(
  List<PlacedCard> before,
  List<PlacedCard> after,
  Map<String, TaskTrip> trips,
) {
  final columns = {for (final (:status, :id) in before) id: status};
  return {
    for (final (:status, :id) in after)
      if (trips.containsKey(id) && (columns[id] ?? status) != status) id,
  };
}
