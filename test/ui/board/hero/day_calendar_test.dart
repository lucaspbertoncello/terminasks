import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/week/day_tab.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/input/click_on.dart';
import '../../../support/pump/pump_calendar.dart';
import '../../../support/pump/pump_day.dart';

final Day _christmas = Day(2026, 12, 25);

void main() {
  testWidgets('a click on the date opens it, and another one closes it', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    expect(calendarPanel, findsNothing);

    await clickOnDate(tester);
    expect(calendarPanel, findsOneWidget);
    expect(container.read(openLayerProvider), isA<MonthCalendarLayer>());
    expect(tester.getSemantics(boardDate), isSemantics(isExpanded: true));

    await clickOnDate(tester);
    expect(calendarPanel, findsNothing);
    expect(container.read(openLayerProvider), isNull);
  });

  testWidgets('it hangs 4 px below the date and 4 px inside it', (
    tester,
  ) async {
    await pumpDay(tester);

    await clickOnDate(tester);

    final date = tester.getRect(boardDate);
    final box = tester.getRect(calendarPanel);
    expect(box.top, date.bottom + 4);
    expect(box.left, date.left + 4);
    expect(box.width, 306);
  });

  testWidgets('with another day open, today is still the green one', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    container.read(openDayProvider.notifier).open(Day(2026, 12, 23));
    await waitForDatabase(tester);

    await clickOnDate(tester);

    final number = find.descendant(
      of: calendarDay(Day(2026, 12, 24)),
      matching: find.text('24'),
    );
    final style = tester.renderObject<RenderParagraph>(number).text.style;
    expect(style?.color, clayPalette(Tone.dark).green);
    expect(style?.fontWeight, FontWeight.w700);
  });

  testWidgets('choosing a day opens it and closes the calendar', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    await clickOnDate(tester);

    await clickOn(tester, calendarDay(_christmas));
    await settleCalendar(tester);

    expect(container.read(openDayProvider), _christmas);
    expect(calendarPanel, findsNothing);
  });

  testWidgets('choosing the open day closes it too', (tester) async {
    final container = await pumpDay(tester);
    await clickOnDate(tester);

    await clickOn(tester, calendarDay(Day(2026, 12, 24)));
    await settleCalendar(tester);

    expect(calendarPanel, findsNothing);
    expect(container.read(openLayerProvider), isNull);
  });

  testWidgets('Esc closes it, and the day stays', (tester) async {
    final container = await pumpDay(tester);
    await clickOnDate(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleCalendar(tester);

    expect(calendarPanel, findsNothing);
    expect(container.read(openDayProvider), Day(2026, 12, 24));
  });

  testWidgets('a click outside closes it and still lands where it fell', (
    tester,
  ) async {
    final container = await pumpDay(tester);
    await clickOnDate(tester);
    final tab = find.descendant(
      of: find.byType(DayTab),
      matching: find.text('26'),
    );

    await clickOn(tester, tab);
    await settleCalendar(tester);

    expect(calendarPanel, findsNothing);
    expect(container.read(openDayProvider), Day(2026, 12, 26));
  });

  testWidgets('another way of changing the day closes it', (tester) async {
    final container = await pumpDay(tester);
    await clickOnDate(tester);

    container.read(openDayProvider.notifier).open(_christmas);
    await settleCalendar(tester);

    expect(calendarPanel, findsNothing);
    expect(container.read(openLayerProvider), isNull);
  });

  testWidgets('a change of day closes no other layer', (tester) async {
    final container = await pumpDay(tester);
    container.read(openLayerProvider.notifier).open(const HelpLayer());

    container.read(openDayProvider.notifier).open(_christmas);
    await settleCalendar(tester);

    expect(container.read(openLayerProvider), isA<HelpLayer>());
  });

  testWidgets('another size of the window leaves it where it is', (
    tester,
  ) async {
    await pumpDay(tester);
    await clickOnDate(tester);
    final place = tester.getRect(calendarPanel);

    tester.view.physicalSize = const Size(1600, 900);
    await settleCalendar(tester);

    expect(tester.getRect(calendarPanel), place);
  });
}
