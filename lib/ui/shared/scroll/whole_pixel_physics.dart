import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// The whole physical pixel that is nearest to [target], inside of what
/// [position] may scroll.
double wholeScroll(
  ScrollMetrics position,
  double target,
  TerminalMetrics metrics,
) {
  return clampDouble(
    metrics.snap(target),
    position.minScrollExtent,
    metrics.wholeWithin(position.maxScrollExtent),
  );
}

/// Lets a scroll stop only on a whole physical pixel, where thin lines stay
/// sharp. While it moves, it goes anywhere.
class WholePixelPhysics extends ScrollPhysics {
  /// Creates the physics for the screen of [metrics].
  const WholePixelPhysics(this.metrics, {super.parent});

  /// The measures of the screen.
  final TerminalMetrics metrics;

  @override
  WholePixelPhysics applyTo(ScrollPhysics? ancestor) {
    return WholePixelPhysics(metrics, parent: buildParent(ancestor));
  }

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final movement = super.createBallisticSimulation(position, velocity);
    if (movement != null || position.outOfRange) {
      return movement;
    }
    final rest = wholeScroll(position, position.pixels, metrics);
    final isThere = (rest - position.pixels).abs() < precisionErrorTolerance;
    return isThere ? null : _Arrival(rest);
  }
}

/// Is already where it was going.
class _Arrival extends Simulation {
  _Arrival(this.place);

  final double place;

  @override
  double x(double time) => place;

  @override
  double dx(double time) => 0;

  @override
  bool isDone(double time) => true;
}
