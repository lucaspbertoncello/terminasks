import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_brackets_painter.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells_painter.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_motion.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_today_mark.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// What is seen and read of the days of a year, as a single drawing.
///
/// Only [motion] and the tone change it little by little, and the tone only in
/// the grounds of the cells.
class HeatmapDrawing extends StatelessWidget {
  /// Draws [cells] in the box of the grid of [geometry].
  const HeatmapDrawing({
    required this.cells,
    required this.geometry,
    required this.motion,
    required this.hasFocus,
    required this.onPress,
    super.key,
  });

  /// The days.
  final HeatmapCells cells;

  /// Where each one goes in the map.
  final HeatmapGeometry geometry;

  /// How each one is seen while it moves.
  final HeatmapMotion motion;

  /// Whether the grid has the focus, which is read as the one of the open day.
  final bool hasFocus;

  /// Hears the day that the screen reader acts on.
  final ValueChanged<Day> onPress;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    final TerminalThemeData(:colors, :metrics, :tints) = theme;
    final HeatmapCells(:open, :today) = cells;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: 'Dias de ${cells.year.year}',
      // Each frame of what moves is only of the days, and not of the names
      // around them.
      child: RepaintBoundary(
        child: TweenAnimationBuilder(
          tween: _LevelsTween(end: tints.heatLevels),
          duration: theme.motion.toneGround,
          curve: theme.motion.soft,
          builder: (_, levels, _) => CustomPaint(
            size: Size.infinite,
            painter: HeatmapCellsPainter(
              cells: cells,
              geometry: geometry,
              motion: motion,
              hasFocus: hasFocus,
              onPress: onPress,
              levels: levels,
              outline: colors.line,
              litLine: tints.litCellLine,
              window: colors.bg,
              hairline: metrics.hairline,
            ),
            foregroundPainter: HeatmapBracketsPainter(
              open: open,
              geometry: geometry,
              motion: motion,
              color: colors.fg,
              metrics: metrics,
            ),
            child: today == null
                ? null
                : HeatmapTodayMark(
                    today: today,
                    place: cells.placeOf(today.day),
                    geometry: geometry,
                    motion: motion,
                    color: colors.fg,
                    ground: levels[today.level],
                  ),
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
