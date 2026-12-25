import 'package:flutter/foundation.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';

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

/// Cards come in and go away, and the others slide to their new places.
final class CardsMove extends BoardChange {
  /// Creates the movement of the cards. Without any that comes or goes, only
  /// their order is new.
  const CardsMove({this.added = const {}, this.removed = const {}});

  /// The ids of the tasks that were not on the board.
  final Set<String> added;

  /// The ids of the tasks that are not on the board anymore.
  final Set<String> removed;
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

/// What moves from [before] to [after].
///
/// As in today's app, a card that only changes its column takes its place at
/// once, and so does what an edit changes while a filter is on.
BoardChange boardChange(BoardPicture before, BoardPicture after) {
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
  final removed = idsBefore.difference(idsAfter);
  if (added.isNotEmpty || removed.isNotEmpty) {
    return CardsMove(added: added, removed: removed);
  }
  final isOnlyAnotherOrder =
      setEquals(cardsBefore.toSet(), cardsAfter.toSet()) &&
      !listEquals(cardsBefore, cardsAfter);
  return isOnlyAnotherOrder && !after.filter.isActive
      ? const CardsMove()
      : const NothingMoves();
}
