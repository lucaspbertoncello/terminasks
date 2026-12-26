import 'package:flutter_test/flutter_test.dart';

import '../../support/look/command_states.dart';
import '../../support/oracle/oracle_file.dart';

void main() {
  test('every state of the panels and of the line that was measured has who '
      'compares it', () {
    final file = readOracleFile('command_look.json') as Map<String, Object?>;

    expect([
      ...lineStates.keys,
      ...barStates.keys,
      ...categoryStates,
      ...routineStates,
      ...formStates,
      helpState,
    ], unorderedEquals((file['states']! as Map<String, Object?>).keys));
  });
}
