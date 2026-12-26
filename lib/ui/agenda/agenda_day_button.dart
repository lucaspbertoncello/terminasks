import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/spoken_day.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/shared/day_name/day_name.dart';
import 'package:terminasks/ui/shared/pressable/pressable.dart';
import 'package:terminasks/ui/shared/whole_width/whole_width.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// A day of the header of the agenda: its name and its number, with a line on
/// its left. It takes the size that it is given.
class AgendaDayButton extends StatelessWidget {
  /// Creates the button of [day].
  const AgendaDayButton({
    required this.day,
    required this.isOpen,
    required this.isToday,
    required this.onPressed,
    super.key,
  });

  /// The day of the button.
  final Day day;

  /// Whether it is the open day, which is marked.
  final bool isOpen;

  /// Whether it is today, which has a star.
  final bool isToday;

  /// What a click, Enter or Space does.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    return KeyedSubtree(
      key: ValueKey('header:${day.code}'),
      child: Pressable(
        onPressed: onPressed,
        semanticLabel: weekdayAndDay(day),
        isToggled: isOpen,
        builder: (_, states) {
          final isLit = isOpen || states.contains(WidgetState.hovered);
          return AnimatedContainer(
            duration: motion.dayHover,
            curve: motion.soft,
            decoration: BoxDecoration(
              color: isLit ? colors.bg1 : null,
              border: Border(
                left: BorderSide(color: colors.line, width: metrics.hairline),
              ),
            ),
            child: _Name(button: this, isLit: isLit),
          );
        },
      ),
    );
  }
}

class _Name extends StatelessWidget {
  const _Name({required this.button, required this.isLit});

  static const double _gap = 8;

  final AgendaDayButton button;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    final AgendaDayButton(:day, :isOpen, :isToday) = button;
    final room = metrics.snap(agendaHeaderHeight) - TerminalTypography.bodyLine;
    return Padding(
      padding: EdgeInsets.only(top: metrics.snap(room / 2)),
      // In a day that was dragged to less than its name, both sides are out.
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minWidth: 0,
        maxWidth: double.infinity,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Lit, and not open: the accent is not behind it, as in the week.
            DayName(
              key: const ValueKey('weekday'),
              name: weekdayShort(day.weekday),
              isStarred: isToday,
              isOpen: false,
              isLit: isLit,
            ),
            SizedBox(width: metrics.snap(_gap)),
            WholeWidth(
              key: const ValueKey('number'),
              child: Text(
                '${day.dayOfMonth}'.padLeft(2, '0'),
                softWrap: false,
                style: typography.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isOpen ? colors.accent : colors.fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
