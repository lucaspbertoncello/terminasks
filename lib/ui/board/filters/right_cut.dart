import 'package:flutter/widgets.dart';

/// Cuts what goes past the right side of a box, and nothing else: the ring of
/// the focus goes outside of the boxes in it.
class RightCut extends CustomClipper<Rect> {
  /// Creates the cut.
  const RightCut();

  // Further than any ring.
  static const double _reach = 4;

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(-_reach, -_reach, size.width, size.height + _reach);
  }

  @override
  bool shouldReclip(RightCut oldClipper) => false;
}
