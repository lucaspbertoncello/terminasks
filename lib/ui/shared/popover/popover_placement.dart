import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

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
  const edge = TerminalMetrics.floatingEdge;
  final width = min(
    max(content.width, max(anchor.width, minWidth)),
    max(0.0, window.width - 2 * edge),
  );
  final left = max(edge, min(anchor.left, window.width - edge - width));
  final below = max(0.0, window.height - edge - anchor.bottom - gap);
  final above = max(0.0, anchor.top - gap - edge);
  final opensUpwards =
      mayOpenUpwards &&
      content.height > below + precisionErrorTolerance &&
      above > below;
  final height = min(content.height, opensUpwards ? above : below);
  final top = opensUpwards ? anchor.top - gap - height : anchor.bottom + gap;
  return Rect.fromLTWH(left, top, width, height);
}
