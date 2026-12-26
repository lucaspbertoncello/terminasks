import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/scroll/whole_pixel_physics.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Scrolls something in one axis while the mouse is near one of its edges, or
/// beyond it.
class EdgeScroll {
  // How near, in pixels.
  static const double _edge = 56;
  static const double _pixelsPerSecond = 600;

  // Where it would be without stopping only on whole pixels.
  double? _exact;

  /// Scrolls [position] for the [time] that went by with the mouse at [place],
  /// between [start] and [end], which are its edges. Gives whether there is
  /// still where to go.
  bool pass(
    Duration time, {
    required ScrollPosition position,
    required TerminalMetrics metrics,
    required double place,
    required double start,
    required double end,
  }) {
    final way = _wayAt(place, start, end);
    if (way == 0) {
      _exact = null;
      return false;
    }
    final exact = _exact;
    // Something else may have scrolled it meanwhile.
    final isMine =
        exact != null &&
        wholeScroll(position, exact, metrics) == position.pixels;
    final passed =
        _pixelsPerSecond * time.inMicroseconds / Duration.microsecondsPerSecond;
    final next = clampDouble(
      (isMine ? exact : position.pixels) + way * passed,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    _exact = next;
    final whole = wholeScroll(position, next, metrics);
    if (whole != position.pixels) {
      position.jumpTo(whole);
    }
    return next !=
        (way < 0 ? position.minScrollExtent : position.maxScrollExtent);
  }

  /// The mouse left: the next time starts from where it is then.
  void forget() => _exact = null;

  int _wayAt(double place, double start, double end) {
    if (place < start + _edge) {
      return -1;
    }
    return place > end - _edge ? 1 : 0;
  }
}
