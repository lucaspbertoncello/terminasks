import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../../support/backup/day_copies.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_backups_view.dart';
import '../../../support/pump/pump_categories_panel.dart';

/// Answers `trocar` to the question of the copy of this computer, which stays
/// being prepared until what this gives ends.
Future<Completer<void>> _startToPrepare(
  WidgetTester tester,
  BackupsViewScene scene,
) async {
  final held = scene.backups.folder.heldPrepare = Completer();
  await clickPart(tester, copyPart(0, 'restore'));
  await clickPart(tester, copyPart(0, 'confirm'));
  expect(scene.state.fetching, isNull);
  return held;
}

/// From `trocar` to the end of it, no other copy may be asked for, also with
/// nothing to bring from the bucket.
void main() {
  for (final isOpenAgain in [false, true]) {
    final how = isOpenAgain ? ', also when it closes and opens again' : '';
    testWidgets('no line answers while a copy is prepared$how', (tester) async {
      final scene = await BackupsViewScene.pumpWithKey(tester);
      final held = await _startToPrepare(tester, scene);
      if (isOpenAgain) {
        await scene.close();
        await scene.open();
      }

      for (final line in [0, 1]) {
        await scene.clickAfresh(copyPart(line, 'restore'));
        expect(copyPart(line, 'question'), findsNothing, reason: '$line');
        expect(scene.sounds.asked, isEmpty, reason: '$line');
      }
      held.complete();
      await tester.pumpAndSettle();

      expect(
        [for (final handed in scene.backups.handed) handed.copy],
        [if (!isOpenAgain) copyOfToday],
      );
      await scene.clickAfresh(copyPart(1, 'restore'));
      expect(scene.sounds.asked, [AppSound.open]);
    });
  }

  testWidgets('a copy that was not restored takes the focus to its '
      '`restaurar`, which answers again', (tester) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);
    scene.backups.folder.prepareFailures.add(
      const RestoreFailure(RestoreProblem.newer),
    );
    final held = await _startToPrepare(tester, scene);

    held.complete();
    await tester.pumpAndSettle();

    expect(scene.state.copyProblem, isNotNull);
    expect(hasFocus(tester, copyPart(0, 'restore')), isTrue);
  });
}
