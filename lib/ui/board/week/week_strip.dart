import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/week/day_tab.dart';
import 'package:terminasks/ui/board/week/week_arrow.dart';
import 'package:terminasks/ui/board/week/week_layout.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The week of the open day: its seven tabs, between the buttons of the week
/// before and after.
class WeekStrip extends StatelessWidget {
  /// Creates the strip of the week of [openDay].
  const WeekStrip({
    required this.openDay,
    required this.today,
    required this.marks,
    required this.onOpen,
    this.isCompact = false,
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

  /// Whether the names of the weekdays are left out, to take less room.
  final bool isCompact;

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
          _Marker(
            // Another one of these is another marker, which does not slide
            // from where the old one was.
            key: ValueKey((monday, todayIndex, isCompact)),
            place: layout.tabs[days.indexOf(openDay)],
          ),
          _Placed(
            layout.previous,
            child: WeekArrow.previous(
              key: const ValueKey('weekPrevious'),
              onPressed: () => _openAway(-DateTime.daysPerWeek),
            ),
          ),
          for (final (index, day) in days.indexed)
            _Placed(
              layout.tabs[index],
              child: DayTab(
                // By the day: a tab does not keep the hover of another week.
                key: ValueKey(day),
                day: day,
                mark: marks[day],
                isOpen: day == openDay,
                isToday: day == today,
                isCompact: isCompact,
                onPressed: () => onOpen(day),
              ),
            ),
          _Placed(
            layout.next,
            child: WeekArrow.next(
              key: const ValueKey('weekNext'),
              onPressed: () => _openAway(DateTime.daysPerWeek),
            ),
          ),
        ],
      ),
    );
  }

  /// Asks for the day that is [count] days from the open one.
  void _openAway(int count) => onOpen(openDay.addDays(count));
}

/// A box of the strip in its place, as high as the strip.
class _Placed extends StatelessWidget {
  const _Placed(this.place, {required this.child});

  final WeekPlace place;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: place.left,
      width: place.width,
      top: 0,
      bottom: 0,
      child: child,
    );
  }
}

/// The ground of the accent behind the open tab, which slides to another one.
class _Marker extends StatelessWidget {
  const _Marker({required this.place, super.key});

  static const double _radius = 4;

  final WeekPlace place;

  @override
  Widget build(BuildContext context) {
    final theme = TerminalTheme.of(context);
    return AnimatedPositioned(
      duration: theme.motion.dayIndicator,
      curve: theme.motion.glide,
      left: place.left,
      width: place.width,
      top: 0,
      bottom: 0,
      child: DecoratedBox(
        key: const ValueKey('dayIndicator'),
        decoration: BoxDecoration(
          color: theme.colors.accent,
          borderRadius: BorderRadius.circular(_radius),
        ),
      ),
    );
  }
}
