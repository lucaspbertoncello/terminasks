import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/month_days.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The name of a month over the column where it starts.
class HeatmapMonth extends StatelessWidget {
  /// Creates the name of the month of [first].
  const HeatmapMonth({
    required this.first,
    required this.isOpen,
    required this.onChoose,
    super.key,
  });

  /// What is on each side of the letters, before the whole pixels.
  static const double sideRoom = 6;

  /// The first day of the month.
  final Day first;

  /// Whether the open day is in it.
  final bool isOpen;

  /// Hears [first] when the name is pressed.
  final ValueChanged<Day> onChoose;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: () => onChoose(first),
      semanticLabel: monthTitle(first),
      // The name that says the year is inside of the button, which stays from
      // one year to the next.
      builder: (_, states) => KeyedSubtree(
        key: ValueKey('month:${first.code.substring(0, 7)}'),
        child: _Face(
          monthShort(first.month),
          // Another one when it opens or closes: only the mouse and the tone
          // change it little by little.
          key: ValueKey(isOpen),
          isOpen: isOpen,
          isHovered: states.contains(WidgetState.hovered),
        ),
      ),
    );
  }
}

/// What is seen of a [HeatmapMonth].
class _Face extends StatelessWidget {
  const _Face(
    this.name, {
    required this.isOpen,
    required this.isHovered,
    super.key,
  });

  // What is left above the line of the letters.
  static const double _above =
      (HeatmapGeometry.monthHeight - TerminalTypography.smallLine) / 2;

  final String name;
  final bool isOpen;
  final bool isHovered;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion, :typography) =
        TerminalTheme.of(context);
    final side = metrics.snap(HeatmapMonth.sideRoom);
    return WholeWidth(
      child: AnimatedContainer(
        duration: motion.hover,
        curve: motion.soft,
        height: metrics.snap(HeatmapGeometry.monthHeight),
        padding: EdgeInsets.fromLTRB(side, metrics.snap(_above), side, 0),
        decoration: BoxDecoration(
          color: isHovered ? colors.bg3 : null,
          borderRadius: BorderRadius.circular(TerminalCorners.block),
        ),
        child: AnimatedDefaultTextStyle(
          duration: motion.hover,
          curve: motion.soft,
          style: typography.small.copyWith(
            color: isOpen || isHovered ? colors.fg : colors.fg3,
            fontWeight: isOpen ? FontWeight.w600 : null,
          ),
          child: Text(name, softWrap: false),
        ),
      ),
    );
  }
}
