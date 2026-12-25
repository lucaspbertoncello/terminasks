import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/spoken_day.dart';
import 'package:terminasks/ui/board/week/week_layout.dart';
import 'package:terminasks/ui/shared/day_name/day_name.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// The tab of one day in the week strip: its name, its number and the dot of
/// what is open there. It takes the size that it is given.
class DayTab extends StatelessWidget {
  /// Creates the tab of [day].
  const DayTab({
    required this.day,
    required this.mark,
    required this.isOpen,
    required this.isToday,
    required this.isCompact,
    required this.onPressed,
    super.key,
  });

  /// The day of the tab.
  final Day day;

  /// What is open and late on that day; null when nothing is.
  final DayMark? mark;

  /// Whether it is the day on the screen, which the marker is behind.
  final bool isOpen;

  /// Whether it is today, which has a star.
  final bool isToday;

  /// Whether the name of the weekday is left out.
  final bool isCompact;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return KeyedSubtree(
      key: ValueKey('day:${day.code}'),
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: dayTabLabel(day, mark),
        isToggled: isOpen,
        cornerRadius: TerminalCorners.control,
        builder: (_, states) {
          // The open one does not change with the mouse.
          final isLit = !isOpen && states.contains(WidgetState.hovered);
          return AnimatedContainer(
            duration: theme.motion.dayHover,
            curve: theme.motion.soft,
            decoration: BoxDecoration(
              color: isLit ? theme.colors.bg3 : null,
              borderRadius: BorderRadius.circular(TerminalCorners.control),
            ),
            child: _TabContent(tab: this, isLit: isLit),
          );
        },
      ),
    );
  }
}

/// What is inside a [DayTab], from the left.
class _TabContent extends StatelessWidget {
  const _TabContent({required this.tab, required this.isLit});

  final DayTab tab;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final DayTab(:day, :isOpen, :isToday, :isCompact) = tab;
    final padding = WeekLayout.paddingOf(metrics, isCompact: isCompact);
    final gap = SizedBox(width: metrics.snap(WeekLayout.partGapOf(metrics)));
    final textTop = EdgeInsets.only(
      top: metrics.snap((WeekLayout.height - TerminalTypography.bodyLine) / 2),
    );
    return Padding(
      padding: EdgeInsets.only(left: metrics.snap(padding)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isCompact || isToday) ...[
            Padding(
              padding: textTop,
              child: DayName(
                key: const ValueKey('weekday'),
                name: isCompact ? '' : weekdayShort(day.weekday),
                isStarred: isToday,
                isOpen: isOpen,
                isLit: isLit,
              ),
            ),
            gap,
          ],
          Padding(
            padding: textTop,
            child: _DayNumber(day: day, isOpen: isOpen),
          ),
          gap,
          if (tab.mark case final mark? when mark.openCount > 0)
            _DayDot(isLate: mark.lateCount > 0, isOpen: isOpen),
        ],
      ),
    );
  }
}

/// The number of a day, with two digits.
class _DayNumber extends StatelessWidget {
  const _DayNumber({required this.day, required this.isOpen});

  final Day day;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return WholeWidth(
      key: const ValueKey('number'),
      child: Text(
        '${day.dayOfMonth}'.padLeft(2, '0'),
        softWrap: false,
        style: typography.body.copyWith(
          fontWeight: FontWeight.w600,
          color: isOpen ? colors.onAccent : colors.fg,
        ),
      ),
    );
  }
}

/// The dot of a day with something open.
class _DayDot extends StatelessWidget {
  const _DayDot({required this.isLate, required this.isOpen});

  final bool isLate;
  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :tints, :metrics) = TerminalTheme.of(
      context,
    );
    final color = switch ((isOpen, isLate)) {
      (true, true) => tints.lateDotOnAccent,
      (true, false) => colors.onAccent,
      (false, true) => colors.red,
      (false, false) => colors.fg3,
    };
    return Padding(
      padding: EdgeInsets.only(
        top: metrics.snap((WeekLayout.height - WeekLayout.dotSide) / 2),
      ),
      child: SizedBox.square(
        key: const ValueKey('dot'),
        dimension: metrics.snap(WeekLayout.dotSide),
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
