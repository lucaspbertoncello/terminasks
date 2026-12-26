import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/input/press_with_shift.dart';
import '../../../support/look/expect_focus_in_sight.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_categories_panel.dart';

void main() {
  testWidgets('Tab goes around: `trocar a chave` and `restaurar` of each line, '
      'or the two of the question', (tester) async {
    await pumpBackupsPanel(tester, drawnBackups('backups'));
    await clickPart(tester, copyPart(1, 'restore'));

    for (final place in [
      copyPart(2, 'restore'),
      copyPart(3, 'restore'),
      copyPart(4, 'restore'),
      backupsPart('change'),
      copyPart(0, 'restore'),
      copyPart(1, 'confirm'),
      copyPart(1, 'keep'),
    ]) {
      await pressTab(tester);
      expect(hasFocus(tester, place), isTrue, reason: '$place');
    }
  });

  testWidgets('Tab goes through the fields and their buttons', (tester) async {
    await pumpBackupsPanel(tester, drawnBackups('backups'));
    await clickPart(tester, backupsPart('change'));

    for (final name in ['secretField', 'forget', 'cancel', 'save']) {
      await pressTab(tester);
      expect(hasFocus(tester, backupsPart(name)), isTrue, reason: name);
    }
  });

  testWidgets('what Tab reaches is seen whole in the box, down and up', (
    tester,
  ) async {
    // With 24 copies in the lowest window, it scrolls.
    await pumpBackupsPanel(
      tester,
      drawnBackups('backupsSmallest'),
      physicalSize: smallestWindow,
    );

    for (var line = -1; line < 24; line++) {
      await pressTab(tester);
      await tester.pumpAndSettle();
      expectFocusInSight(
        tester,
        line < 0 ? backupsPart('change') : copyPart(line, 'restore'),
        box: backupsBox,
      );
    }
    for (var line = 22; line >= 0; line--) {
      await pressWithShift(tester, LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expectFocusInSight(tester, copyPart(line, 'restore'), box: backupsBox);
    }
  });
}
