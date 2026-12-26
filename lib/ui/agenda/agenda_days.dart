import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/agenda/agenda_strip.dart';
import 'package:terminasks/ui/agenda/grid/agenda_grid.dart';
import 'package:terminasks/ui/agenda/resize/day_width_grip.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The strips of a week in the agenda and, below them, its hours. Each one has
/// its own height.
class AgendaDays extends StatelessWidget {
  /// Creates what the agenda shows of [week].
  const AgendaDays({
    required this.week,
    required this.openDay,
    required this.today,
    required this.now,
    required this.hourHeight,
    required this.weights,
    required this.hours,
    required this.gripBuilder,
    required this.blockBuilder,
    required this.chipBuilder,
    super.key,
  });

  /// What the agenda shows.
  final AgendaWeek week;

  /// The day that is marked as open.
  final Day openDay;

  /// The day that has the line of now.
  final Day today;

  /// The moment of the line.
  final DateTime now;

  /// The pixels of each hour.
  final int hourHeight;

  /// How much of the width each day takes, from Monday.
  final List<double> weights;

  /// The names of the hours, beside the days.
  final Widget hours;

  /// Draws the border after each day but the last.
  final DayWidthGripBuilder gripBuilder;

  /// Draws a block, which fills the frame that it gets.
  final Widget Function(AgendaBlock block) blockBuilder;

  /// Draws a chip of a strip, which fills the box that it gets.
  final Widget Function(AgendaChip chip, {required bool isLate}) chipBuilder;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Not a text: a part of the gabarito has no key around it.
        if (week.hasAnyTime)
          _Strip(key: const ValueKey(false), days: this, isLate: false),
        if (week.hasLate)
          _Strip(key: const ValueKey(true), days: this, isLate: true),
        SizedBox(
          height: hoursHeight((
            firstHour: week.firstHour,
            hourHeight: hourHeight,
          ), metrics),
          child: FocusPlace(
            3,
            child: AgendaGrid(
              week: week,
              openDay: openDay,
              today: today,
              now: now,
              hourHeight: hourHeight,
              weights: weights,
              hours: hours,
              gripBuilder: gripBuilder,
              blockBuilder: blockBuilder,
            ),
          ),
        ),
      ],
    );
  }
}

// One of the two strips, as high as its fullest day.
class _Strip extends StatelessWidget {
  const _Strip({required this.days, required this.isLate, super.key});

  static const String _anyTimeLabel = 'qualquer hora';
  static const String _lateLabel = 'atraso';

  final AgendaDays days;
  final bool isLate;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final AgendaDays(:week, :openDay, :weights, :chipBuilder) = days;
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
