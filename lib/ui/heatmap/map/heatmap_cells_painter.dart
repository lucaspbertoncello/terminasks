import 'dart:ui' show ClipOp;

import 'package:flutter/rendering.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cell.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells_semantics.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_motion.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_scaled_paint.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';

/// Paints the days of a year in the box of the grid of [geometry], and tells
/// the screen reader what they are.
///
/// The mark of today is not here: its place is left with nothing.
class HeatmapCellsPainter extends CustomPainter {
  /// Paints [cells] with one of the [levels] each.
  HeatmapCellsPainter({
    required this.cells,
    required this.geometry,
    required this.motion,
    required this.hasFocus,
    required this.onPress,
    required this.levels,
    required this.outline,
    required this.litLine,
    required this.window,
    required this.hairline,
  }) : super(repaint: motion.ofDays);

  // The radius of a corner: a share of the side of the cell, and 1 px more.
  static const double _cornerShare = 0.16;
  static const double _cornerExtra = 1;

  /// The days.
  final HeatmapCells cells;

  /// Where each one goes.
  final HeatmapGeometry geometry;

  /// How each one is seen while it moves.
  final HeatmapMotion motion;

  /// Whether the open day is read as the one that has the focus.
  final bool hasFocus;

  /// Hears the day that the screen reader acts on.
  final ValueChanged<Day> onPress;

  /// The five grounds, from an empty day to the strongest.
  final List<Color> levels;

  /// The color around a day that has not come.
  final Color outline;

  /// The line inside a day that is lit, over its ground.
  final Color litLine;

  /// What is behind the cells.
  final Color window;

  /// The thickness of the outline and of the line inside a lit day.
  final double hairline;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset(:dx, :dy) = geometry.grid.topLeft;
    canvas.translate(-dx, -dy);
    for (final (place, cell) in cells.all.indexed) {
      final pose = motion.poseOf(cell, place);
      paintScaled(
        canvas,
        cell: geometry.cellAt(cell.column, cell.row),
        scale: pose.scale,
        paint: () => _paintCell(canvas, cell, pose),
      );
    }
  }

  void _paintCell(Canvas canvas, HeatmapCell cell, HeatmapPose pose) {
    final (:share, :line, scale: _) = pose;
    if (!cell.isFuture) {
      _paintDay(canvas, cell, share);
    }
    if (!cell.isOpen && (cell.isFuture || line > 0)) {
      _paintLine(canvas, cell, _lineOf(cell, line), share);
    }
  }

  void _paintDay(Canvas canvas, HeatmapCell cell, double share) {
    final ground = Paint()..color = fadeColor(levels[cell.level], share);
    final box = _boxOf(cell);
    if (!cell.isToday) {
      canvas.drawRRect(box, ground);
      return;
    }
    // Nothing is under the mark: at half, it lets the window be seen, and not
    // the ground of its cell. When it is out, it paints that ground itself.
    final place = geometry.todayMarkAt(cell.column, cell.row);
    canvas
      ..save()
      ..clipRect(place, clipOp: ClipOp.difference, doAntiAlias: false)
      ..drawRRect(box, ground)
      ..restore();
  }

  /// The line inside [cell] when [lit] of it is on. In a day that has not come,
  /// it goes from the outline to what the lit line is over the window: between
  /// a color that is seen through and one that is not, the way would shine.
  Color _lineOf(HeatmapCell cell, double lit) {
    if (!cell.isFuture) {
      return fadeColor(litLine, lit);
    }
    final whole = Color.alphaBlend(litLine, window);
    return Color.lerp(outline, whole, lit) ?? whole;
  }

  void _paintLine(Canvas canvas, HeatmapCell cell, Color color, double share) {
    final box = _boxOf(cell);
    canvas.drawDRRect(
      box,
      box.deflate(hairline),
      Paint()..color = fadeColor(color, share),
    );
  }

  RRect _boxOf(HeatmapCell cell) {
    return RRect.fromRectAndRadius(
      geometry.cellAt(cell.column, cell.row),
      Radius.circular(geometry.cell * _cornerShare + _cornerExtra),
    );
  }

  @override
  SemanticsBuilderCallback get semanticsBuilder {
    return (_) => heatmapCellsSemantics(
      cells,
      geometry,
      hasFocus: hasFocus,
      onPress: onPress,
    );
  }

  @override
  bool shouldRepaint(HeatmapCellsPainter oldDelegate) {
    return cells != oldDelegate.cells ||
        geometry != oldDelegate.geometry ||
        motion != oldDelegate.motion ||
        levels != oldDelegate.levels ||
        outline != oldDelegate.outline ||
        litLine != oldDelegate.litLine ||
        window != oldDelegate.window ||
        hairline != oldDelegate.hairline;
  }

  @override
  bool shouldRebuildSemantics(HeatmapCellsPainter oldDelegate) {
    return cells != oldDelegate.cells ||
        geometry != oldDelegate.geometry ||
        hasFocus != oldDelegate.hasFocus ||
        onPress != oldDelegate.onPress;
  }
}
