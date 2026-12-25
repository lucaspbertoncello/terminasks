import 'package:flutter/rendering.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cell.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_motion.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_scaled_paint.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';

/// Paints the brackets around the open day, over the cells beside it, in the
/// box of the grid of [geometry]. They come in with their day.
class HeatmapBracketsPainter extends CustomPainter {
  /// Paints them around the cell of [open], outside it.
  HeatmapBracketsPainter({
    required this.open,
    required this.geometry,
    required this.motion,
    required this.color,
    required this.metrics,
  }) : super(repaint: motion.entrance);

  static const double _width = 5;
  static const double _line = 1.5;

  // How far they go above the cell, and below it.
  static const double _beyond = 3;

  /// The open day.
  final HeatmapCell open;

  /// Where each cell goes.
  final HeatmapGeometry geometry;

  /// How big the open day is while it comes in.
  final HeatmapMotion motion;

  /// Their color.
  final Color color;

  /// The measures of the screen.
  final TerminalMetrics metrics;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = geometry
        .cellAt(open.column, open.row)
        .shift(-geometry.grid.topLeft);
    paintScaled(
      canvas,
      cell: cell,
      scale: motion.scaleOf(open),
      paint: () => _paintAround(canvas, cell),
    );
  }

  void _paintAround(Canvas canvas, Rect cell) {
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
    return open != oldDelegate.open ||
        geometry != oldDelegate.geometry ||
        motion != oldDelegate.motion ||
        color != oldDelegate.color ||
        metrics != oldDelegate.metrics;
  }
}
