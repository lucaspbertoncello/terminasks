import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_brackets_painter.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells_painter.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The days of a year, one cell for each, as a single drawing.
///
/// Only the tone changes little by little, and only in the grounds of the
/// cells.
class HeatmapGrid extends StatelessWidget {
  /// Draws [cells] in the box of the grid of [geometry].
  const HeatmapGrid({required this.cells, required this.geometry, super.key});

  /// The days.
  final HeatmapCells cells;

  /// Where each one goes in the map.
  final HeatmapGeometry geometry;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :tints) =
        TerminalTheme.of(context);
    final open = geometry.cellAt(cells.open.column, cells.open.row);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Dias de ${cells.year.year}',
      child: TweenAnimationBuilder(
        tween: _LevelsTween(end: tints.heatLevels),
        duration: motion.toneGround,
        curve: motion.soft,
        builder: (_, levels, _) => CustomPaint(
          size: Size.infinite,
          painter: HeatmapCellsPainter(
            cells: cells,
            geometry: geometry,
            levels: levels,
            outline: colors.line,
            mark: colors.fg,
            hairline: metrics.hairline,
          ),
          foregroundPainter: HeatmapBracketsPainter(
            cell: open.shift(-geometry.grid.topLeft),
            color: colors.fg,
            metrics: metrics,
          ),
        ),
      ),
    );
  }
}

/// From the grounds of one tone to the ones of the other, level by level.
class _LevelsTween extends Tween<List<Color>> {
  _LevelsTween({required List<Color> super.end});

  @override
  List<Color> lerp(double t) {
    final (begin, end) = (this.begin ?? const [], this.end ?? const []);
    return [
      for (final (level, color) in end.indexed)
        Color.lerp(begin.elementAtOrNull(level), color, t) ?? color,
    ];
  }
}
