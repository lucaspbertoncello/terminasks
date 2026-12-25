import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/spoken_day.dart';
import 'package:terminasks/ui/shared/button/arrow_button.dart';
import 'package:terminasks/ui/shared/glyph/terminal_glyph_shape.dart';
import 'package:terminasks/ui/shared/month_grid/month_grid.dart';
import 'package:terminasks/ui/shared/month_grid/month_head.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The calendar of the board: a month, with a dot on each day that has
/// something open. It fills the list that hangs from the date.
class MonthCalendar extends StatelessWidget {
  /// Creates the calendar of the month of [month].
  const MonthCalendar({
    required this.month,
    required this.openDay,
    required this.today,
    required this.marks,
    required this.dayFocus,
    required this.onMonth,
    required this.onOpen,
    super.key,
  });

  // The width of the list, and what stays at its sides, in characters.
  static const double _characters = 34;
  static const double _side = 1.2;

  static const double _top = 10;
  static const double _bottom = 12;

  static const String _name = 'Escolher data';

  /// Any day of the month that shows.
  final Day month;

  /// The day on the screen.
  final Day openDay;

  /// The day of today.
  final Day today;

  /// What is open and late on each day; the days with nothing may be left out.
  final Map<Day, DayMark> marks;

  /// The focus of the cell of [openDay].
  final FocusNode dayFocus;

  /// Asks for another month, by its first day.
  final ValueChanged<Day> onMonth;

  /// Asks to open a day.
  final ValueChanged<Day> onOpen;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    final character = metrics.bodyCharacter;
    final side = metrics.snap(_side * character);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.dialog,
      label: _name,
      child: Container(
        // The border of the list is the rest of its width.
        width: metrics.snap(_characters * character) - 2 * metrics.hairline,
        padding: EdgeInsets.fromLTRB(
          side,
          metrics.snap(_top),
          side,
          metrics.snap(_bottom),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MonthHead(
              month: month,
              previous: _MonthArrow(
                TerminalGlyphShape.previous,
                label: previousMonthLabel,
                onPressed: () =>
                    onMonth(month.monthStart.addDays(-1).monthStart),
              ),
              next: _MonthArrow(
                TerminalGlyphShape.next,
                label: nextMonthLabel,
                onPressed: () => onMonth(month.monthEnd.addDays(1)),
              ),
            ),
            MonthGrid(
              month: month,
              chosen: openDay,
              today: today,
              labelOf: (day) => monthDayLabel(day, marks[day]),
              onChoose: onOpen,
              dotOf: (day) => switch (marks[day]) {
                null => null,
                (openCount: _, lateCount: 0) => colors.fg3,
                _ => colors.red,
              },
              focusOf: (day) => day == openDay ? dayFocus : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// A triangle that changes the month, and keeps the focus after a click, as a
/// button of a browser does.
class _MonthArrow extends StatefulWidget {
  const _MonthArrow(this.shape, {required this.label, required this.onPressed});

  final TerminalGlyphShape shape;
  final String label;
  final VoidCallback onPressed;

  @override
  State<_MonthArrow> createState() => _MonthArrowState();
}

class _MonthArrowState extends State<_MonthArrow> {
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ArrowButton.drawn(
      widget.shape,
      semanticLabel: widget.label,
      focusNode: _focus,
      onPressed: () {
        _focus.requestFocus();
        widget.onPressed();
      },
    );
  }
}
