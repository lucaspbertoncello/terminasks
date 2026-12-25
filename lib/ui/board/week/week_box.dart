import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/board/week/week_layout.dart';

/// A box of the week strip in its place, as high as the strip. It has to be in
/// a [Stack].
class WeekBox extends StatelessWidget {
  /// Puts [child] in [place].
  const WeekBox(this.place, {required this.child, super.key});

  /// Where the box is in the strip.
  final WeekPlace place;

  /// What is in the box.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: place.left,
      width: place.width,
      top: 0,
      bottom: 0,
      child: child,
    );
  }
}
