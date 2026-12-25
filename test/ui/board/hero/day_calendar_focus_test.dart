import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../../../support/input/click_on.dart';
import '../../../support/input/focus_ring.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/pump/pump_calendar.dart';
import '../../../support/pump/pump_day.dart';

Finder _focusable(Finder part) {
  return find.descendant(
    of: part,
    matching: find.byType(FocusableActionDetector),
  );
}

void main() {
  testWidgets('it opens on the month of the open day, with the focus on it', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    final day = Day(2026, 11, 15);
    container.read(openDayProvider.notifier).open(day);
    await waitForDatabase(tester);

    await clickOnDate(tester);

    expect(find.text('novembro de 2026'), findsWidgets);
    expect(hasFocus(tester, _focusable(calendarDay(day))), isTrue);
    // Opened by the mouse, there is no ring to show.
    expect(focusRing, findsNothing);
  });

  testWidgets('the focus stays on the arrow that changes the month', (
    tester,
  ) async {
    await pumpDay(tester);
    await clickOnDate(tester);

    await clickOn(tester, calendarPart('next'));
    await settleCalendar(tester);
    expect(calendarDay(Day(2027, 1, 1)), findsOneWidget);
    expect(hasFocus(tester, _focusable(calendarPart('next'))), isTrue);

    await clickOn(tester, calendarPart('previous'));
    await settleCalendar(tester);
    await clickOn(tester, calendarPart('previous'));
    await settleCalendar(tester);
    expect(calendarDay(Day(2026, 11, 1)), findsOneWidget);
    expect(hasFocus(tester, _focusable(calendarPart('previous'))), isTrue);
  });

  testWidgets('Enter on the focused day opens it', (tester) async {
    final container = await pumpDay(tester);
    final day = Day(2026, 12, 24);
    await clickOnDate(tester);
    expect(hasFocus(tester, _focusable(calendarDay(day))), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleCalendar(tester);

    expect(container.read(openDayProvider), day);
    expect(calendarPanel, findsNothing);
  });

  testWidgets('it comes from 6 px above, a little smaller, in 240 ms, and '
      'leaves at once', (tester) async {
    await pumpDay(tester);
    await clickOn(tester, boardDate);
    await tester.pump();
    final start = tester.getRect(calendarPanel);

    await tester.pump(const Duration(milliseconds: 60));
    final middle = tester.getRect(calendarPanel);
    await tester.pump(const Duration(milliseconds: 181));
    final end = tester.getRect(calendarPanel);

    expect(start.width, moreOrLessEquals(end.width * 0.98));
    // The middle of the box, which the scale does not move.
    expect(start.center.dy, moreOrLessEquals(end.center.dy - 6));
    // A quarter into the 240 ms, `glide` still has about 1 px to go. A time
    // of 160 ms would leave less than half of it.
    expect(
      end.center.dy - middle.center.dy,
      moreOrLessEquals(1.05, epsilon: 0.1),
    );
    expect(end.width, 306);

    await clickOn(tester, boardDate);
    await tester.pump();
    expect(calendarPanel, findsNothing);
  });

  testWidgets('with less motion, it is in its place at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpDay(tester);

    await clickOn(tester, boardDate);
    await tester.pump();

    expect(tester.getRect(calendarPanel).width, 306);
    expect(
      tester.getRect(calendarPanel).top,
      tester.getRect(boardDate).bottom + 4,
    );
  });
}
