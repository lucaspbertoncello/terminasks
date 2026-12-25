import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/oracle/layout_expectations.dart';
import '../support/oracle/oracle.dart';
import '../support/pump/pump_shell.dart';

void main() {
  for (final tone in Tone.values) {
    testWidgets('the ten pieces are where they are today, in ${tone.code}', (
      tester,
    ) async {
      final pieces = [...oracleLayout(tone).keys];
      expect(pieces, hasLength(10));

      await pumpShell(tester, tone: tone);

      expectWhereItIsToday(tester, tone, pieces);
    });
  }
}
