import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../support/input/has_focus.dart';
import '../support/input/press_tab.dart';
import '../support/input/press_with_control.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_day.dart';
import '../support/pump/pump_layers.dart';
import '../support/pump/pump_task_form.dart';

const String _missingDays = 'escolha pelo menos um dia para repetir';

void main() {
  testWidgets('with no day to repeat on, the form stays open with what was '
      'written, and the focus where it was', (tester) async {
    final container = await pumpDay(tester);
    await openNewTask(tester);
    await writeText(tester, 'Podar a roseira');
    container.read(taskFormProvider(const NewTaskTarget()).notifier)
      ..chooseRepetition(RepetitionKind.chosen)
      ..toggleWeekday(DateTime.thursday);
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(formBox, findsOneWidget);
    expect(find.text(_missingDays), findsOneWidget);
    expect(hasFocus(tester, formPart('titleField')), isTrue);
    expect(writtenInForm(tester, 'titleField'), 'Podar a roseira');

    await pressTab(tester);
    expect(hasFocus(tester, formPart('descriptionField')), isTrue);
    await pressWithControl(tester, LogicalKeyboardKey.enter);
    await settleLayer(tester);
    expect(formBox, findsOneWidget);
    expect(hasFocus(tester, formPart('descriptionField')), isTrue);
    expect(cardTitles(tester), isEmpty);
    await tester.pump(const Duration(seconds: 4));
  }, variant: onWindows);
}
