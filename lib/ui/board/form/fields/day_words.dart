import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// A day in words: its weekday, its date and whether it is today.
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
    final gap = SizedBox(width: metrics.snap(_gap));
    return Row(
      children: [
        _Word(
          weekdayShort(day.weekday),
          ink: colors.fg3,
          key: const ValueKey('weekday'),
        ),
        gap,
        _Word('${dayMonthDigits(day)}/${day.year}', ink: colors.fg),
        if (isToday) ...[
          gap,
          _Word('hoje', ink: colors.green, key: const ValueKey('today')),
        ],
      ],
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
