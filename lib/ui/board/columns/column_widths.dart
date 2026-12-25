import 'package:flutter/foundation.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

const double _gap = 16;
const double _least = 248;
const double _most = 640;

// The widest column whose cards have only the arrow on their button.
const double _narrow = 356;

/// How wide each of [count] columns is when they divide [available], with a gap
/// between them. They may need more than that, or leave some of it.
double columnWidth({required double available, required int count}) {
  final width = (available - _gap * (count - 1)) / count;
  return clampDouble(width, _least, _most);
}

/// Whether the cards of [count] columns that divide [available] have only the
/// arrow on their button. Whatever a scrollbar takes from them, as in today's
/// app.
bool hasNarrowCards({required double available, required int count}) {
  return columnWidth(available: available, count: count) <= _narrow;
}

/// Where each of [count] columns starts and ends in [available], on whole
/// pixels. What the rounding takes from one does not add up in the next.
List<({double left, double right})> columnPlaces({
  required double available,
  required int count,
  required TerminalMetrics metrics,
}) {
  final width = columnWidth(available: available, count: count);
  return [
    for (var index = 0; index < count; index++)
      (
        left: metrics.snap(index * (width + _gap)),
        right: metrics.snap(index * (width + _gap) + width),
      ),
  ];
}
