import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/day_marks.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/week/week_strip.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

import '../input/click_on.dart';
import '../look/today_scene.dart';
import '../oracle/measured_moment.dart';
import 'pump_layers.dart';
import 'pump_themed.dart';

/// The day on which today's app was measured, a Thursday.
final Day measuredDay = Day.of(measuredMoment);

/// The marks of the week that was measured.
Map<Day, DayMark> measuredMarks() => dayMarks(todayScene().tasks);

/// The strip as it was measured, with [openDay] open, in a room of [maxWidth],
/// and [isTurning] while the day turns.
WeekStrip measuredWeek({
  Day? openDay,
  Day? today,
  Map<Day, DayMark>? marks,
  bool isCompact = false,
  bool isTurning = false,
  double maxWidth = double.infinity,
  ValueChanged<Day>? onOpen,
}) {
  return WeekStrip(
    openDay: openDay ?? measuredDay,
    today: today ?? measuredDay,
    marks: marks ?? measuredMarks(),
    isCompact: isCompact,
    isTurning: isTurning,
    maxWidth: maxWidth,
    onOpen: onOpen ?? (_) {},
  );
}

/// The part of the strip with this [name], as `day:2026-12-24` or `weekNext`.
Finder weekPart(String name) => find.byKey(ValueKey(name));

/// The dot in the tab of [day].
Finder dayDot(Day day) {
  return find.descendant(
    of: weekPart('day:${day.code}'),
    matching: find.byKey(const ValueKey('dot')),
  );
}

/// Clicks on the tab of [day] in the app, and waits for its board.
Future<void> openDayTab(WidgetTester tester, Day day) async {
  await clickOn(tester, weekPart('day:${day.code}'));
  await settleLayer(tester);
}

/// The measures of a screen with one physical pixel in each logical one.
final TerminalMetrics plainMetrics = TerminalThemeData(
  tone: Tone.dark,
  font: AppFont.geist,
  pixelRatio: 1,
  isMotionReduced: false,
).metrics;

/// Shows [strip] in the corner of the screen.
Future<void> pumpWeek(
  WidgetTester tester,
  Widget strip, {
  double pixelRatio = 1,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    Align(alignment: Alignment.topLeft, child: strip),
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
}
