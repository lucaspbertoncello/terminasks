import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

/// Takes each card of [columns], which are the ones on the screen, from where
/// it is seen now to its next place, in [duration].
void slideCards(
  BuildContext context,
  List<BoardColumn> columns,
  Duration duration,
) {
  final places = MotionPlaces.maybeOf(context);
  final names = placedCards(columns).map((card) => placeOfCard(card.id));
  places?.slide({
    for (final name in names) name: ?places.shownOf(name),
  }, duration);
}
