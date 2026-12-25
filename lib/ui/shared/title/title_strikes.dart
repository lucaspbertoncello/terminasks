import 'package:flutter/painting.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// The line across each line of what [painter] wrote, in letters of [size]
/// whose font goes [ascent] above the row on which they stand.
///
/// As in a browser, it has a tenth of their size, it is a third of [ascent]
/// above that row, and it only fills whole pixels. The engine would draw it
/// lower, and spread over two rows.
List<Rect> titleStrikes(
  TextPainter painter, {
  required double size,
  required double ascent,
  required TerminalMetrics metrics,
}) {
  final thickness = size / 10;
  final height = metrics.snap(ascent) / 3 + thickness / 2;
  return [
    for (final line in painter.computeLineMetrics())
      Rect.fromLTWH(
        line.left,
        metrics.snap(metrics.snap(_footOf(line)) - height),
        line.width,
        metrics.stroke(thickness),
      ),
  ];
}

/// Where the letters of [line] stand. The engine paints them on a whole pixel,
/// before the scale of the screen, and not where it says in the baseline.
double _footOf(LineMetrics line) {
  final top = line.baseline + line.descent - line.height;
  return (top + line.ascent).roundToDouble();
}
