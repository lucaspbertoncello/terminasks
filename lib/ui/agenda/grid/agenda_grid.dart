import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/agenda_block.dart';
import 'package:terminasks/domain/agenda/agenda_day.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/agenda_geometry.dart';
import 'package:terminasks/ui/agenda/agenda_row.dart';
import 'package:terminasks/ui/agenda/grid/agenda_grid_painter.dart';
import 'package:terminasks/ui/agenda/grid/agenda_hours.dart';
import 'package:terminasks/ui/agenda/grid/now_line.dart';
import 'package:terminasks/ui/shared/focus/focus_place.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The hours of the week: their names, the seven days with their blocks and
/// the line of now. It takes the size that it is given.
class AgendaGrid extends StatelessWidget {
  /// Creates the hours of [week].
  const AgendaGrid({
    required this.week,
    required this.openDay,
    required this.today,
    required this.now,
    required this.hourHeight,
    required this.weights,
    required this.blockBuilder,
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

  /// Draws a block, which fills the frame that it gets.
  final Widget Function(AgendaBlock block) blockBuilder;

  @override
  Widget build(BuildContext context) {
    return AgendaRow(
      weights: weights,
      corner: AgendaHours(
        key: const ValueKey('hours'),
        firstHour: week.firstHour,
        hourHeight: hourHeight,
      ),
      days: [for (final day in week.days) _Day(grid: this, day: day)],
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.grid, required this.day});

  final AgendaGrid grid;
  final AgendaDay day;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final AgendaGrid(:week, :now, :hourHeight) = grid;
    final scale = (firstHour: week.firstHour, hourHeight: hourHeight);
    final minute = ClockTime(now.hour, now.minute).minuteOfDay;
    final hasLine =
        day.day == grid.today &&
        minute >= week.firstHour * Duration.minutesPerHour;
    return CustomPaint(
      key: ValueKey('column:${day.day.code}'),
      painter: AgendaGridPainter(
        colors: colors,
        metrics: metrics,
        isOpen: day.day == grid.openDay,
        hourHeight: hourHeight,
      ),
      child: LayoutBuilder(
        builder: (_, constraints) {
          final dayWidth = constraints.maxWidth - metrics.hairline;
          return Stack(
            // The ball of the line goes out of the day.
            clipBehavior: Clip.none,
            children: [
              for (final (place, block) in day.blocks.indexed)
                Positioned.fromRect(
                  // Not a text: a part of the gabarito has no key around it.
                  key: ValueKey((block.task.id,)),
                  rect: blockFrame(
                    block.span,
                    block.share,
                    scale: scale,
                    dayWidth: dayWidth,
                    metrics: metrics,
                  ).translate(metrics.hairline, 0),
                  child: FocusPlace(place, child: grid.blockBuilder(block)),
                ),
              if (hasLine)
                NowLine(top: metrics.snap(minuteTop(minute.toDouble(), scale))),
            ],
          );
        },
      ),
    );
  }
}
