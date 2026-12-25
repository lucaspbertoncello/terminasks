import 'package:flutter/rendering.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Paints the brackets around the open day, over the cells beside it.
class HeatmapBracketsPainter extends CustomPainter {
  /// Paints them around [cell], outside it.
  const HeatmapBracketsPainter({
    required this.cell,
    required this.color,
    required this.metrics,
  });

  static const double _width = 5;
  static const double _line = 1.5;

  // How far they go above the cell, and below it.
  static const double _beyond = 3;

  /// The cell of the open day, in the box that is painted.
  final Rect cell;

  /// Their color.
  final Color color;

  /// The measures of the screen.
  final TerminalMetrics metrics;

  @override
  void paint(Canvas canvas, Size size) {
    final width = metrics.snap(_width);
    final line = metrics.stroke(_line);
    final Rect(:top, :bottom) = cell.inflate(metrics.snap(_beyond));
    final high = bottom - top;
    final paint = Paint()..color = color;
    for (final (start, spine) in [
      (cell.left - width, cell.left - width),
      (cell.right, cell.right + width - line),
    ]) {
      canvas
        ..drawRect(Rect.fromLTWH(spine, top, line, high), paint)
        ..drawRect(Rect.fromLTWH(start, top, width, line), paint)
        ..drawRect(Rect.fromLTWH(start, bottom - line, width, line), paint);
    }
  }

  @override
  bool shouldRepaint(HeatmapBracketsPainter oldDelegate) {
    return cell != oldDelegate.cell ||
        color != oldDelegate.color ||
        metrics != oldDelegate.metrics;
  }
}
