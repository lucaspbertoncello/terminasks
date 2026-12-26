import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/board/drop_target.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/columns/card_list.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/drag/card_drag.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Finds what is under a dragged card among [columns], as [places] tells where
/// they are.
class DragAim {
  /// Creates it for the screen of [metrics].
  const DragAim({
    required this.columns,
    required this.places,
    required this.metrics,
  });

  /// What the board shows, with the dragged card where it would go.
  final List<BoardColumn> columns;

  /// Where everything is.
  final MotionPlacesState places;

  /// The measures of the screen.
  final TerminalMetrics metrics;

  /// The task [id] and its place in its column, or null when it has no card.
  ({Task task, int place})? cardOf(String id) {
    for (final (status: _, :tasks) in columns) {
      for (final (place, task) in tasks.indexed) {
        if (task.id == id) {
          return (task: task, place: place);
        }
      }
    }
    return null;
  }

  /// The column that the mouse at [pointer] points at.
  TaskStatus? columnAt(Offset pointer) {
    return dropColumn(pointer.dx, [
      for (final (:status, tasks: _) in columns)
        if (places.slotOf(placeOfColumn(status)) case final slot?)
          (status: status, left: slot.left, right: slot.right),
    ]);
  }

  /// The column and the place that [drag] asks for with the mouse at [pointer].
  /// Null when it stays with the ones it has: nothing is near, or the column
  /// does not take it.
  ({TaskStatus column, int place})? targetOf(CardDrag drag, Offset pointer) {
    final column = columnAt(pointer);
    if (column == null || !takesTask(column, drag.task)) {
      return null;
    }
    final tasks = columns.firstWhere((each) => each.status == column).tasks;
    final origin = tasks.indexWhere((task) => task.id == drag.task.id);
    final top = tasks.isEmpty
        ? null
        : places.slotOf(placeOfCard(tasks.first.id))?.top;
    final place = top == null
        ? 0
        : dropPlace(
            pointer.dy - drag.grab.dy + drag.from.height / 2,
            heights: [
              for (final task in tasks)
                places.sizeOf(placeOfCard(task.id))?.height ?? 0,
            ],
            origin: origin < 0 ? null : origin,
            top: top,
            gap: metrics.snap(CardList.gap),
          );
    return (column: column, place: place);
  }
}
