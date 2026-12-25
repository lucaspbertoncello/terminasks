import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cell.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_motion.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_scaled_paint.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';

/// The mark at the foot of the cell of today, in the box of the grid: lit, or
/// out, with the ground of the cell in its place.
///
/// It is a layer of its own, painted again without being built: anything built
/// under the LayoutBuilder of the map paints the names around the grid again.
class HeatmapTodayMark extends StatelessWidget {
  /// Draws the mark of [today], the cell in [place] of the year.
  const HeatmapTodayMark({
    required this.today,
    required this.place,
    required this.geometry,
    required this.motion,
    required this.color,
    required this.ground,
    super.key,
  });

  /// The cell of today.
  final HeatmapCell today;

  /// Its place in the year, from 0.
  final int place;

  /// Where each cell goes.
  final HeatmapGeometry geometry;

  /// How today is seen now, and whether the mark is lit.
  final HeatmapMotion motion;

  /// The color of the mark.
  final Color color;

  /// The ground of the cell.
  final Color ground;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(size: Size.infinite, painter: _TodayMarkPainter(this)),
    );
  }
}

class _TodayMarkPainter extends CustomPainter {
  _TodayMarkPainter(this.mark) : super(repaint: mark.motion.ofMark);

  final HeatmapTodayMark mark;

  @override
  void paint(Canvas canvas, Size size) {
    final HeatmapTodayMark(:today, :geometry, :motion) = mark;
    final (:share, line: _, :scale) = motion.poseOf(today, mark.place);
    final color = motion.isMarkLit ? mark.color : mark.ground;
    final Offset(:dx, :dy) = geometry.grid.topLeft;
    canvas.translate(-dx, -dy);
    paintScaled(
      canvas,
      cell: geometry.cellAt(today.column, today.row),
      scale: scale,
      paint: () => canvas.drawRect(
        geometry.todayMarkAt(today.column, today.row),
        Paint()..color = fadeColor(color, share),
      ),
    );
  }

  @override
  bool shouldRepaint(_TodayMarkPainter oldDelegate) {
    final before = oldDelegate.mark;
    return mark.today != before.today ||
        mark.geometry != before.geometry ||
        mark.motion != before.motion ||
        mark.color != before.color ||
        mark.ground != before.ground;
  }
}
