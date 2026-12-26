import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../support/input/click_on.dart';
import '../support/input/press_character.dart';
import '../support/motion/day_scene.dart';
import '../support/motion/moving_card.dart';
import '../support/motion/trip_scene.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_calendar.dart';
import '../support/pump/pump_cards.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';
import '../support/pump/pump_week.dart';

const Duration _whole = Duration(seconds: 1);
const Duration _repeat = Duration(milliseconds: 30);

void main() {
  testWidgets('] and, 60 ms later, [ end on the first day, with its cards '
      'whole and in their places', (tester) async {
    final container = await pumpTwoDays(tester);
    final places = [
      for (final id in ['old0', 'old1']) slotOf(tester, id),
    ];

    await pressCharacter(tester, ']');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await pressCharacter(tester, '[');
    await tester.pump();
    await tester.pump(dayInDelay);
    await tester.pump(_whole);

    expect(container.read(openDayProvider), today);
    for (final (index, id) in ['old0', 'old1'].indexed) {
      expectAtRest(tester, id);
      expect(tester.getRect(cardPart(id)), places[index]);
    }
    expect(cardPart('new0'), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
  }, variant: onWindows);

  testWidgets('] held for ten days ends on the tenth, with nothing moving', (
    tester,
  ) async {
    final container = await pumpDay(
      tester,
      tasks: [
        for (var index = 0; index <= 10; index++)
          ...tasksOn(today.addDays(index), TaskStatus.todo, 2, 'day$index-'),
      ],
    );
    final last = today.addDays(10);
    const key = LogicalKeyboardKey.bracketRight;

    await tester.sendKeyDownEvent(key, character: ']');
    for (var repeat = 1; repeat < 10; repeat++) {
      await tester.pump(_repeat);
      await tester.sendKeyRepeatEvent(key, character: ']');
    }
    await tester.sendKeyUpEvent(key);
    await waitForDatabase(tester);
    await tester.pump(dayInDelay);
    await tester.pump(_whole);

    expect(container.read(openDayProvider), last);
    expect(cardPart('day9-0'), findsNothing);
    expectAllAtRest(tester, ['day10-0', 'day10-1']);
    await tester.pump(const Duration(milliseconds: 1));
    expect(tester.hasRunningAnimations, isFalse);
  }, variant: onWindows);

  testWidgets('a task that the form creates for tomorrow makes the tab of '
      'tomorrow go up and come back', (tester) async {
    await pumpDay(tester);
    final tab = weekPart('day:${friday.code}');
    final rest = tester.getRect(tab);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');
    await clickOnForm(tester, 'dayField');
    await settleLayer(tester);
    await clickOn(tester, calendarDay(friday));
    await settleLayer(tester);
    // On the field of the day, Enter opens the calendar again.
    await clickOn(tester, formPart('titleField'));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await waitForDatabase(tester);
    var highest = rest.top;
    for (var step = 0; step < 50; step++) {
      await tester.pump(const Duration(milliseconds: 20));
      final top = tester.getRect(tab).top;
      highest = top < highest ? top : highest;
    }

    expect(formBox, findsNothing);
    expect(highest, lessThan(rest.top - 3));
    expect(tester.getRect(tab), rest);
    await tester.pump(const Duration(seconds: 4));
  }, variant: onWindows);
}
