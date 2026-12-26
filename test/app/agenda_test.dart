import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';

import '../support/input/click_on.dart';
import '../support/look/look_differences.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_agenda_state.dart';

const List<String> _states = [
  'agenda',
  'agendaSmallest',
  'agendaPastWeek',
  'agendaSized',
];

void main() {
  for (final name in _states) {
    for (final tone in Tone.values) {
      testWidgets('over the database, the agenda is the one of today in $name, '
          'in ${tone.code}', (tester) async {
        final state = await pumpAgendaState(tester, name, tone);

        expect(agendaScroll(tester).pixels, state.scroll);
        expect(
          await lookDifferences(
            tester,
            state.look,
            tone: tone,
            covers: (_) => true,
          ),
          isEmpty,
        );
      });
    }
  }

  testWidgets('the button gives the agenda its standard size back', (
    tester,
  ) async {
    final state = await pumpAgendaState(tester, 'agendaSized', Tone.dark);
    final block = agendaBlock('essay');
    final height = tester.getSize(block).height;
    expect(state.size, isNot(AgendaSize.standard));

    await clickOn(tester, find.byKey(const ValueKey('restore')));
    await tester.pump();

    expect(tester.container().read(agendaSizeProvider), AgendaSize.standard);
    expect(tester.getSize(block).height, isNot(height));
  });
}
