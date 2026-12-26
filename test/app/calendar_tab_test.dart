import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_tab.dart';
import '../support/motion/trip_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_calendar.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_filter_bar.dart';
import '../support/tasks/tasks_in_a_row.dart';

/// What Tab goes through, from the date to the first filter.
final List<Finder> _places = [
  boardDate,
  calendarPart('previous'),
  calendarPart('next'),
  for (var day = 1; day <= 31; day++) calendarDay(Day(2026, 12, day)),
  filterButton(FilterFacet.category),
];

/// Opens the calendar over a first column full of cards. The focus is on the
/// open day.
Future<ProviderContainer> _open(WidgetTester tester) async {
  final container = await pumpDay(
    tester,
    tasks: tasksInARow(TaskStatus.todo, 8),
  );
  await clickOnDate(tester);
  expect(hasFocus(tester, calendarDay(Day(2026, 12, 24))), isTrue);
  return container;
}

/// Expects the focus to go through [places] by [press], and by no card.
Future<void> _expectWay(
  WidgetTester tester,
  ProviderContainer container,
  Iterable<Finder> places,
  Future<void> Function() press,
) async {
  for (final place in places) {
    await press();
    expect(hasFocus(tester, place), isTrue, reason: '$place');
    expect(container.selected, isNull);
  }
}

void main() {
  testWidgets('Tab follows the days of the calendar, and then goes to the '
      'filters', (tester) async {
    final container = await _open(tester);

    await _expectWay(
      tester,
      container,
      // After the date, the two arrows and the days until the open one.
      _places.skip(3 + 24),
      () => pressTab(tester),
    );
  }, variant: onWindows);

  testWidgets('Shift+Tab goes back from the filters through all the days to '
      'the date', (tester) async {
    final container = await _open(tester);
    while (!hasFocus(tester, _places.last)) {
      await pressTab(tester);
    }

    await _expectWay(tester, container, _places.reversed.skip(1), () async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
      await pressTab(tester);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    });
  }, variant: onWindows);
}
