import 'package:flutter/widgets.dart';

/// Brings [child] from transparent and from [from] of its place, as [way] goes
/// from 0 to 1.
class SlidingFade extends StatelessWidget {
  /// Creates the movement of [child].
  const SlidingFade({
    required this.way,
    required this.from,
    required this.child,
    super.key,
  });

  /// How much of the way is gone.
  final Animation<double> way;

  /// Where it comes from.
  final Offset from;

  /// What comes in.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MatrixTransition(
      animation: way,
      onTransform: (way) {
        final Offset(:dx, :dy) = from * (1 - way);
        return Matrix4.translationValues(dx, dy, 0);
      },
      // What fades is painted apart: it is not painted again as it moves.
      child: FadeTransition(opacity: way, child: child),
    );
  }
}
