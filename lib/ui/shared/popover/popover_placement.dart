import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';

// The least that is left between what floats and each side of the window.
const double _edge = 8;

/// Where a list that hangs from [anchor] goes in a window of the size [window].
///
/// It starts [gap] below the anchor, at its left side, and is as wide as the
/// widest of its [content], the anchor and [minWidth]. It stays inside the
/// window. With [mayOpenUpwards], it goes above the anchor when it does not fit
/// below and there is more room there. It is never higher than its room.
Rect popoverRect({
  required Rect anchor,
  required Size content,
  required Size window,
  required double gap,
  required double minWidth,
  required bool mayOpenUpwards,
}) {
  final width = min(
    max(content.width, max(anchor.width, minWidth)),
    max(0.0, window.width - 2 * _edge),
  );
  final left = max(_edge, min(anchor.left, window.width - _edge - width));
  final below = max(0.0, window.height - _edge - anchor.bottom - gap);
  final above = max(0.0, anchor.top - gap - _edge);
  final opensUpwards =
      mayOpenUpwards &&
      content.height > below + precisionErrorTolerance &&
      above > below;
  final height = min(content.height, opensUpwards ? above : below);
  final top = opensUpwards ? anchor.top - gap - height : anchor.bottom + gap;
  return Rect.fromLTWH(left, top, width, height);
}
