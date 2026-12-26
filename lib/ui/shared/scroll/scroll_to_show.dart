import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
import 'package:terminasks/ui/shared/scroll/whole_pixel_physics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Scrolls what [shown] is in, and then what that is in, until all of it is
/// seen, and not more than that. It takes [duration] to get there: the column
/// of a card and then the board, the list of a row.
///
/// The [margin] is what must be in sight around it: in the agenda, the header
/// that is over what scrolls, and the room of the ring. Of what does not fit,
/// the start is what is seen. What is on its way to another place is shown
/// there.
Future<void> scrollToShow(
  BuildContext shown, {
  required Duration duration,
  EdgeInsets margin = EdgeInsets.zero,
}) async {
  final TerminalThemeData(:metrics, :motion) = TerminalTheme.of(shown);
  final arrivals = <Future<void>>[];
  final target = _placeOf(shown).findRenderObject();
  BuildContext inside = shown;
  while (target != null) {
    final area = Scrollable.maybeOf(inside);
    final seen = RenderAbstractViewport.maybeOf(inside.findRenderObject());
    if (area == null || seen == null) {
      break;
    }
    final position = area.position;
    final place = wholeScroll(
      position,
      _nearest(position.pixels, seen, target, margin),
      metrics,
    );
    // Also when it is already there: something may still be scrolling it.
    if (duration == Duration.zero) {
      position.jumpTo(place);
    } else {
      arrivals.add(
        position.animateTo(place, duration: duration, curve: motion.follow),
      );
    }
    inside = area.context;
  }
  await Future.wait(arrivals);
}

/// The place of [shown], which the layout knows: a movement only draws it away
/// from there.
BuildContext _placeOf(BuildContext shown) {
  var place = shown;
  if (shown.widget is! MotionPlace) {
    shown.visitAncestorElements((above) {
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

/// The least scroll from [pixels] that shows [target] and its [margin] whole in
/// [seen].
double _nearest(
  double pixels,
  RenderAbstractViewport seen,
  RenderObject target,
  EdgeInsets margin,
) {
  final shown = margin.inflateRect(target.paintBounds);
  final atStart = seen.getOffsetToReveal(target, 0, rect: shown).offset;
  final atEnd = seen.getOffsetToReveal(target, 1, rect: shown).offset;
  return pixels
      .clamp(atEnd, double.infinity)
      .clamp(double.negativeInfinity, atStart);
}
