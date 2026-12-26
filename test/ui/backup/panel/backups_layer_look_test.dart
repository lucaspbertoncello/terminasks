import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/backup/still_backups.dart';
import '../../../support/look/look_differences.dart';
import '../../../support/look/today_look.dart';
import '../../../support/platform/on_windows.dart';
import '../../../support/pump/pump_backups_layer.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_day.dart';
import '../../../support/pump/pump_layers.dart';

void main() {
  testWidgets('it arrives from 8 px below its place', (tester) async {
    await pumpDay(tester, overrides: [stillBackups(drawnBackups('backups'))]);
    layersOf(tester).open(const BackupsLayer());
    await tester.pump();
    final start = tester.getCenter(backupsBox);

    await settleLayer(tester);

    expect(start.dy - tester.getCenter(backupsBox).dy, closeTo(8, 0.01));
  }, variant: onWindows);

  for (final tone in Tone.values) {
    for (final state in ['backups', 'backupsSmallest']) {
      // The test of the panel alone sees what is in the box.
      testWidgets('$state over the board has the ground, the box and the mode '
          'that were drawn, in ${tone.code}', (tester) async {
        final look = TodayLook.read(state, file: 'backup_look.json');
        await pumpBackupsLayer(
          tester,
          state: drawnBackups(state),
          tone: tone,
          physicalSize: look.window,
        );

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: const {'backdrop', 'backups', 'mode'}.contains,
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }
}
