import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/focus/new_task_focus_provider.dart';

import '../support/input/has_focus.dart';
import '../support/input/is_with_frame.dart';
import '../support/input/press_tab.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_calendar.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';

void main() {
  testWidgets('a day changed by a button leaves the focus on it, though it '
      'closes the calendar', (tester) async {
    final container = await pumpDay(tester);
    container.read(openDayProvider.notifier).open(Day(2026, 12, 23));
    await settleLayer(tester);
    await clickOnDate(tester);
    final today = find.byKey(const ValueKey('todayButton'));
    for (var tab = 0; tab < 100 && !hasFocus(tester, today); tab++) {
      await pressTab(tester);
    }
    expect(hasFocus(tester, today), isTrue);
    expect(calendarPanel, findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);

    expect(calendarPanel, findsNothing);
    expect(hasFocus(tester, today), isTrue);
  }, variant: onWindows);

  testWidgets('a calendar that has the focus as it closes does not give it to '
      'who had it on the way', (tester) async {
    final container = await pumpDay(tester);
    await clickOnDate(tester);
    final day = FocusManager.instance.primaryFocus!;
    container.read(newTaskFocusProvider).requestFocus();
    await tester.pump();
    day.requestFocus();
    await tester.pump();

    container.read(openDayProvider.notifier).open(Day(2026, 12, 23));
    await settleLayer(tester);

    expect(calendarPanel, findsNothing);
    expect(isWithFrame(), isTrue);
  }, variant: onWindows);
}
