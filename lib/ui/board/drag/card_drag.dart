import 'dart:ui';

import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// The card of [task] on its way by the hand of the person: where it was taken
/// [from], in the window, the point of it that the mouse grabbed, and whether
/// it is narrow, as its column was.
///
/// It would now go to the column [over], at [place] among the others there. It
/// is falling since it was let go, until it gets to that place.
typedef CardDrag = ({
  Task task,
  Rect from,
  Offset grab,
  bool isNarrow,
  TaskStatus over,
  int place,
  bool isFalling,
});
