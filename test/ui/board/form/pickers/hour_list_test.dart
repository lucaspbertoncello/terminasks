import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/form/pickers/hour_row.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/oracle/layout_expectations.dart';
import '../../../../support/pixels/ground_of.dart';
import '../../../../support/pixels/style_of.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

final Finder _rows = find.byType(HourRow);

String _lengthAt(WidgetTester tester, String time) {
  final length = find.descendant(
    of: formPart('time:$time'),
    matching: formPart('length'),
  );
  return tester
          .widget<Text>(
            find.descendant(of: length, matching: find.byType(Text)),
          )
          .data ??
      '';
}

void main() {
  testWidgets('the hours of the start are the 96 quarters of the day, with no '
      'length', (tester) async {
    await pumpTaskForm(tester, form: essayForm());

    await clickOnForm(tester, 'startField');

    expect(_rows, findsNWidgets(96));
    expect(formPart('length'), findsNothing);
  }, variant: onWindows);

  testWidgets('the hours of the end start 15 minutes after the start and go to '
      '23:59, each one with its length', (tester) async {
    await pumpTaskForm(tester, form: essayForm());

    await clickOnForm(tester, 'endField');

    final times = tester.widgetList<HourRow>(_rows).map((row) => row.time);
    expect(times.first, ClockTime(14, 15));
    expect(times.last, ClockTime(23, 59));
    expect(formPart('length'), findsNWidgets(times.length));
    expect(_lengthAt(tester, '14:15'), '15min');
    expect(_lengthAt(tester, '15:00'), '1h');
    expect(_lengthAt(tester, '23:59'), '9h59');
    // The oracle only measured the one of the chosen hour.
    expect(styleOf(tester, '1h')?.color, clayPalette(Tone.dark).fg3);
    expect(styleOf(tester, '1h')?.fontWeight, FontWeight.w400);
  }, variant: onWindows);

  testWidgets('without a start, the end goes from 00:00 and has no length', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: essayForm().copyWith(start: () => null));

    await clickOnForm(tester, 'endField');

    expect(tester.widgetList<HourRow>(_rows).first.time, ClockTime(0, 0));
    expect(formPart('length'), findsNothing);
  }, variant: onWindows);

  testWidgets('an hour that is not in the list opens it on the first one after '
      'it, with none lit', (tester) async {
    final form = essayForm().copyWith(start: () => ClockTime(14, 7));
    await pumpTaskForm(tester, form: form);

    await clickOnForm(tester, 'startField');

    final list = tester.getRect(formPart('picker'));
    final next = tester.getRect(formPart('time:14:15'));
    expect(next.center.dy, moreOrLessEquals(list.center.dy, epsilon: 1));
    expect(tester.widgetList<HourRow>(_rows).any((row) => row.isChosen), false);
  }, variant: onWindows);

  testWidgets('a row under the mouse is lit at once, and the chosen one stays '
      'as it is', (tester) async {
    final colors = clayPalette(Tone.dark);
    await pumpTaskForm(tester, form: essayForm());
    // By the keyboard: the mouse is another one.
    for (var press = 0; press < 3; press++) {
      await pressTab(tester);
    }
    await tester.pumpAndSettle();
    final mouse = await addMouse(tester);
    expect(styleOf(tester, '14:15')?.color, colors.fg2);

    await mouse.moveTo(tester.getCenter(formPart('time:14:15')));
    await tester.pump();
    expect(groundOf(tester, formPart('time:14:15')), colors.bg3);
    expect(styleOf(tester, '14:15')?.color, colors.fg);

    await mouse.moveTo(tester.getCenter(formPart('time:14:00')));
    await tester.pump();
    expect(groundOf(tester, formPart('time:14:00')), colors.accent);
    expect(groundOf(tester, formPart('time:14:15')), isNull);
  }, variant: onWindows);

  testWidgets('the arrows scroll the list only when the chosen hour leaves '
      'its view', (tester) async {
    await pumpTaskForm(tester, form: essayForm());
    await clickOnForm(tester, 'startField');
    double topOf(String time) {
      return tester.getTopLeft(formPart('time:$time')).dy;
    }

    final before = topOf('14:00');
    for (var press = 0; press < 3; press++) {
      await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    }
    // Three rows fit below the one in the middle.
    expect(topOf('14:00'), before);

    await pressInForm(tester, LogicalKeyboardKey.arrowDown);
    final list = tester.getRect(formPart('picker'));
    expect(topOf('15:00') + 13, moreOrLessEquals(list.center.dy, epsilon: 1));
  }, variant: onWindows);

  for (final pixelRatio in [1.25, 1.5, 1.75]) {
    testWidgets('it is on whole pixels at $pixelRatio', (tester) async {
      await pumpTaskForm(tester, form: essayForm(), pixelRatio: pixelRatio);

      await clickOnForm(tester, 'endField');

      expectWholePixels([
        for (final name in ['picker', 'time:15:30', 'time:15:45'])
          tester.getRect(formPart(name)),
      ], pixelRatio);
    }, variant: onWindows);
  }
}
