import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../support/input/has_focus.dart';
import '../../../../support/input/press_tab.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/pump/routine_forms.dart';

const List<String> _footButtons = ['cancel', 'onlyThisDay', 'submit'];

void main() {
  testWidgets('excluir of a fixed task asks with its three answers, with the '
      'focus on only this day', (tester) async {
    final shown = await pumpTaskForm(tester, form: routineForm('gym'));

    await clickOnForm(tester, 'delete');

    expect(shown.log, isEmpty);
    for (final (name, label) in [
      ('deleteDay', 'só este dia'),
      ('deleteStop', 'parar de repetir'),
      ('deleteKeep', 'manter'),
    ]) {
      expect(
        find.descendant(of: formPart(name), matching: find.text(label)),
        findsOneWidget,
      );
    }
    expect(hasFocus(tester, formPart('deleteDay')), isTrue);
    final question = tester.widget<Text>(find.text('Excluir:'));
    expect(question.style?.fontSize, 13);
    expect(question.style?.color, const Color(0xFFC6C3B8));
    expect(tester.getSize(formPart('deleteQuestion')).width, 404);
  }, variant: onWindows);

  testWidgets('while it asks, the other buttons leave the foot, and manter '
      'brings them back', (tester) async {
    await pumpTaskForm(tester, form: routineForm('gym'));

    await clickOnForm(tester, 'delete');
    for (final name in _footButtons) {
      expect(formPart(name), findsNothing, reason: name);
    }

    await clickOnForm(tester, 'deleteKeep');
    for (final name in _footButtons) {
      expect(formPart(name), findsOneWidget, reason: name);
    }
    expect(hasFocus(tester, formPart('delete')), isTrue);
  }, variant: onWindows);

  for (final (name, asked) in [
    ('deleteDay', 'delete'),
    ('deleteStop', 'stop'),
  ]) {
    testWidgets('$name asks to $asked', (tester) async {
      final shown = await pumpTaskForm(tester, form: routineForm('gym'));
      await clickOnForm(tester, 'delete');

      await clickOnForm(tester, name);

      expect(shown.log, [asked]);
    }, variant: onWindows);
  }

  testWidgets('the three answers are reached by Tab and pressed by Enter', (
    tester,
  ) async {
    final shown = await pumpTaskForm(tester, form: routineForm('gym'));
    await clickOnForm(tester, 'delete');

    await pressTab(tester);
    expect(hasFocus(tester, formPart('deleteStop')), isTrue);
    await pressTab(tester);
    expect(hasFocus(tester, formPart('deleteKeep')), isTrue);
    await pressTab(tester);
    expect(hasFocus(tester, formPart('close')), isTrue);
    for (var back = 0; back < 2; back++) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await pressTab(tester);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    }
    await pressInForm(tester, LogicalKeyboardKey.enter);

    expect(shown.log, ['stop']);
  }, variant: onWindows);
}
