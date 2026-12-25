import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

/// The click of a browser, for a [RawGestureDetector]: no distance cancels it,
/// and [onTapUp] is called only when the pointer comes up on what [context]
/// drew. A [GestureDetector] gives up after 18 px.
GestureRecognizerFactory<TapGestureRecognizer> tapInside(
  BuildContext context,
  GestureTapUpCallback onTapUp,
) {
  return GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
    () => TapGestureRecognizer(
      preAcceptSlopTolerance: null,
      postAcceptSlopTolerance: null,
    ),
    (tap) => tap.onTapUp = (details) {
      final box = context.findRenderObject();
      // Where the box is now: it may have moved since the mouse went down.
      if (box is RenderBox &&
          box.size.contains(box.globalToLocal(details.globalPosition))) {
        onTapUp(details);
      }
    },
  );
}
