import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../../support/database/routine_form_scene.dart';
import '../../support/input/click_on.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_calendar.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_week.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';
import '../../support/tasks/sample_task.dart';

const List<String> _titles = ['Regar as plantas'];

/// The dot of [day] in the calendar.
Finder _calendarDot(Day day) {
  return find.descendant(
    of: calendarDay(day),
    matching: find.byKey(const ValueKey('dot')),
  );
}

void main() {
  testWidgets('completed today, it goes to feito, and tomorrow it is still to '
      'do', (tester) async {
    await pumpDay(tester, parts: [samplePart()], categories: [waterCategory]);
    expect(cardTitles(tester, status: TaskStatus.todo), _titles);

    await clickOn(tester, cardPart(todayRoutineId, 'box'));
    await settleLayer(tester);

    expect(cardTitles(tester, status: TaskStatus.todo), isEmpty);
    expect(cardTitles(tester, status: TaskStatus.done), _titles);
    await openDayTab(tester, Day(2026, 12, 25));
    expect(cardTitles(tester, status: TaskStatus.todo), _titles);
    expect(cardTitles(tester, status: TaskStatus.done), isEmpty);
  }, variant: onWindows);

  testWidgets('in the calendar, a day that has only routines has no dot', (
    tester,
  ) async {
    await pumpDay(
      tester,
      tasks: [sampleTask().copyWith(day: Day(2026, 12, 29))],
      parts: [samplePart()],
      categories: [waterCategory],
    );

    await clickOnDate(tester);

    expect(_calendarDot(Day(2026, 12, 28)), findsNothing);
    expect(_calendarDot(Day(2026, 12, 29)), findsOneWidget);
  }, variant: onWindows);
}
