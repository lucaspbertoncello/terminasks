import 'dart:ui' show ClipOp;

import 'package:flutter/rendering.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cell.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells_semantics.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/theme/mix_colors.dart';

/// Paints the days of a year in the box of the grid of [geometry], and tells
/// the screen reader what they are.
class HeatmapCellsPainter extends CustomPainter {
  /// Paints [cells] with one of the [levels] each.
  const HeatmapCellsPainter({
    required this.cells,
    required this.geometry,
    required this.levels,
    required this.outline,
    required this.mark,
    required this.hairline,
  });

  // How much is seen of a day outside the stretch.
  static const double _outsideShare = 0.5;

  // The radius of a corner: a share of the side of the cell, and 1 px more.
  static const double _cornerShare = 0.16;
  static const double _cornerExtra = 1;

  /// The days.
  final HeatmapCells cells;

  /// Where each one goes.
  final HeatmapGeometry geometry;

  /// The five grounds, from an empty day to the strongest.
  final List<Color> levels;

  /// The color around a day that has not come.
  final Color outline;

  /// The color of the mark of today.
  final Color mark;

  /// The thickness of the outline.
  final double hairline;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset(:dx, :dy) = geometry.grid.topLeft;
    canvas.translate(-dx, -dy);
    for (final cell in cells.all) {
      final share = cell.isInStretch ? 1.0 : _outsideShare;
      if (!cell.isFuture) {
        _paintDay(canvas, cell, share);
      } else if (!cell.isOpen) {
        _paintOutline(canvas, cell, share);
      }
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
    // the ground of its cell.
    final place = geometry.todayMarkAt(cell.column, cell.row);
    canvas
      ..save()
      ..clipRect(place, clipOp: ClipOp.difference, doAntiAlias: false)
      ..drawRRect(box, ground)
      ..restore()
      ..drawRect(place, Paint()..color = fadeColor(mark, share));
  }

  void _paintOutline(Canvas canvas, HeatmapCell cell, double share) {
    final box = _boxOf(cell);
    canvas.drawDRRect(
      box,
      box.deflate(hairline),
      Paint()..color = fadeColor(outline, share),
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
    return (_) => heatmapCellsSemantics(cells, geometry);
  }

  @override
  bool shouldRepaint(HeatmapCellsPainter oldDelegate) {
    return shouldRebuildSemantics(oldDelegate) ||
        levels != oldDelegate.levels ||
        outline != oldDelegate.outline ||
        mark != oldDelegate.mark ||
        hairline != oldDelegate.hairline;
  }

  @override
  bool shouldRebuildSemantics(HeatmapCellsPainter oldDelegate) {
    return cells != oldDelegate.cells || geometry != oldDelegate.geometry;
  }
}
