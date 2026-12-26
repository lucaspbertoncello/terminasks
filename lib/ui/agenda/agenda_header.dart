import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_day_button.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/agenda/agenda_row.dart';
import 'package:terminasks/ui/agenda/resize/day_width_grip.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The days of the week over the hours, each one a button that opens it, with a
/// line below. It paints its ground: what scrolls goes under it.
class AgendaHeader extends StatelessWidget {
  /// Creates the header of [days].
  const AgendaHeader({
    required this.days,
    required this.openDay,
    required this.today,
    required this.weights,
    required this.onOpenDay,
    required this.gripBuilder,
    super.key,
  });

  /// The seven days, from Monday.
  final List<Day> days;

  /// The day that is marked as open.
  final Day openDay;

  /// The day that has a star.
  final Day today;

  /// How much of the width each day takes, from Monday.
  final List<double> weights;

  /// What a press on a day does.
  final ValueChanged<Day> onOpenDay;

  /// Draws the border after each day but the last, which takes the mouse before
  /// the days do.
  final DayWidthGripBuilder gripBuilder;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return ColoredBox(
      color: colors.bg,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: metrics.snap(agendaHeaderHeight),
            child: AgendaRow(
              weights: weights,
              gripBuilder: gripBuilder,
              corner: const SizedBox.expand(key: ValueKey('corner')),
              days: [
                for (final day in days)
                  AgendaDayButton(
                    day: day,
                    isOpen: day == openDay,
                    isToday: day == today,
                    onPressed: () => onOpenDay(day),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: metrics.hairline,
            child: ColoredBox(color: colors.line),
          ),
        ],
      ),
    );
  }
}
