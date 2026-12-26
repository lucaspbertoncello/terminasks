import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// What the board shows at a moment: its columns, with the cards that are still
/// leaving, what each empty one says, and what moves or hides each part.
///
/// Every card goes through `dressCard`, and what an empty column says through
/// `dressNote`, always: what they put around a part is the same before, during
/// and after a movement, so the part keeps its state.
///
/// The card of the task `placeholder` is being dragged: only a frame is in its
/// place.
///
/// A card that `isAway` is of a task that is not here anymore: the cursor does
/// not go around it.
typedef BoardScene = ({
  List<BoardColumn> columns,
  String? Function(TaskStatus status) emptyText,
  bool Function(String id) isAway,
  Widget Function(String id, Widget card) dressCard,
  Widget Function(TaskStatus status, Widget note) dressNote,
  String? placeholder,
});
