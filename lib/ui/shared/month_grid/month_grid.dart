import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/month_days.dart';
import 'package:terminasks/ui/shared/month_grid/month_day_cell.dart';
import 'package:terminasks/ui/shared/whole_columns/whole_columns.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The days of a month in weeks that start on Monday, under the names of the
/// weekdays. It takes the whole width that it is given.
class MonthGrid extends StatelessWidget {
  /// Creates the grid of the month of [month].
  const MonthGrid({
    required this.month,
    required this.chosen,
    required this.today,
    required this.labelOf,
    required this.onChoose,
    this.dotOf,
    this.focusOf,
    super.key,
  });

  static const double _gap = 2;

  /// Any day of the month that shows.
  final Day month;

  /// The day that is chosen, which may be in another month.
  final Day chosen;

  /// The day in which the app is.
  final Day today;

  /// What the screen reader says of a day.
  final String Function(Day day) labelOf;

  /// Hears the day that is pressed.
  final ValueChanged<Day> onChoose;

  /// The color of the dot of a day; null when it has none.
  final Color? Function(Day day)? dotOf;

  /// The focus of a day, when somebody else needs to give it.
  final FocusNode? Function(Day day)? focusOf;

  @override
  Widget build(BuildContext context) {
    final gap = TerminalTheme.of(context).metrics.snap(_gap);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Each day already says its own name.
        ExcludeSemantics(
          child: _Row([
            for (var index = 0; index < DateTime.daysPerWeek; index++)
              _Weekday(index, key: ValueKey('weekday:$index')),
          ]),
        ),
        for (final (index, week) in _weeks().indexed) ...[
          if (index > 0) SizedBox(height: gap),
          _Row([for (final day in week) _Cell(this, day)]),
        ],
      ],
    );
  }

  /// The days week by week, with nothing in the cells that are of no day.
  List<List<Day?>> _weeks() {
    final (:blanks, :days) = monthDays(month);
    const length = DateTime.daysPerWeek;
    return [
      for (var first = -blanks; first < days.length; first += length)
        [
          for (var at = first; at < first + length; at++)
            at < 0 ? null : days.elementAtOrNull(at),
        ],
    ];
  }
}

/// Seven cells side by side: a week, or the names over all of them.
class _Row extends StatelessWidget {
  const _Row(this.cells);

  static final List<double> _shares = List.filled(DateTime.daysPerWeek, 1);

  final List<Widget> cells;

  @override
  Widget build(BuildContext context) {
    return WholeColumns(shares: _shares, gap: MonthGrid._gap, children: cells);
  }
}

/// The cell of a day of [grid], or an empty one.
class _Cell extends StatelessWidget {
  const _Cell(this.grid, this.day);

  final MonthGrid grid;
  final Day? day;

  @override
  Widget build(BuildContext context) {
    final day = this.day;
    if (day == null) {
      return const SizedBox.shrink();
    }
    return MonthDayCell(
      day,
      key: ValueKey('day:${day.code}'),
      isChosen: day == grid.chosen,
      isToday: day == grid.today,
      semanticLabel: grid.labelOf(day),
      dot: grid.dotOf?.call(day),
      focusNode: grid.focusOf?.call(day),
      onPressed: () => grid.onChoose(day),
    );
  }
}

/// The name of a weekday, over its column.
class _Weekday extends StatelessWidget {
  const _Weekday(this.index, {super.key});

  static const double _height = 32;
  static const double _top = 6;

  /// From 0, Monday.
  final int index;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :typography) = TerminalTheme.of(
      context,
    );
    return SizedBox(
      height: metrics.snap(_height),
      child: Padding(
        padding: EdgeInsets.only(top: metrics.snap(_top)),
        child: Text(
          weekdayShort(DateTime.monday + index),
          softWrap: false,
          textAlign: TextAlign.center,
          style: typography.small.copyWith(color: colors.fg3),
        ),
      ),
    );
  }
}
