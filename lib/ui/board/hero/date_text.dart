import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// Beside the digits of a date: the weekday, the month and the clock, one under
/// the other.
class DateText extends StatelessWidget {
  /// Creates the text of [day].
  const DateText({
    required this.day,
    required this.isToday,
    required this.clock,
    super.key,
  });

  static const double _todayGap = 10;
  static const double _clockTop = 10;

  /// The day that is written.
  final Day day;

  /// Whether `hoje` goes beside the weekday.
  final bool isToday;

  /// What goes under the month.
  final Widget clock;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    // `hoje` comes down to stand on the row of the weekday: its small line is
    // in the middle of one as high as that of the title.
    final todayDrop =
        typography.rowOf(typography.title) -
        typography.rowOf(typography.small) -
        (TerminalTypography.bodyLine - TerminalTypography.smallLine) / 2;
    // The three lines are as wide as the widest of them.
    return IntrinsicWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            key: const ValueKey('weekday'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                weekdayLong(day.weekday),
                softWrap: false,
                style: typography.title.copyWith(color: colors.fg),
              ),
              if (isToday)
                Padding(
                  padding: EdgeInsets.only(
                    left: metrics.snap(_todayGap),
                    top: metrics.snap(todayDrop),
                  ),
                  child: const _TodayWord(),
                ),
            ],
          ),
          Text(
            '${monthLong(day.month)} de ${day.year}',
            key: const ValueKey('month'),
            softWrap: false,
            style: typography.small.copyWith(color: colors.fg2),
          ),
          Padding(
            padding: EdgeInsets.only(top: metrics.snap(_clockTop)),
            child: clock,
          ),
        ],
      ),
    );
  }
}

/// The `hoje` beside the weekday of today.
class _TodayWord extends StatelessWidget {
  const _TodayWord();

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    // As high as the line of the weekday, with the word in the middle.
    return SizedBox(
      key: const ValueKey('today'),
      height: TerminalTypography.bodyLine,
      child: Align(
        widthFactor: 1,
        child: Text(
          'hoje',
          softWrap: false,
          style: typography.small.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.green,
          ),
        ),
      ),
    );
  }
}
