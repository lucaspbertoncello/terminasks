import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../../support/look/look_differences.dart';
import '../../../../support/look/today_look.dart';
import '../../../../support/platform/on_windows.dart';
import '../../../../support/pump/pump_categories_panel.dart';
import '../../../../support/pump/pump_layers.dart';
import '../../../../support/pump/pump_routine_list.dart';

void main() {
  for (final tone in Tone.values) {
    for (final (state, parts, asked) in <(String, List<RoutinePart>?, String?)>[
      ('routines', null, null),
      ('routinesAsk', null, 'gym'),
      ('routinesEmpty', const [], null),
      ('routinesSmallest', null, null),
    ]) {
      // The test of the panel alone sees what is in the box.
      testWidgets('$state over the board has the ground, the box and the mode '
          'of today, in ${tone.code}', (tester) async {
        final look = TodayLook.read(state, file: 'command_look.json');
        await pumpRoutineListLayer(
          tester,
          parts: parts,
          tone: tone,
          physicalSize: look.window,
        );
        if (asked != null) {
          await clickPart(tester, routinePart(asked, 'stop'));
          await settleLayer(tester);
        }

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: const {'backdrop', 'routines', 'mode'}.contains,
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }
}
