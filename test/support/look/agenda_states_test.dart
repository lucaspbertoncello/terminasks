import 'package:flutter_test/flutter_test.dart';

import '../oracle/oracle_file.dart';
import 'agenda_states.dart';

void main() {
  test('every state that was measured of the agenda is compared, with the '
      'mouse over something or without it', () {
    final file = readOracleFile('agenda_look.json') as Map<String, Object?>;
    final measured = file['states'] as Map<String, Object?>;

    expect([
      ...stillAgendaStates.keys,
      ...hoveredAgendaStates.keys,
    ], unorderedEquals(measured.keys));
  });
}
