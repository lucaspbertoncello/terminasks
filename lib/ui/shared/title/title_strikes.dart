import 'package:flutter/painting.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Paints on [canvas], at [offset], the [titleStrikes] of what [painter] wrote
/// in [style], when the style asks for a line across it. It stops before the
/// [ellipsis] of a title that goes on, which is that wide.
void paintStrikes(
  Canvas canvas,
  Offset offset,
  TextPainter painter, {
  required TextStyle style,
  required TextScaler scaler,
  required double ascent,
  required double ellipsis,
  required TerminalMetrics metrics,
}) {
  final TextStyle(:decoration, :decorationColor, :color, :fontSize) = style;
  final isStruck = decoration?.contains(TextDecoration.lineThrough) ?? false;
  if (decorationColor ?? color case final color? when isStruck) {
    final size = scaler.scale(fontSize ?? kDefaultFontSize);
    final ink = Paint()..color = color;
    for (final strike in titleStrikes(
      painter,
      size: size,
      ascent: ascent,
      ellipsis: ellipsis,
      metrics: metrics,
    )) {
      canvas.drawRect(strike.shift(offset), ink);
    }
  }
}

/// The line across each line of what [painter] wrote, in letters of [size]
/// whose font goes [ascent] above the row on which they stand. As in a browser,
/// it does not go across the last [ellipsis] pixels, which a title that goes on
/// has at its end.
List<Rect> titleStrikes(
  TextPainter painter, {
  required double size,
  required double ascent,
  required TerminalMetrics metrics,
  double ellipsis = 0,
}) {
  final lines = painter.computeLineMetrics();
  return [
    for (final (index, line) in lines.indexed)
      strikeAcross(
        (
          left: line.left,
          width: index == lines.length - 1 ? line.width - ellipsis : line.width,
          foot: _footOf(line),
        ),
        size: size,
        ascent: ascent,
        metrics: metrics,
      ),
  ];
}

/// The line across [letters] of [size], which stand on the row `foot` and whose
/// font goes [ascent] above it.
///
/// As in a browser, it has a tenth of their size, it is a third of [ascent]
/// above that row, and it only fills whole pixels. The engine would draw it
/// lower, and spread over two rows.
Rect strikeAcross(
  ({double left, double width, double foot}) letters, {
  required double size,
  required double ascent,
  required TerminalMetrics metrics,
}) {
  final thickness = size / 10;
  final height = metrics.snap(ascent) / 3 + thickness / 2;
  return Rect.fromLTWH(
    letters.left,
    metrics.snap(metrics.snap(letters.foot) - height),
    letters.width,
    metrics.stroke(thickness),
  );
}

/// Where the letters of [line] stand. The engine paints them on a whole pixel,
/// before the scale of the screen, and not where it says in the baseline.
double _footOf(LineMetrics line) {
  final top = line.baseline + line.descent - line.height;
  return (top + line.ascent).roundToDouble();
}
