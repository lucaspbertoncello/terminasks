import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// Scrolls the column of [card], and then the board, until all of it is seen,
/// and not more than that. It takes [duration] to get there.
///
/// Of a card that is longer than its column, the start is what is seen.
Future<void> revealCard(BuildContext card, {required Duration duration}) async {
  final curve = TerminalTheme.of(card).motion.follow;
  final arrivals = <Future<void>>[];
  final target = card.findRenderObject();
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
