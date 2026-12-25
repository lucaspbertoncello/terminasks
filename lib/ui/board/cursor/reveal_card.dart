import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Scrolls the column of [card], and then the board, until all of it is seen,
/// and not more than that. It takes [duration] to get there.
///
/// Of a card that is longer than its column, the start is what is seen. One
/// that is on its way to another place is shown there.
Future<void> revealCard(BuildContext card, {required Duration duration}) async {
  final curve = TerminalTheme.of(card).motion.follow;
  final arrivals = <Future<void>>[];
  final target = _placeOf(card).findRenderObject();
  BuildContext inside = card;
  while (target != null) {
    final area = Scrollable.maybeOf(inside);
    final seen = RenderAbstractViewport.maybeOf(inside.findRenderObject());
    if (area == null || seen == null) {
      break;
    }
    final position = area.position;
    final place = _nearest(position.pixels, seen, target);
    // Also when it is already there: something may still be scrolling it.
    if (duration == Duration.zero) {
      position.jumpTo(place);
    } else {
      arrivals.add(position.animateTo(place, duration: duration, curve: curve));
    }
    inside = area.context;
  }
  await Future.wait(arrivals);
}

/// The place of [card], which the layout knows: a movement only draws the card
/// away from it.
BuildContext _placeOf(BuildContext card) {
  var place = card;
  if (card.widget is! MotionPlace) {
    card.visitAncestorElements((above) {
      final isPlace = above.widget is MotionPlace;
      if (isPlace) {
        place = above;
      }
      // The column has a place too, outside of what scrolls.
      return !isPlace && above.widget is! Scrollable;
    });
  }
  return place;
}

/// The least scroll from [pixels] that shows [target] whole in [seen].
double _nearest(
  double pixels,
  RenderAbstractViewport seen,
  RenderObject target,
) {
  final atStart = seen.getOffsetToReveal(target, 0).offset;
  final atEnd = seen.getOffsetToReveal(target, 1).offset;
  return pixels
      .clamp(atEnd, double.infinity)
      .clamp(double.negativeInfinity, atStart);
}
