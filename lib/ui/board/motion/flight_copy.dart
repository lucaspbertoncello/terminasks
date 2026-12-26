import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/card/task_card_view.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';

/// How the copy of a card is seen: where its corner is in the window, how large
/// and how tilted it is around its center, and how much is seen of it, from 0
/// to 1.
typedef FlightCopyPose = ({
  Offset at,
  double scale,
  double degrees,
  double opacity,
});

/// Draws the copy of the card of [task] where [findPose] says, in a layer that
/// fills the window. It asks for the pose each time [clock] ticks.
class FlightCopy extends StatelessWidget {
  /// Creates the copy.
  const FlightCopy({
    required this.task,
    required this.place,
    required this.isNarrow,
    required this.isLifted,
    required this.width,
    required this.clock,
    required this.findPose,
    this.cardKey,
    super.key,
  });

  /// The task as the copy shows it.
  final Task task;

  /// The name of its place, for who takes the card from there.
  final String place;

  /// Whether its button has only an arrow.
  final bool isNarrow;

  /// Whether it is seen above the board.
  final bool isLifted;

  /// How wide it is before the scale of the pose.
  final double width;

  /// Tells when it moves.
  final Animation<double> clock;

  /// Where it is now.
  final FlightCopyPose Function() findPose;

  /// Names what is seen, as large and as tilted as it is.
  final Key? cardKey;

  @override
  Widget build(BuildContext context) {
    return Flow(
      delegate: _CopyDelegate(findPose, width: width, repaint: clock),
      clipBehavior: Clip.none,
      children: [
        // Who takes the card from here is told its place, not how large the
        // flight makes it.
        MotionPlace(
          name: place,
          child: MatrixTransition(
            animation: clock,
            onTransform: (_) {
              final (:scale, :degrees, at: _, opacity: _) = findPose();
              return Matrix4.rotationZ(degrees * pi / 180)
                ..scaleByDouble(scale, scale, 1, 1);
            },
            child: FadeTransition(
              opacity: clock.drive(
                Animatable<double>.fromCallback((_) => findPose().opacity),
              ),
              child: RepaintBoundary(
                key: cardKey,
                child: TaskCardView.copy(
                  task,
                  isNarrow: isNarrow,
                  isLifted: isLifted,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Puts the copy, [width] wide, where the flight is.
class _CopyDelegate extends FlowDelegate {
  _CopyDelegate(this.findPose, {required this.width, super.repaint});

  final FlightCopyPose Function() findPose;
  final double width;

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    return BoxConstraints.tightFor(width: width);
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final Offset(:dx, :dy) = findPose().at;
    context.paintChild(0, transform: Matrix4.translationValues(dx, dy, 0));
  }

  @override
  bool shouldRelayout(_CopyDelegate oldDelegate) {
    return width != oldDelegate.width;
  }

  @override
  bool shouldRepaint(_CopyDelegate oldDelegate) => false;
}
