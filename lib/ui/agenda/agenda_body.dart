import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_days.dart';
import 'package:terminasks/ui/agenda/agenda_header.dart';
import 'package:terminasks/ui/agenda/agenda_heights.dart';
import 'package:terminasks/ui/agenda/grid/agenda_hours.dart';
import 'package:terminasks/ui/agenda/resize/day_width_grip.dart';
import 'package:terminasks/ui/agenda/resize/hour_height_grip.dart';
import 'package:terminasks/ui/agenda/resize/size_drag.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/shared/scroll/terminal_scroll_area.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// What scrolls in the pane of the agenda: the header, always at the top, the
/// strips and the hours.
///
/// Each one has its height from the outside, so that the area can measure it
/// before it is laid out; what depends on the width is inside.
class AgendaBody extends StatelessWidget {
  /// Creates what scrolls of [week].
  const AgendaBody({
    required this.week,
    required this.openDay,
    required this.today,
    required this.now,
    required this.size,
    required this.controller,
    required this.onOpenDay,
    required this.onHourHeight,
    required this.onDayWidths,
    required this.onResizeStart,
    required this.onResizeEnd,
    required this.blockBuilder,
    required this.chipBuilder,
    required this.isSizing,
    required this.overDays,
    super.key,
  });

  /// What the agenda shows.
  final AgendaWeek week;

  /// The day that is marked as open.
  final Day openDay;

  /// The day of the star and of the line of now.
  final Day today;

  /// The moment of the line of now.
  final DateTime now;

  /// How big the hours and the days are.
  final AgendaSize size;

  /// Who scrolls it.
  final ScrollController controller;

  /// What a press on a day of the header does.
  final ValueChanged<Day> onOpenDay;

  /// What dragging the hours does, with the pixels that each one should have.
  final ValueChanged<double> onHourHeight;

  /// What dragging the border of a day does, with the pixels of the seven.
  final ValueChanged<List<double>> onDayWidths;

  /// What the start of either drag does.
  final SizeDragStart onResizeStart;

  /// What its end does.
  final SizeDragEnd onResizeEnd;

  /// Draws a block, which fills the frame that it gets.
  final Widget Function(AgendaBlock block) blockBuilder;

  /// Draws a chip of a strip, which fills the box that it gets.
  final Widget Function(AgendaChip chip, {required bool isLate}) chipBuilder;

  /// Whether either drag is under way: nothing under the mouse lights up.
  final bool isSizing;

  /// What goes over the strips and the hours, as wide as both, or null. It says
  /// its own height.
  final Widget? overDays;

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final weights = size.weightsFor(openDay);
    final days = [for (final day in week.days) day.day];
    return TerminalScrollArea(
      controller: controller,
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
                today: today,
                weights: weights,
                onOpenDay: onOpenDay,
                gripBuilder: _gripOf,
              ),
              if (isSizing) const MouseRegion(),
            ],
          ),
        ),
      ),
      child: Stack(
        fit: StackFit.passthrough,
        clipBehavior: Clip.none,
        children: [
          AgendaDays(
            week: week,
            openDay: openDay,
            today: today,
            now: now,
            hourHeight: size.hourHeight,
            weights: weights,
            hours: _Hours(body: this),
            gripBuilder: _gripOf,
            blockBuilder: blockBuilder,
            chipBuilder: chipBuilder,
          ),
          // It may go past the end of the days, and what scrolls goes with it.
          ?overDays,
          // It takes the mouse from what is below.
          if (isSizing) const Positioned.fill(child: MouseRegion()),
        ],
      ),
    );
  }

  Widget _gripOf(int border, List<double> edges) {
    return DayWidthGrip(
      border: border,
      edges: edges,
      onDayWidths: onDayWidths,
      onStart: onResizeStart,
      onEnd: onResizeEnd,
    );
  }
}

// The names of the hours, by which their height is dragged.
class _Hours extends StatelessWidget {
  const _Hours({required this.body});

  final AgendaBody body;

  @override
  Widget build(BuildContext context) {
    final AgendaBody(:week, :size) = body;
    return HourHeightGrip(
      hourHeight: size.hourHeight,
      onHourHeight: body.onHourHeight,
      onStart: body.onResizeStart,
      onEnd: body.onResizeEnd,
      builder: ({required isLit}) => AgendaHours(
        key: const ValueKey('hours'),
        firstHour: week.firstHour,
        hourHeight: size.hourHeight,
        isLit: isLit,
      ),
    );
  }
}
