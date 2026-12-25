import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Gives [child] all the width it asks for and cuts what goes past the right
/// side of the room, and nothing else: the ring of the focus goes outside of
/// the boxes in it.
class RightCut extends StatelessWidget {
  /// Creates the cut of [child].
  const RightCut({required this.child, super.key});

  /// What may be wider than the room.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      clipper: const _RightSide(),
      child: OverflowBox(
        alignment: Alignment.topLeft,
        maxWidth: double.infinity,
        fit: OverflowBoxFit.deferToChild,
        child: child,
      ),
    );
  }
}

class _RightSide extends CustomClipper<Rect> {
  const _RightSide();

  // Further than any ring.
  static const double _reach = 4;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(-_reach, -_reach, size.width, size.height + _reach);
  }

  @override
  bool shouldReclip(_RightSide oldClipper) => false;
}
