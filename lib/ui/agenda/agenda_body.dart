import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/agenda/agenda_header.dart';
import 'package:terminasks/ui/agenda/agenda_pane.dart';
import 'package:terminasks/ui/agenda/agenda_strip.dart';
import 'package:terminasks/ui/agenda/grid/agenda_grid.dart';
import 'package:terminasks/ui/agenda/grid/agenda_hours.dart';
import 'package:terminasks/ui/agenda/resize/day_width_grip.dart';
import 'package:terminasks/ui/agenda/resize/hour_height_grip.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What scrolls in the pane of the agenda: the header, always at the top, the
/// strips and the hours.
///
/// Each one has its height from the outside, so that the area can measure it
/// before it is laid out; what depends on the width is inside.
class AgendaBody extends StatelessWidget {
  /// Creates what scrolls in [pane].
  const AgendaBody({required this.pane, super.key});

  /// The pane that has it.
  final AgendaPane pane;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final AgendaPane(:week, :openDay, :size) = pane;
    final weights = size.weightsFor(openDay);
    final days = [for (final day in week.days) day.day];
    return TerminalScrollArea(
      controller: pane.controller,
      header: SizedBox(
        height: headerHeight(metrics),
        child: FocusPlace(
          0,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AgendaHeader(
                days: days,
                openDay: openDay,
                today: pane.today,
                weights: weights,
                onOpenDay: pane.onOpenDay,
                gripBuilder: _gripOf,
              ),
              if (pane.isSizing) const MouseRegion(),
            ],
          ),
        ),
      ),
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          _Days(pane: pane, weights: weights, gripBuilder: _gripOf),
          if (pane.overDays case final overDays?)
            Positioned.fill(child: overDays),
          // It takes the mouse from what is below.
          if (pane.isSizing) const Positioned.fill(child: MouseRegion()),
        ],
      ),
    );
  }

  Widget _gripOf(int border, List<double> edges) {
    return DayWidthGrip(
      border: border,
      edges: edges,
      onDayWidths: pane.onDayWidths,
      onStart: pane.onResizeStart,
      onEnd: pane.onResizeEnd,
    );
  }
}

// The strips and, below them, the hours.
class _Days extends StatelessWidget {
  const _Days({
    required this.pane,
    required this.weights,
    required this.gripBuilder,
  });

  final AgendaPane pane;
  final List<double> weights;
  final DayWidthGripBuilder gripBuilder;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final AgendaPane(:week, :size) = pane;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Not a text: a part of the gabarito has no key around it.
        if (week.hasAnyTime)
          _Strip(key: const ValueKey(false), pane: pane, isLate: false),
        if (week.hasLate)
          _Strip(key: const ValueKey(true), pane: pane, isLate: true),
        SizedBox(
          height: hoursHeight((
            firstHour: week.firstHour,
            hourHeight: size.hourHeight,
          ), metrics),
          child: FocusPlace(
            3,
            child: AgendaGrid(
              week: week,
              openDay: pane.openDay,
              today: pane.today,
              now: pane.now,
              hourHeight: size.hourHeight,
              weights: weights,
              hours: _Hours(pane: pane),
              gripBuilder: gripBuilder,
              blockBuilder: pane.blockBuilder,
            ),
          ),
        ),
      ],
    );
  }
}

// The names of the hours, by which their height is dragged.
class _Hours extends StatelessWidget {
  const _Hours({required this.pane});

  final AgendaPane pane;

  @override
  Widget build(BuildContext context) {
    final AgendaPane(:week, :size) = pane;
    return HourHeightGrip(
      hourHeight: size.hourHeight,
      onHourHeight: pane.onHourHeight,
      onStart: pane.onResizeStart,
      onEnd: pane.onResizeEnd,
      builder: ({required isLit}) => AgendaHours(
        key: const ValueKey('hours'),
        firstHour: week.firstHour,
        hourHeight: size.hourHeight,
        isLit: isLit,
      ),
    );
  }
}

// One of the two strips, as high as its fullest day.
class _Strip extends StatelessWidget {
  const _Strip({required this.pane, required this.isLate, super.key});

  static const String _anyTimeLabel = 'qualquer hora';
  static const String _lateLabel = 'atraso';

  final AgendaPane pane;
  final bool isLate;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final AgendaPane(:week, :openDay, :size) = pane;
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
          weights: size.weightsFor(openDay),
          chipBuilder: pane.chipBuilder,
        ),
      ),
    );
  }
}
