import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/drag/block_in_hand.dart';
import '../support/look/look_differences.dart';
import '../support/pixels/with_shadows.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_state.dart';

/// Each state that was measured with a block in the hand: which one, by its
/// grip or not, how far it was taken and where it would be left.
const _states = {
  'agendaMoving': (
    id: 'dinner',
    isStretching: false,
    way: Offset(393.64, -88),
    target: '2026-12-25 14:00-15:00',
  ),
  'agendaStretching': (
    id: 'budget',
    isStretching: true,
    way: Offset(0, 45),
    target: '2026-12-24 13:00-15:00',
  ),
};

void main() {
  for (final MapEntry(key: name, value: drag) in _states.entries) {
    for (final tone in Tone.values) {
      testWidgets('the agenda is the one of today in $name, in ${tone.code}', (
        tester,
      ) async {
        await withShadows(() async {
          final state = await pumpAgendaState(tester, name, tone);
          final hand = await (drag.isStretching
              ? BlockInHand.stretch(tester, drag.id)
              : BlockInHand.take(tester, drag.id));
          await hand.bringBy(drag.way);
          await tester.pump(const Duration(seconds: 1));
          expect(agendaTargetOf(tester), drag.target);

          final differences = await lookDifferences(
            tester,
            state.look,
            tone: tone,
            covers: (_) => true,
          );

          expect(differences, isEmpty);
          await hand.loseMouse();
        });
      }, variant: onWindows);
    }
  }
}
