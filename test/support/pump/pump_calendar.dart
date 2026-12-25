import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../input/click_on.dart';
import 'pump_day.dart';

/// The box of the calendar of the board.
final Finder calendarPanel = find.byKey(const ValueKey('calendar'));

/// The date of the board, which opens the calendar.
final Finder boardDate = find.byKey(const ValueKey('date'));

/// The part of the calendar with the key [name].
Finder calendarPart(String name) {
  return find.descendant(
    of: calendarPanel,
    matching: find.byKey(ValueKey(name)),
  );
}

/// The cell of [day] in the calendar.
Finder calendarDay(Day day) => calendarPart('day:${day.code}');

/// Clicks on the date and waits for the calendar and its dots.
Future<void> clickOnDate(WidgetTester tester) async {
  await clickOn(tester, boardDate);
  await settleCalendar(tester);
}

/// Lets the calendar end its movement and the database answer.
Future<void> settleCalendar(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await waitForDatabase(tester);
}
