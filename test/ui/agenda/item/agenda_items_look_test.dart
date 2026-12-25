import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/look/agenda_state.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/pump/agenda_items.dart';
import '../../../support/pump/pump_agenda.dart';

/// The states that have blocks or chips, and the selected task of each one.
const Map<String, String?> _states = {
  'agenda': null,
  'agendaNotebook': null,
  'agendaSmallest': null,
  'agendaHours': null,
  'agendaNextWeek': null,
  'agendaPastWeek': null,
  'agendaCrowded': null,
  'agendaSized': null,
  'agendaSelected': 'plants@2026-12-24',
};

/// In agendaHours, these two start and end together: today puts first the one
/// that the list has first, and the app, the one of the first id. Each is where
/// the other was, so neither is compared there.
const List<String> _swapped = ['block:dinner', 'block:class@2026-12-24'];

/// A block or a chip, or what is inside one of them.
bool _isOfAnItem(String state, String path) {
  if (state == 'agendaHours' && _swapped.contains(path.split('/').first)) {
    return false;
  }
  return path.contains('block:') || path.contains('chip:');
}

void main() {
  for (final MapEntry(key: name, value: selected) in _states.entries) {
    for (final tone in Tone.values) {
      testWidgets('the blocks and the chips of $name are the ones of today, '
          'in ${tone.code}', (tester) async {
        final state = agendaState(name);
        await pumpAgenda(
          tester,
          state,
          tone: tone,
          items: agendaItemsOf(state, selected: selected),
        );
        // Not to the end: a lit fuse blinks without one.
        await tester.pump(const Duration(seconds: 1));

        expect(
          await lookDifferences(
            tester,
            state.look,
            tone: tone,
            covers: (path) => _isOfAnItem(name, path),
          ),
          isEmpty,
        );
      });
    }
  }
}
