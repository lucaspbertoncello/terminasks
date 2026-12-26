import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/oracle/layout_expectations.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

final Finder _calendar = formPart('calendar');

/// Goes from the title to the button of the day.
Future<void> _tabToDay(WidgetTester tester) async {
  // Past the description and the note.
  for (var press = 0; press < 3; press++) {
    await pressTab(tester);
  }
}

void main() {
  testWidgets('it opens on the month of the chosen day', (tester) async {
    final form = newForm().copyWith(day: Day(2027, 2, 10));
    await pumpTaskForm(tester, form: form);

    await clickOnForm(tester, 'dayField');

    expect(find.text('fevereiro de 2027'), findsOneWidget);
    expect(formPart('day:2027-02-10'), findsOneWidget);
    expect(formPart('day:2027-02-28'), findsOneWidget);
    expect(formPart('day:2027-03-01'), findsNothing);
  }, variant: onWindows);

  testWidgets('the arrows of the head change the month and nothing else, and '
      'it opens again on the month of the day', (tester) async {
    final shown = await pumpTaskForm(tester);
    await clickOnForm(tester, 'dayField');

    await clickOnForm(tester, 'next');
    expect(find.text('janeiro de 2027'), findsOneWidget);
    await clickOnForm(tester, 'previous');
    await clickOnForm(tester, 'previous');
    expect(find.text('novembro de 2026'), findsOneWidget);
    expect(shown.log, isEmpty);
    expect(hasFocus(tester, formPart('dayField')), isTrue);

    await clickOnForm(tester, 'dayField');
    expect(_calendar, findsNothing);
    await clickOnForm(tester, 'dayField');
    expect(find.text('dezembro de 2026'), findsOneWidget);
  }, variant: onWindows);

  testWidgets('a click on a day chooses it, closes the calendar and leaves the '
      'focus on the button', (tester) async {
    final shown = await pumpTaskForm(tester);
    await clickOnForm(tester, 'dayField');

    await clickOnForm(tester, 'day:2026-12-30');

    expect(shown.log, ['day 2026-12-30']);
    expect(_calendar, findsNothing);
    expect(hasFocus(tester, formPart('dayField')), isTrue);
  }, variant: onWindows);

  testWidgets('a press between the days closes nothing and keeps the focus', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester);
    await clickOnForm(tester, 'dayField');

    await clickOnForm(tester, 'weekday:3');

    expect(_calendar, findsOneWidget);
    expect(hasFocus(tester, formPart('dayField')), isTrue);
    expect(shown.log, isEmpty);
  }, variant: onWindows);

  testWidgets('the arrows go one day or one week, with the calendar closed', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester);
    await _tabToDay(tester);

    for (final key in [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowUp,
    ]) {
      await pressInForm(tester, key);
    }

    expect(shown.log, [
      'day 2026-12-25',
      'day 2027-01-01',
      'day 2026-12-31',
      'day 2026-12-24',
    ]);
    expect(_calendar, findsNothing);
  }, variant: onWindows);

  testWidgets('with the calendar open the arrows do the same, and it follows '
      'the day to its month', (tester) async {
    final shown = await pumpTaskForm(tester);
    await _tabToDay(tester);
    await pressInForm(tester, LogicalKeyboardKey.enter);
    expect(find.text('dezembro de 2026'), findsOneWidget);

    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    await pressInForm(tester, LogicalKeyboardKey.arrowDown);

    expect(shown.log, ['day 2026-12-31', 'day 2027-01-07']);
    expect(find.text('janeiro de 2027'), findsOneWidget);
    expect(hasFocus(tester, formPart('dayField')), isTrue);
  }, variant: onWindows);

  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    testWidgets('${key.debugName} opens the calendar and closes it', (
      tester,
    ) async {
      final shown = await pumpTaskForm(tester);
      await _tabToDay(tester);

      await pressInForm(tester, key);
      expect(_calendar, findsOneWidget);
      await pressInForm(tester, key);

      expect(_calendar, findsNothing);
      expect(shown.log, isEmpty);
    }, variant: onWindows);
  }

  testWidgets('Tab does not go into the calendar: it closes it and goes to the '
      'start', (tester) async {
    await pumpTaskForm(tester);
    await clickOnForm(tester, 'dayField');

    await pressTab(tester);
    await tester.pumpAndSettle();

    expect(_calendar, findsNothing);
    expect(hasFocus(tester, formPart('startField')), isTrue);
  }, variant: onWindows);

  testWidgets('it stays open while another window has the keyboard', (
    tester,
  ) async {
    // In a test, the focus only follows the window after it is asked to.
    FocusManager.instance.listenToApplicationLifecycleChangesIfSupported();
    await pumpTaskForm(tester);
    await clickOnForm(tester, 'dayField');

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    expect(hasFocus(tester, formPart('dayField')), isFalse);
    expect(_calendar, findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(hasFocus(tester, formPart('dayField')), isTrue);
    expect(_calendar, findsOneWidget);
  }, variant: onWindows);

  testWidgets('Esc closes it and leaves the focus on the button', (
    tester,
  ) async {
    await pumpTaskForm(tester);
    await clickOnForm(tester, 'dayField');

    await pressInForm(tester, LogicalKeyboardKey.escape);

    expect(_calendar, findsNothing);
    expect(hasFocus(tester, formPart('dayField')), isTrue);
  }, variant: onWindows);

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('it is on whole pixels at $pixelRatio', (tester) async {
      await pumpTaskForm(tester, pixelRatio: pixelRatio);

      await clickOnForm(tester, 'dayField');

      expectWholePixels([
        for (final name in [
          'calendar',
          'previous',
          'next',
          'day:2026-12-01',
          'day:2026-12-24',
          'day:2026-12-31',
        ])
          tester.getRect(formPart(name)),
        tester.getRect(find.text('dezembro de 2026')),
      ], pixelRatio);
    }, variant: onWindows);
  }
}
