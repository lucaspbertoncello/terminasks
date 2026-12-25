import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/shared/motion/least_move.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

/// Where the selected card is at rest.
///
/// The [slot] is in the content of its column, from the top of its first card:
/// scrolling moves the [contentTop], and only the layout moves the [slot]. Both
/// are measured in the cursor, whose [room] is what is seen of the board.
typedef CursorRest = ({String id, Rect slot, double contentTop, Size room});

// How much of the card may be out of what is seen of its column.
const double _mayBeCut = 6;

/// Where the card of the task [id] of [columns] is for the [cursor], which sees
/// [room] of the board. Null when it has to be without a cursor.
CursorRest? findCursorRest({
  required String? id,
  required List<BoardColumn> columns,
  required MotionPlacesState? places,
  required RenderObject? cursor,
  required Size room,
}) {
  final column = columns
      .where((column) => column.tasks.any((task) => task.id == id))
      .firstOrNull;
  if (id == null || column == null || cursor is! RenderBox) {
    return null;
  }
  final card = places?.slotOf(placeOfCard(id));
  final first = places?.slotOf(placeOfCard(column.tasks.first.id));
  final list = places?.slotOf(placeOfList(column.status));
  if (card == null || first == null || list == null || _isCut(card, list)) {
    return null;
  }
  final origin = cursor.localToGlobal(Offset.zero);
  return (
    id: id,
    slot: card.shift(Offset(-origin.dx, -first.top)),
    contentTop: first.top - origin.dy,
    room: room,
  );
}

/// Whether the cursor has to move from [before] to [now]: to another card, or
/// to where the layout took the same one.
bool isElsewhere(CursorRest before, CursorRest now) {
  final (a, b) = (before.slot, now.slot);
  return before.id != now.id ||
      (a.topLeft - b.topLeft).distance >= leastMove ||
      (a.bottomRight - b.bottomRight).distance >= leastMove;
}

bool _isCut(Rect card, Rect list) {
  const most = _mayBeCut + precisionErrorTolerance;
  return list.top - card.top > most || card.bottom - list.bottom > most;
}
