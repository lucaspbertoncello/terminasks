import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';

import '../../../../support/input/press_tab.dart';
import '../../../../support/input/press_with_control.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';

/// Puts the focus in the field [name], with no list open: the one of an hour
/// opens with the focus, and takes the first Enter.
Future<void> _enterField(WidgetTester tester, String name) async {
  await tester.tap(formEditable(name), kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
  if (formPart('picker').evaluate().isNotEmpty) {
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  }
}

int _saves(List<String> log) => log.where((ask) => ask == 'save').length;

void main() {
  for (final key in [
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
  ]) {
    for (final field in ['titleField', 'startField', 'endField']) {
      testWidgets('${key.keyLabel} in $field saves, and the field keeps the '
          'focus', (tester) async {
        final shown = await pumpTaskForm(tester, form: essayForm());
        await _enterField(tester, field);

        // The keys that are simulated for Windows have no numeric keypad.
        final isUsed = await tester.sendKeyEvent(key, platform: 'linux');
        await tester.pump();

        expect(isUsed, isTrue);
        expect(_saves(shown.log), 1);
        expect(
          tester.widget<EditableText>(formEditable(field)).focusNode.hasFocus,
          isTrue,
        );
      }, variant: onWindows);
    }
  }

  testWidgets('Enter on the priority saves and changes nothing', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    // Past the description, the note, the day, the hours, the presets and
    // repetir.
    for (var press = 0; press < 15; press++) {
      await pressTab(tester);
    }
    shown.log.clear();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(shown.log, ['save']);
  }, variant: onWindows);

  testWidgets('a held Enter saves once', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
    final isUsed = await tester.sendKeyRepeatEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
    await tester.pump();

    expect(isUsed, isTrue);
    expect(_saves(shown.log), 1);
  }, variant: onWindows);

  testWidgets('Enter in the description does not save', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await _enterField(tester, 'descriptionField');

    final isUsed = await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(isUsed, isFalse);
    expect(_saves(shown.log), 0);
  }, variant: onWindows);

  testWidgets('Ctrl+Enter is left to who holds the dialog', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    await pressWithControl(tester, LogicalKeyboardKey.enter);

    expect(_saves(shown.log), 0);
  }, variant: onWindows);

  for (final key in [
    LogicalKeyboardKey.enter,
    LogicalKeyboardKey.numpadEnter,
  ]) {
    testWidgets('${key.keyLabel} in an hour field takes what is written before '
        'it saves', (tester) async {
      final shown = await pumpTaskForm(tester, form: essayForm());
      await _enterField(tester, 'startField');
      await tester.enterText(formEditable('startField'), '930');
      shown.log.clear();

      await tester.sendKeyEvent(key, platform: 'linux');
      await tester.pump();

      expect(shown.log, ['start 09:30', 'save']);
    }, variant: onWindows);
  }

  testWidgets('a click on the button saves after it takes an hour that was '
      'being written', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());
    await _enterField(tester, 'endField');
    await tester.enterText(formEditable('endField'), '18');
    shown.log.clear();

    await tester.tap(formPart('submit'), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(shown.log, ['end 18:00', 'save']);
  }, variant: onWindows);

  testWidgets('cancelar and the cross only ask to close', (tester) async {
    final shown = await pumpTaskForm(tester, form: essayForm());

    await tester.tap(formPart('cancel'), kind: PointerDeviceKind.mouse);
    await tester.tap(formPart('close'), kind: PointerDeviceKind.mouse);

    expect(shown.log, ['close', 'close']);
  }, variant: onWindows);

  testWidgets('with no day to repeat on, the focus stays where it is', (
    tester,
  ) async {
    await pumpTaskForm(tester, outcome: TaskFormOutcome.daysMissing);
    await _enterField(tester, 'endField');

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    final end = tester.widget<EditableText>(formEditable('endField'));
    expect(end.focusNode.hasFocus, isTrue);
  }, variant: onWindows);

  testWidgets('with no title, the focus goes to the title every time', (
    tester,
  ) async {
    final shown = await pumpTaskForm(
      tester,
      outcome: TaskFormOutcome.titleMissing,
      hasTitleFocus: false,
    );

    for (var time = 0; time < 2; time++) {
      await tester.tap(formPart('submit'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      expect(shown.titleFocus.hasPrimaryFocus, isTrue, reason: 'time $time');
      shown.titleFocus.unfocus();
      await tester.pump();
    }
    expect(_saves(shown.log), 2);
  }, variant: onWindows);
}
