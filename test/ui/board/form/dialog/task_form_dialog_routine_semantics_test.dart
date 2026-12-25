import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/form/fields/picker_button.dart';

import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/pump/routine_forms.dart';

const String _day = 'Dia: quinta-feira, 24 de dezembro de 2026';

/// The locked or open button of the day, inside of its field.
final Finder _dayButton = find.descendant(
  of: formPart('dayField'),
  matching: find.byType(PickerButton),
);

void main() {
  testWidgets('the screen reader hears why the day of a fixed task is locked', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: routineForm('plants'));

    expect(
      tester.getSemantics(_dayButton),
      isSemantics(
        label: _day,
        hint: 'tarefa fixa: o dia não muda',
        tooltip: 'tarefa fixa: o dia não muda',
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
  }, variant: onWindows);

  testWidgets('the day of an ordinary task has nothing to explain', (
    tester,
  ) async {
    await pumpTaskForm(tester, form: essayForm());

    expect(
      tester.getSemantics(_dayButton),
      isSemantics(label: _day, hint: '', tooltip: '', isEnabled: true),
    );
  }, variant: onWindows);

  testWidgets('the screen reader hears why only this day is locked, for as '
      'long as it is', (tester) async {
    await pumpTaskForm(tester, form: routineForm('plants'));
    Matcher saying(String why, {required bool isEnabled}) => isSemantics(
      label: 'só neste dia',
      hint: why,
      tooltip: why,
      isButton: true,
      hasEnabledState: true,
      isEnabled: isEnabled,
    );
    expect(
      tester.getSemantics(formPart('onlyThisDay')),
      saying('', isEnabled: true),
    );

    await clickOnForm(tester, 'repeat:every');
    expect(
      tester.getSemantics(formPart('onlyThisDay')),
      saying('mudar a repetição vale para todos os dias', isEnabled: false),
    );

    await clickOnForm(tester, 'repeat:week');
    expect(
      tester.getSemantics(formPart('onlyThisDay')),
      saying('', isEnabled: true),
    );
  }, variant: onWindows);
}
