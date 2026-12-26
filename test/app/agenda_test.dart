import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/agenda_size.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/agenda/agenda_size_provider.dart';

import '../support/input/click_on.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_agenda_state.dart';

void main() {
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
