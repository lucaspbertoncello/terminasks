import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/shared/motion/motion_places.dart';

import 'pump_themed.dart';
import 'pump_week.dart';

/// The first day of the week that was measured.
final Day measuredMonday = measuredDay.weekStart;

/// The last day of the week that was measured.
final Day measuredSunday = measuredMonday.addDays(6);

/// Too narrow for the strip without the names, which takes 380 px.
const double tightRoom = 300;

/// Shows the strip of [openDay], without the names, in a room of [width] that
/// starts 20 px from the left side of the screen.
Future<void> pumpTightWeek(
  WidgetTester tester, {
  required Day openDay,
  double width = tightRoom,
  bool isMotionReduced = false,
}) {
  return pumpThemed(
    tester,
    MotionPlaces(
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: measuredWeek(
            openDay: openDay,
            isCompact: true,
            maxWidth: width,
          ),
        ),
      ),
    ),
    isMotionReduced: isMotionReduced,
  );
}

/// Where the [part] of the strip is, as `weekNext`.
Rect weekPlace(WidgetTester tester, String part) {
  return tester.getRect(weekPart(part));
}

/// Where the tab of [day] is.
Rect tabPlace(WidgetTester tester, Day day) {
  return weekPlace(tester, 'day:${day.code}');
}

/// Expects the tab of [day] and the ring of its focus to be whole between the
/// two buttons, 28 px wide, at the sides of a strip of [width].
void expectDayInSight(
  WidgetTester tester,
  Day day, {
  double width = tightRoom,
}) {
  final tab = tabPlace(tester, day);
  expect(tab.left, greaterThanOrEqualTo(20 + 28 + 4));
  expect(tab.right, lessThanOrEqualTo(20 + width - 28 - 4));
}
