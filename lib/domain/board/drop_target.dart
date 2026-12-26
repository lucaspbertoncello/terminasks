import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// Where the column of [status] starts and ends, sideways.
typedef ColumnSpan = ({TaskStatus status, double left, double right});

// How far from a column the mouse still points at it.
const double _reach = 80;

/// The column of [columns] nearest to [x], or null when every one is too far.
/// Halfway between two of them, it is the one on the left.
TaskStatus? dropColumn(double x, List<ColumnSpan> columns) {
  TaskStatus? nearest;
  var least = _reach;
  for (final (:status, :left, :right) in columns) {
    final distance = switch (x) {
      _ when x < left => left - x,
      _ when x > right => x - right,
      _ => 0.0,
    };
    if (distance < least) {
      nearest = status;
      least = distance;
    }
  }
  return nearest;
}

/// Whether [task] may go to [column]: the one of the late ones only takes what
/// has a delay.
bool takesTask(TaskStatus column, Task task) {
  return column != TaskStatus.late ||
      task.status == TaskStatus.late ||
      task.lateFromDay != null;
}

/// The place in a column that a card with its middle at [centerY] asks for:
/// how many of the others are above it.
///
/// The cards of the column have these [heights], from [top] down, with [gap]
/// between them. The one at [origin] is the dragged one: the others close the
/// room it takes.
int dropPlace(
  double centerY, {
  required List<double> heights,
  required int? origin,
  required double top,
  required double gap,
}) {
  var place = 0;
  var cardTop = top;
  for (final (index, height) in heights.indexed) {
    if (index == origin) {
      continue;
    }
    if (centerY < cardTop + height / 2) {
      break;
    }
    place++;
    cardTop += height + gap;
  }
  return place;
}
