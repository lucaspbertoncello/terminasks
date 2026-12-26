import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/board/week/week_arrow.dart';
import 'package:terminasks/ui/board/week/week_box.dart';
import 'package:terminasks/ui/board/week/week_days.dart';
import 'package:terminasks/ui/board/week/week_layout.dart';
import 'package:terminasks/ui/board/week/week_places.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The week of the open day: its seven tabs, between the buttons of the week
/// before and after. The tabs of another week come in from its side.
class WeekStrip extends StatelessWidget {
  /// Creates the strip of the week of [openDay].
  const WeekStrip({
    required this.openDay,
    required this.today,
    required this.marks,
    required this.onOpen,
    this.pulse,
    this.isCompact = false,
    this.isTurning = false,
    super.key,
  });

  /// The day on the screen.
  final Day openDay;

  /// The day of today, which has a star when it is in the week.
  final Day today;

  /// What is open on each day; the days with nothing open may be left out.
  final Map<Day, DayMark> marks;

  /// Asks for a day, of this week or of another.
  final ValueChanged<Day> onOpen;

  /// The last jump of a tab, to show where a task went; null without any.
  final DayPulse? pulse;

  /// Whether the names of the weekdays are left out, to take less room.
  final bool isCompact;

  /// Whether the day is turning: then the tabs also come in for the new today
  /// when it is of the same week.
  final bool isTurning;

  /// How wide the strip is drawn, with or without today in its week.
  static double width(
    TerminalMetrics metrics, {
    required bool hasToday,
    required bool isCompact,
  }) {
    // Where today is in the week does not change the width.
    return WeekLayout(
      metrics,
      todayIndex: hasToday ? 0 : null,
      isCompact: isCompact,
    ).width;
  }

  @override
  Widget build(BuildContext context) {
    final metrics = TerminalTheme.of(context).metrics;
    final monday = openDay.weekStart;
    final days = [
      for (var index = 0; index < DateTime.daysPerWeek; index++)
        monday.addDays(index),
    ];
    final todayIndex = days.contains(today) ? days.indexOf(today) : null;
    final layout = WeekLayout(
      metrics,
      todayIndex: todayIndex,
      isCompact: isCompact,
    );
    return SizedBox(
      width: layout.width,
      height: metrics.snap(WeekLayout.height),
      child: Stack(
        children: [
          WeekBox(
            layout.previous,
            child: MotionPlace(
              name: previousWeekPlace,
              child: WeekArrow.previous(
                key: const ValueKey('weekPrevious'),
                onPressed: () => _openAway(-DateTime.daysPerWeek),
              ),
            ),
          ),
          Positioned.fill(
            child: WeekDays(
              days: days,
              layout: layout,
              openDay: openDay,
              todayIndex: todayIndex,
              marks: marks,
              pulse: pulse,
              isCompact: isCompact,
              isTurning: isTurning,
              onOpen: onOpen,
            ),
          ),
          WeekBox(
            layout.next,
            child: MotionPlace(
              name: nextWeekPlace,
              child: WeekArrow.next(
                key: const ValueKey('weekNext'),
                onPressed: () => _openAway(DateTime.daysPerWeek),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Asks for the day that is [count] days from the open one.
  void _openAway(int count) => onOpen(openDay.addDays(count));
}
