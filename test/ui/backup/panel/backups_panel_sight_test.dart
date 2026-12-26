import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';

import '../../../support/backup/drawn_backups.dart';
import '../../../support/input/turn_wheel.dart';
import '../../../support/look/expect_focus_in_sight.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_categories_panel.dart';
import '../../../support/pump/type_key.dart';

/// Scrolls the panel to its end.
Future<void> _scrollToEnd(WidgetTester tester) {
  return turnWheel(tester, tester.getCenter(backupsBox), const Offset(0, 3000));
}

/// In a low window, what gets the focus by an answer comes into sight, whatever
/// the person was looking at.
void main() {
  for (final (answer, part, problem) in [
    (
      'a wrong secret',
      'secretField',
      (text: 'x', field: BucketKeyField.secret),
    ),
    ('a vault that says no', 'save', (text: 'x', field: null)),
    ('an accepted key', 'change', null),
  ]) {
    testWidgets('$answer shows `$part`', (tester) async {
      final saved = Completer<bool>();
      final shown = await pumpBackupsPanel(
        tester,
        drawnBackups('backupsSmallest'),
        save: ({required bucket, required id, required secret}) => saved.future,
        physicalSize: smallestWindow,
      );
      await clickPart(tester, backupsPart('change'));
      await typeKey(tester);
      await clickPart(tester, backupsPart('save'));
      shown.state.value = shown.state.value.copyWith(isChecking: true);
      await _scrollToEnd(tester);

      shown.state.value = shown.state.value.copyWith(
        isChecking: false,
        keyProblem: () => problem,
      );
      saved.complete(problem == null);
      await tester.pumpAndSettle();

      expectFocusInSight(tester, backupsPart(part), box: backupsBox);
    });
  }

  testWidgets('a copy that was not restored shows its `restaurar`', (
    tester,
  ) async {
    final state = drawnBackups('backupsSmallest');
    final shown = await pumpBackupsPanel(
      tester,
      state,
      physicalSize: smallestWindow,
    );
    await clickPart(tester, copyPart(0, 'restore'));
    await clickPart(tester, copyPart(0, 'confirm'));
    await _scrollToEnd(tester);

    shown.state.value = state.copyWith(
      copyProblem: () => (copy: state.onDisk.first, text: 'x'),
    );
    await tester.pumpAndSettle();

    expectFocusInSight(tester, copyPart(0, 'restore'), box: backupsBox);
  });
}
