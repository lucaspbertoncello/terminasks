import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_heights.dart';
import 'package:terminasks/ui/agenda/agenda_strip.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// One of the two strips of a week, the one of any time or the one of the late
/// tasks, as high as its fullest day.
class AgendaWeekStrip extends StatelessWidget {
  /// Creates the strip of [week].
  const AgendaWeekStrip({
    required this.week,
    required this.openDay,
    required this.isLate,
    required this.weights,
    required this.chipBuilder,
    super.key,
  });

  static const String _anyTimeLabel = 'qualquer hora';
  static const String _lateLabel = 'atraso';

  /// What the agenda shows.
  final AgendaWeek week;

  /// The day that is marked as open.
  final Day openDay;

  /// Whether it is the strip of the late tasks.
  final bool isLate;

  /// How much of the width each day takes, from Monday.
  final List<double> weights;

  /// Draws a chip, which fills the box that it gets.
  final Widget Function(AgendaChip chip, {required bool isLate}) chipBuilder;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return SizedBox(
      height: isLate ? lateHeight(week, metrics) : anyTimeHeight(week, metrics),
      child: FocusPlace(
        isLate ? 2 : 1,
        child: AgendaStrip(
          key: ValueKey(isLate ? 'late' : 'anyTime'),
          label: isLate ? _lateLabel : _anyTimeLabel,
          isLate: isLate,
          chips: [
            for (final day in week.days)
              if (isLate)
                [for (final task in day.late) (task: task, outcome: null)]
              else
                day.anyTime,
          ],
          openIndex: week.days.indexWhere((day) => day.day == openDay),
          weights: weights,
          chipBuilder: chipBuilder,
        ),
      ),
    );
  }
}
