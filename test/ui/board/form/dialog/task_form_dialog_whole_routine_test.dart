import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/board/form/task_form_state.dart';

import '../../../../support/pump/pump_task_form.dart';
import '../../../../support/pump/routine_forms.dart';

/// The form of the whole of the routine of the plants.
TaskFormState _wholeForm() {
  final TaskFormState(:task, :category, :repetition) = routineForm('plants');
  return TaskFormState.of(
    task ?? (throw StateError('The form has no task.')),
    category: category,
    repetition: repetition,
    isWholeRoutine: true,
  );
}

void main() {
  testWidgets('a whole routine has no só neste dia, with another repetition '
      'neither, and saves', (tester) async {
    final shown = await pumpTaskForm(tester, form: _wholeForm());

    expect(formPart('onlyThisDay'), findsNothing);
    await clickOnForm(tester, 'repeat:every');
    expect(shown.form.value.repetition.kind, RepetitionKind.everyDay);
    expect(formPart('onlyThisDay'), findsNothing);
    await clickOnForm(tester, 'submit');

    expect(shown.log.last, 'save');
  });

  testWidgets('its day does not change', (tester) async {
    final shown = await pumpTaskForm(tester, form: _wholeForm());

    await clickOnForm(tester, 'dayField');
    await pressInForm(tester, LogicalKeyboardKey.arrowRight);

    expect(formPart('calendar'), findsNothing);
    expect(shown.form.value.day, formToday);
  });
}
