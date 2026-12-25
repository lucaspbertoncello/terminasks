import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/tasks/form/day_preset.dart';

import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

String _written(WidgetTester tester, String field) {
  return tester.widget<EditableText>(formEditable(field)).controller.text;
}

Future<void> _write(WidgetTester tester, String field, String text) async {
  await tester.tap(formEditable(field), kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
  await tester.enterText(formEditable(field), text);
  await tester.pump();
}

Future<void> _leave(WidgetTester tester) async {
  await tester.tapAt(const Offset(5, 5), kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tells the hour only when the field is left, and shows it as an '
      'hour', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    await _write(tester, 'startField', '930');
    expect(shown.log, ['hold']);
    expect(_written(tester, 'startField'), '930');
    await _leave(tester);

    expect(shown.log, ['hold', 'start 09:30']);
    expect(_written(tester, 'startField'), '09:30');
  }, variant: onWindows);

  testWidgets('what is not an hour goes back to the last good one', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    await _write(tester, 'endField', '99');
    await _leave(tester);

    expect(_written(tester, 'endField'), '15:30');
    expect(shown.log, isEmpty);
  }, variant: onWindows);

  testWidgets('what is not an hour goes back to nothing when there never was '
      'one', (tester) async {
    final shown = await pumpTaskForm(
      tester,
      form: essayForm().copyWith(start: () => null),
    );

    await _write(tester, 'startField', 'x');
    await _leave(tester);

    expect(_written(tester, 'startField'), isEmpty);
    expect(shown.log, ['hold']);
  }, variant: onWindows);

  testWidgets('leaving it as it was tells nothing', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    await _write(tester, 'endField', '15:30');
    await _leave(tester);

    expect(shown.log, isEmpty);
  }, variant: onWindows);

  testWidgets('only the start keeps the block when it takes the focus', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    await _write(tester, 'endField', '15:30');
    expect(shown.log, isEmpty);
    await _write(tester, 'startField', '14:00');

    expect(shown.log, ['hold']);
  }, variant: onWindows);

  testWidgets('the end that Tab reaches from a start that was changed is all '
      'selected, with the hour that went along', (tester) async {
    await pumpTaskForm(tester, form: essayForm());
    await _write(tester, 'startField', '1000');

    await pressTab(tester);
    await tester.pumpAndSettle();

    final end = tester.widget<EditableText>(formEditable('endField'));
    expect(end.focusNode.hasFocus, isTrue);
    expect(end.controller.text, '11:30');
    expect(
      end.controller.selection,
      const TextSelection(baseOffset: 0, extentOffset: 5),
    );
  }, variant: onWindows);

  testWidgets('takes 5 letters', (tester) async {
    await pumpTaskForm(tester, form: essayForm());

    await _write(tester, 'endField', '123456789');

    expect(_written(tester, 'endField'), '12345');
  }, variant: onWindows);

  testWidgets('shows the hour that the form changes', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    shown.form.value = shown.form.value.copyWith(
      start: () => ClockTime(16, 0),
      end: ClockTime(17, 30),
    );
    await tester.pump();

    expect(_written(tester, 'startField'), '16:00');
    expect(_written(tester, 'endField'), '17:30');
  }, variant: onWindows);

  testWidgets('a ready-made stretch wins over what was being written', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await _write(tester, 'endField', '18');

    await tester.tap(
      formPart('preset:${DayPreset.morning.index}'),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(shown.log, ['end 18:00', 'preset morning']);
    expect(_written(tester, 'startField'), '08:00');
    expect(_written(tester, 'endField'), '12:00');
  }, variant: onWindows);
}
