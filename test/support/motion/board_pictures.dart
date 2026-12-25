import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/board/motion/board_picture.dart';

import '../tasks/columns_of.dart';

/// The day of the pictures.
final Day thursday = Day(2026, 12, 24);

/// A filter that is on.
final BoardFilter searchFilter = BoardFilter.empty.withText('plantas');

/// A picture of 24/12/2026 with [toDo] in the first column and [done] in the
/// last one.
BoardPicture pictureOf(
  List<String> toDo, {
  List<String> done = const [],
  BoardFilter? filter,
}) {
  return (
    day: thursday,
    filter: filter ?? BoardFilter.empty,
    columns: columnsOf({TaskStatus.todo: toDo, TaskStatus.done: done}),
  );
}

/// [picture] with another title in every task.
BoardPicture retitled(BoardPicture picture) {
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

/// The movement of these cards, by the ids of their tasks, and of no other.
Matcher moves({
  Set<String> added = const {},
  Set<String> removed = const {},
  Set<String> crossing = const {},
  Set<String> departed = const {},
}) {
  return isA<CardsMove>()
      .having((change) => change.added, 'added', added)
      .having((change) => change.removed, 'removed', removed)
      .having((change) => change.crossing, 'crossing', crossing)
      .having((change) => change.departed, 'departed', departed);
}

/// No movement at all.
final Matcher nothingMoves = isA<NothingMoves>();
