import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../../support/input/add_mouse.dart';
import '../../../../support/input/click_and_stay.dart';
import '../../../../support/look/command_states.dart';
import '../../../../support/look/look_differences.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_command_app.dart';
import '../../../../support/pump/pump_command_line.dart';
import '../../../../support/pump/pump_routine_list.dart';

// The bar of the panel, which is left out of the state that has it.
const Map<String, String> _bar = {
  'routines/scrollbar':
      'today measures it with the border of the box, and here it stays inside '
      'it: routine_list_look_test.dart checks its place and its pixels',
};

void main() {
  for (final tone in Tone.values) {
    for (final state in routineStates) {
      testWidgets('$state, reached by its command, is all as today, in '
          '${tone.code}', (tester) async {
        final look = TodayLook.read(state, file: 'command_look.json');
        await pumpCommandApp(
          tester,
          parts: state == 'routinesEmpty' ? const [] : null,
          tone: tone,
          physicalSize: look.window,
        );

        await runCommand(tester, 'fixas');

        Future<List<String>> differences(bool Function(String) covers) {
          return lookDifferences(tester, look, tone: tone, covers: covers);
        }

        if (state == 'routinesAsk') {
          await clickAndStay(tester, routinePart('gym', 'stop'));
        }
        if (state != 'routinesHover') {
          final except = state == 'routinesSmallest' ? _bar : null;
          expect(await differences(allBut(look, except ?? const {})), isEmpty);
          return;
        }
        // One button at a time is under the mouse.
        final mouse = await addMouse(tester);
        await mouse.moveTo(tester.getCenter(routinePart('reading', 'edit')));
        await tester.pumpAndSettle();
        final atEdit = await differences((path) => !path.endsWith('/stop'));
        await mouse.moveTo(tester.getCenter(routinePart('reading', 'stop')));
        await tester.pumpAndSettle();
        final atStop = await differences((path) => path.endsWith('/stop'));
        expect([...atEdit, ...atStop], isEmpty);
      }, variant: onWindows);
    }
  }
}
