import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/look/command_states.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/today_look.dart';
import '../../../support/look/whole_form_look.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_categories_panel.dart';
import '../../../support/pump/pump_command_app.dart';
import '../../../support/pump/pump_command_line.dart';
import '../../../support/pump/pump_layers.dart';
import '../../../support/pump/pump_routine_list.dart';
import '../../../support/pump/pump_task_form.dart';

void main() {
  for (final tone in Tone.values) {
    for (final state in formStates) {
      final isAsking = state == 'routineFormStop';
      testWidgets('the form that the list opens is the one of today in $state, '
          'in ${tone.code}', (tester) async {
        final look = TodayLook.read(state, file: 'command_look.json');
        await pumpCommandApp(tester, tone: tone);
        await runCommand(tester, 'fixas');
        await clickPart(
          tester,
          state == 'routineFormNew'
              ? listPart('new')
              : routinePart('plants', 'edit'),
        );
        await settleLayer(tester);
        if (isAsking) {
          await clickOnForm(tester, 'delete');
          await settleLayer(tester);
        }
        // The clicks leave the mouse over the form, and what it was measured
        // with is not there.
        final mouse = TestPointer(1, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(mouse.hover(besideTheBox));
        await tester.pumpAndSettle();

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => isWholeFormPartOfToday(state, path),
          shiftOf: wholeFormShift,
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }
}
