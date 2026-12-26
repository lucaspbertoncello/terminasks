import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// A day in words: its weekday, its date and whether it is today. What does not
/// fit whole at the end of the line, as `hoje` in the widest fonts, is not seen.
class DayWords extends StatelessWidget {
  /// Creates the words of [day].
  const DayWords(this.day, {required this.isToday, super.key});

  static const double _gap = 8;

  /// The day that is said.
  final Day day;

  /// Whether it is the day in which the app is.
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    // Only the first line is seen: what does not fit goes to a second one.
    return SizedBox(
      height: TerminalTypography.bodyLine,
      child: Wrap(
        clipBehavior: Clip.hardEdge,
        spacing: metrics.snap(_gap),
        children: [
          _Word(
            weekdayShort(day.weekday),
            ink: colors.fg3,
            key: const ValueKey('weekday'),
          ),
          _Word('${dayMonthDigits(day)}/${day.year}', ink: colors.fg),
          if (isToday)
            _Word('hoje', ink: colors.green, key: const ValueKey('today')),
        ],
      ),
    );
  }
}

/// One word of the day, on whole pixels.
class _Word extends StatelessWidget {
  const _Word(this.text, {required this.ink, super.key});

  final String text;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final typography = TerminalTheme.of(context).typography;
    return WholeWidth(
      child: Text(
        text,
        softWrap: false,
        style: typography.body.copyWith(color: ink),
      ),
    );
  }
}
