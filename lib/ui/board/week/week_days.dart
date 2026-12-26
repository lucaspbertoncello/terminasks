import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/board/week/day_tab.dart';
import 'package:terminasks/ui/board/week/tab_jump.dart';
import 'package:terminasks/ui/board/week/week_box.dart';
import 'package:terminasks/ui/board/week/week_layout.dart';
import 'package:terminasks/ui/board/week/week_marker.dart';
import 'package:terminasks/ui/board/week/week_places.dart';
import 'package:terminasks/ui/shared/motion/entrance.dart';
import 'package:terminasks/ui/shared/motion/motion_place.dart';
import 'package:terminasks/ui/shared/motion/sliding_fade.dart';
import 'package:terminasks/ui/shared/scroll/shown_whole.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The tabs of the seven days of a week, with the marker behind the open one.
/// The ones of another week come in from its side.
class WeekDays extends StatefulWidget {
  /// Creates the tabs of [days], in the places of [layout].
  const WeekDays({
    required this.days,
    required this.layout,
    required this.openDay,
    required this.todayIndex,
    required this.marks,
    required this.pulse,
    required this.isCompact,
    required this.isTurning,
    required this.onOpen,
    super.key,
  });

  // From how far the tabs of another week come.
  static const double _wayIn = 18;

  /// The days of the week, from Monday.
  final List<Day> days;

  /// Where each tab is.
  final WeekLayout layout;

  /// The day on the screen, which is one of [days].
  final Day openDay;

  /// Which of [days] is today, from 0 to 6; null when none is.
  final int? todayIndex;

  /// What is open on each day; the days with nothing open may be left out.
  final Map<Day, DayMark> marks;

  /// The last jump of a tab, to show where a task went; null without any.
  final DayPulse? pulse;

  /// Whether the names of the weekdays are left out.
  final bool isCompact;

  /// Whether the day is turning: the new today brings the tabs in too, also
  /// when it is of the same week.
  final bool isTurning;

  /// Asks for a day of the week.
  final ValueChanged<Day> onOpen;

  @override
  State<WeekDays> createState() => _WeekDaysState();
}

class _WeekDaysState extends State<WeekDays> {
  // How many times the tabs came in, and whether the last time was for a day
  // after the one that was open.
  int _entrances = 0;
  bool _isLater = true;

  @override
  void didUpdateWidget(WeekDays oldWidget) {
    super.didUpdateWidget(oldWidget);
    final WeekDays(:days, :openDay, :todayIndex, :isTurning) = widget;
    final before = oldWidget.openDay;
    if (openDay == before) {
      return;
    }
    final isTurnedTo = isTurning && days.indexOf(openDay) == todayIndex;
    if (isTurnedTo || openDay.weekStart != before.weekStart) {
      _entrances++;
      _isLater = openDay.isAfter(before);
    }
  }

  @override
  Widget build(BuildContext context) {
    final WeekDays(:days, :layout, :openDay, :todayIndex, :isCompact) = widget;
    final motion = TerminalTheme.of(context).motion;
    return Entrance(
      cue: _entrances,
      duration: motion.weekIn,
      curve: motion.glide,
      builder: (way, _) => SlidingFade(
        way: way,
        from: Offset(_isLater ? WeekDays._wayIn : -WeekDays._wayIn, 0),
        child: Stack(
          children: [
            WeekMarker(
              // Another one of these is another marker, which does not slide
              // from where the old one was.
              key: ValueKey((days.first, todayIndex, isCompact)),
              place: layout.tabs[days.indexOf(openDay)],
            ),
            for (final (index, day) in days.indexed)
              WeekBox(
                layout.tabs[index],
                child: MotionPlace(
                  name: placeOfDay(day),
                  child: TabJump(
                    day: day,
                    pulse: widget.pulse,
                    child: ShownWhole(
                      child: DayTab(
                        day: day,
                        mark: widget.marks[day],
                        isOpen: day == openDay,
                        isToday: index == todayIndex,
                        isCompact: isCompact,
                        onPressed: () => widget.onOpen(day),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
