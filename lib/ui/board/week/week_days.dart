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
class WeekDays extends StatelessWidget {
  /// Creates the tabs of [days], in the places of [layout].
  const WeekDays({
    required this.days,
    required this.layout,
    required this.openDay,
    required this.todayIndex,
    required this.marks,
    required this.pulse,
    required this.isCompact,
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

  /// Asks for a day of the week.
  final ValueChanged<Day> onOpen;

  @override
  Widget build(BuildContext context) {
    final motion = TerminalTheme.of(context).motion;
    final monday = days.first;
    return Entrance(
      cue: monday,
      duration: motion.weekIn,
      curve: motion.glide,
      builder: (way, before) => SlidingFade(
        way: way,
        from: Offset(
          before != null && before.isAfter(monday) ? -_wayIn : _wayIn,
          0,
        ),
        child: Stack(
          children: [
            WeekMarker(
              // Another one of these is another marker, which does not slide
              // from where the old one was.
              key: ValueKey((monday, todayIndex, isCompact)),
              place: layout.tabs[days.indexOf(openDay)],
            ),
            for (final (index, day) in days.indexed)
              WeekBox(
                layout.tabs[index],
                child: MotionPlace(
                  name: placeOfDay(day),
                  child: TabJump(
                    day: day,
                    pulse: pulse,
                    child: ShownWhole(
                      child: DayTab(
                        day: day,
                        mark: marks[day],
                        isOpen: day == openDay,
                        isToday: index == todayIndex,
                        isCompact: isCompact,
                        onPressed: () => onOpen(day),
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
