import 'dart:math';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Where a list that hangs from [anchor] goes in a window of the size [window].
///
/// It starts [gap] below the anchor, [indent] inside its left side, and is as
/// wide as the widest of its [content], the anchor and [minWidth]. With
/// [alignsRight], it ends [indent] inside the right side instead. It stays
/// inside the window, and is never higher than its room.
///
/// With [mayOpenUpwards], it goes above the anchor, and ends [gap] from it, when
/// there is more room there and less below than [roomNeeded], or than its
/// content without it. A list that is open has its side already: [isAbove].
Rect popoverRect({
  required Rect anchor,
  required Size content,
  required Size window,
  required double gap,
  required double minWidth,
  required bool mayOpenUpwards,
  double indent = 0,
  bool alignsRight = false,
  double? roomNeeded,
  bool? isAbove,
}) {
  const edge = TerminalMetrics.floatingEdge;
  final width = min(
    max(content.width, max(anchor.width, minWidth)),
    max(0.0, window.width - 2 * edge),
  );
  final start = alignsRight
      ? anchor.right - indent - width
      : anchor.left + indent;
  final left = max(edge, min(start, window.width - edge - width));
  final below = max(0.0, window.height - edge - anchor.bottom - gap);
  final above = max(0.0, anchor.top - gap - edge);
  final opensUpwards =
      isAbove ??
      (mayOpenUpwards &&
          (roomNeeded ?? content.height) > below + precisionErrorTolerance &&
          above > below);
  final height = min(content.height, opensUpwards ? above : below);
  final top = opensUpwards ? anchor.top - gap - height : anchor.bottom + gap;
  return Rect.fromLTWH(left, top, width, height);
}
