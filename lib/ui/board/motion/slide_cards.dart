import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/board_columns.dart';
import 'package:terminasks/ui/board/columns/place_names.dart';
import 'package:terminasks/ui/board/motion/board_change.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

/// Takes each card of [columns], in [duration], from where it is seen now to the
/// place that the next layout gives it.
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
