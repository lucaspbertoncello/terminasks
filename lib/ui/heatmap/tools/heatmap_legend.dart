import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/bar_text/bar_text.dart';
import 'package:terminasks/ui/shared/whole_center/whole_middle.dart';
import 'package:terminasks/ui/shared/whole_columns/whole_columns.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The five colors of a day, from less to more. The screen reader does not read
/// it: each day says its numbers.
class HeatmapLegend extends StatelessWidget {
  /// Creates the legend.
  const HeatmapLegend({super.key});

  static const double _cell = 14;
  static const double _between = 4;

  // Between the words and the cells.
  static const double _gap = 10;

  static const String _less = 'menos';
  static const String _more = 'mais';

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics) = TerminalTheme.of(
      context,
    );
    final levels = tints.heatLevels;
    final less = _less.length * metrics.smallCharacter;
    final cells = levels.length * (_cell + _between) - _between;
    final more = _more.length * metrics.smallCharacter;
    return ExcludeSemantics(
      key: const ValueKey('legend'),
      child: SizedBox(
        width: less + _gap + cells + _gap + more,
        height: metrics.snap(TerminalTypography.smallLine),
        child: WholeColumns(
          shares: [less, cells, more],
          gap: _gap,
          children: [
            WholeMiddle(
              child: BarText(
                _less,
                color: colors.fg3,
                key: const ValueKey('less'),
              ),
            ),
            WholeColumns(
              shares: List.filled(levels.length, _cell),
              gap: _between,
              children: [
                for (final (level, color) in levels.indexed)
                  _Cell(color, level: level),
              ],
            ),
            WholeMiddle(
              child: BarText(
                _more,
                color: colors.fg3,
                key: const ValueKey('more'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The square of one color, in the middle of the height of the legend.
class _Cell extends StatelessWidget {
  const _Cell(this.color, {required this.level});

  final Color color;
  final int level;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return WholeMiddle(
      child: SizedBox(
        key: ValueKey('level:$level'),
        height: metrics.snap(HeatmapLegend._cell),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(TerminalCorners.block),
          ),
        ),
      ),
    );
  }
}
