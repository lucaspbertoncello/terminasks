import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

const LogicalKeyboardKey _down = LogicalKeyboardKey.arrowDown;
const LogicalKeyboardKey _enter = LogicalKeyboardKey.enter;

/// Goes to the hour [field], whose list opens, and writes [text] in it.
Future<void> _write(WidgetTester tester, String field, String text) async {
  await clickOnForm(tester, field);
  await tester.enterText(formEditable(field), text);
  await tester.pump();
}

void main() {
  testWidgets('each arrow on the day is heard, also held, and opening the '
      'calendar is not', (tester) async {
    final shown = await pumpTaskForm(tester);
    await clickOnForm(tester, 'dayField');
    expect(formPart('calendar'), findsOneWidget);
    expect(shown.sounds.asked, isEmpty);

    for (final key in [
      LogicalKeyboardKey.arrowRight,
      _down,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowUp,
    ]) {
      shown.sounds.clear();
      await tester.sendKeyDownEvent(key);
      expect(shown.sounds.asked, [AppSound.tick], reason: key.debugName);
      await tester.sendKeyRepeatEvent(key);
      await tester.sendKeyUpEvent(key);
      await tester.pumpAndSettle();
      expect(shown.sounds.asked, [AppSound.tick, AppSound.tick]);
    }
  }, variant: onWindows);

  testWidgets('another month is heard by its buttons, and by an arrow only as '
      'the day', (tester) async {
    final shown = await pumpTaskForm(tester);
    await clickOnForm(tester, 'dayField');

    await clickOnForm(tester, 'next');
    expect(shown.sounds.asked, [AppSound.navigate]);
    await clickOnForm(tester, 'previous');
    expect(shown.sounds.asked, [AppSound.navigate, AppSound.navigate]);
    shown.sounds.clear();

    await pressInForm(tester, _down);
    await pressInForm(tester, _down);
    expect(find.text('janeiro de 2027'), findsOneWidget);
    expect(shown.sounds.asked, [AppSound.tick, AppSound.tick]);
  }, variant: onWindows);

  testWidgets('a day of the calendar is heard, also the one that was there', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester);

    for (final day in ['day:2026-12-30', 'day:2026-12-30']) {
      shown.sounds.clear();
      await clickOnForm(tester, 'dayField');
      await clickOnForm(tester, day);
      expect(shown.sounds.asked, [AppSound.tick]);
    }
  }, variant: onWindows);

  for (final (field, there, another) in [
    ('startField', 'time:14:00', 'time:14:15'),
    ('endField', 'time:15:30', 'time:15:45'),
  ]) {
    testWidgets('an hour of the list of $field is heard, also the one that was '
        'there', (tester) async {
      final shown = await pumpTaskForm(tester, form: essayForm());

      for (final time in [there, another]) {
        await clickOnForm(tester, field);
        shown.sounds.clear();
        await clickOnForm(tester, time);
        expect(shown.sounds.asked, [AppSound.tick], reason: time);
      }
    }, variant: onWindows);
  }

  for (final (field, key, steps) in [
    ('startField', LogicalKeyboardKey.arrowUp, ['13:45', '13:30']),
    ('startField', _down, ['14:15', '14:30']),
    ('endField', LogicalKeyboardKey.arrowUp, ['15:15', '15:00']),
    ('endField', _down, ['15:45', '16:00']),
  ]) {
    testWidgets('${key.debugName} on $field is heard at each step, also held', (
      tester,
    ) async {
      final shown = await pumpTaskForm(tester, form: essayForm());
      await clickOnForm(tester, field);
      expect(shown.sounds.asked, isEmpty);

      await tester.sendKeyDownEvent(key);
      expect(writtenInForm(tester, field), steps.first);
      expect(shown.sounds.asked, [AppSound.tick]);
      await tester.sendKeyRepeatEvent(key);
      await tester.sendKeyUpEvent(key);
      await tester.pumpAndSettle();

      expect(writtenInForm(tester, field), steps.last);
      expect(shown.sounds.asked, [AppSound.tick, AppSound.tick]);
    }, variant: onWindows);
  }

  testWidgets('an arrow is heard at the last quarter of the day, and from what '
      'is not an hour it is no error', (tester) async {
    final shown = await pumpTaskForm(
      tester,
      form: essayForm().copyWith(end: ClockTime(23, 45)),
    );
    await _write(tester, 'endField', '99');

    await pressInForm(tester, _down);

    expect(writtenInForm(tester, 'endField'), '23:45');
    expect(shown.sounds.asked, [AppSound.tick]);
    await pressTab(tester);
    expect(shown.sounds.asked, [AppSound.tick]);
  }, variant: onWindows);

  for (final (name, text) in [
    ('that is not one', '9999'),
    ('that was erased', ''),
  ]) {
    testWidgets('an hour $name is a single error, by Enter and then by Tab', (
      tester,
    ) async {
      final shown = await pumpTaskForm(tester, form: essayForm());
      await _write(tester, 'endField', text);
      expect(shown.sounds.asked, isEmpty);

      await pressInForm(tester, _enter);
      expect(shown.sounds.asked, [AppSound.error]);
      await pressTab(tester);

      expect(shown.sounds.asked, [AppSound.error]);
      expect(shown.log, isEmpty);
    }, variant: onWindows);
  }

  testWidgets('Enter in a start that was always empty says nothing, unless '
      'something else was written there', (tester) async {
    final shown = await pumpTaskForm(
      tester,
      form: essayForm().copyWith(start: () => null),
    );
    await _write(tester, 'startField', 'x');
    await pressInForm(tester, _enter);
    expect(shown.sounds.asked, [AppSound.error]);
    expect(writtenInForm(tester, 'startField'), isEmpty);
    shown.sounds.clear();

    await clickOnForm(tester, 'startField');
    await pressInForm(tester, _enter);

    expect(formPart('picker'), findsNothing);
    expect(shown.sounds.asked, isEmpty);
  }, variant: onWindows);

  testWidgets('an hour that is typed is silent, and so is a field that nobody '
      'touched', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await _write(tester, 'endField', '99');
    await pressTab(tester);
    expect(shown.sounds.asked, [AppSound.error]);
    shown.sounds.clear();

    await _write(tester, 'endField', '18');
    await pressTab(tester);
    expect(shown.log, ['end 18:00']);
    await clickOnForm(tester, 'endField');
    await pressTab(tester);

    expect(shown.sounds.asked, isEmpty);
  }, variant: onWindows);
}
