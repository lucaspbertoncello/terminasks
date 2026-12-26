import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// The click of a browser, for a [RawGestureDetector]: no distance cancels it,
/// and [onTapUp] is called only when the pointer comes up on what [context]
/// drew, or where [isInside] says, which is given the place from its corner. A
/// [GestureDetector] gives up after 18 px.
///
/// [onTapDown] is called with where the pointer went down, before [onTapUp].
GestureRecognizerFactory<TapGestureRecognizer> tapInside(
  BuildContext context,
  GestureTapUpCallback onTapUp, {
  GestureTapDownCallback? onTapDown,
  bool Function(Offset local)? isInside,
}) {
  return GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
    () => TapGestureRecognizer(
      preAcceptSlopTolerance: null,
      postAcceptSlopTolerance: null,
    ),
    (tap) => tap
      ..onTapDown = onTapDown
      ..onTapUp = (details) {
        final box = context.findRenderObject();
        if (box is! RenderBox) {
          return;
        }
        // Where the box is now: it may have moved since the mouse went down.
        final local = box.globalToLocal(details.globalPosition);
        if (isInside?.call(local) ?? box.size.contains(local)) {
          onTapUp(details);
        }
      },
  );
}
