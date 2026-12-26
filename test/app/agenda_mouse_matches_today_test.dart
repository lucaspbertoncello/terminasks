import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/input/add_mouse.dart';
import '../support/look/agenda_state.dart';
import '../support/look/agenda_states.dart';
import '../support/look/find_look_part.dart';
import '../support/look/look_differences.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/agenda_steps.dart';

void main() {
  for (final MapEntry(key: name, value: places)
      in hoveredAgendaStates.entries) {
    for (final tone in Tone.values) {
      testWidgets('what is under the mouse is the one of today in $name, in '
          '${tone.code}', (tester) async {
        final state = await walkToAgendaState(tester, name, tone: tone);
        final mouse = await addMouse(tester);

        for (final MapEntry(key: place, value: parts) in places.entries) {
          // Near its top: the foot of the lowest ones is under the edge.
          final part = findLookPart(tester, state.look, place).single.rect;
          await mouse.moveTo(part.topCenter.translate(0, 8));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));

          final differences = await lookDifferences(
            tester,
            state.look,
            tone: tone,
            covers: parts.contains,
          );
          expect(differences, isEmpty, reason: place);
        }
      }, variant: onWindows);
    }

    test('every part of $name is under the mouse once', () {
      final measured = agendaState(name).look.parts.keys;

      expect(places.values.expand((parts) => parts), unorderedEquals(measured));
    });
  }
}
