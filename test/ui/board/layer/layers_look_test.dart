import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../../support/look/look_differences.dart';
import '../../../support/look/today_look.dart';
import '../../../support/pixels/with_shadows.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_board.dart';

void main() {
  for (final tone in Tone.values) {
    for (final state in ['formNew', 'help']) {
      testWidgets('$state over the board is the one of today, in ${tone.code}', (
        tester,
      ) async {
        await withShadows(() async {
          await pumpBoard(tester, state, tone: tone);

          final differences = await lookDifferences(
            tester,
            TodayLook.read(state),
            tone: tone,
            // A dash has no foot to stand on a row: the test of the panel sees
            // the title of the help.
            covers: (path) => path != 'help/title',
          );

          expect(differences, isEmpty);
        });
      }, variant: onWindows);
    }
  }
}
