import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/spoken_day.dart';
import 'package:terminasks/ui/board/form/fields/picker_button.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The day of the task, as a button that shows it.
class DayField extends StatelessWidget {
  /// Creates the field of [day].
  const DayField({
    required this.day,
    required this.today,
    required this.onPressed,
    super.key,
  });

  static const double _gap = 8;

  /// The day of the form.
  final Day day;

  /// The day in which the app is, which the field marks.
  final Day today;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final gap = SizedBox(width: metrics.snap(_gap));
    return PickerButton(
      semanticLabel: 'Dia: ${openDateLabel(day, isToday: false)}',
      onPressed: onPressed,
      child: Row(
        children: [
          _Word(
            weekdayShort(day.weekday),
            ink: colors.fg3,
            key: const ValueKey('weekday'),
          ),
          gap,
          _Word(_written(day), ink: colors.fg),
          if (day == today) ...[
            gap,
            _Word('hoje', ink: colors.green, key: const ValueKey('today')),
          ],
        ],
      ),
    );
  }

  /// The day as `24/12/2026`.
  String _written(Day day) {
    final dayOfMonth = '${day.dayOfMonth}'.padLeft(2, '0');
    final month = '${day.month}'.padLeft(2, '0');
    return '$dayOfMonth/$month/${day.year}';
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
