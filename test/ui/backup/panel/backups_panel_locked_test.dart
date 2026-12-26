import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/ui/shared/panel/panel_box.dart';
import 'package:terminasks/ui/shared/pressable/double_click_time.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../../support/backup/day_copies.dart';
import '../../../support/backup/drawn_backups.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/backup/vault_with.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/input/press_tab.dart';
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
  await swapCopy(tester, 0);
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

  testWidgets('no line answers while a key is checked, which is then saved, '
      'and they answer again', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    await writeInField(tester, 'bucketField', otherKey.bucket);
    final held = scene.backups.bucket.answersTo(otherKey).heldList =
        Completer();
    await clickPart(tester, backupsPart('save'));
    expect(scene.state.isChecking, isTrue);

    for (final line in [0, 1]) {
      await scene.clickAfresh(copyPart(line, 'restore'));
      expect(copyPart(line, 'question'), findsNothing, reason: '$line');
      expect(scene.sounds.asked, isEmpty, reason: '$line');
    }
    held.complete();
    await tester.pumpAndSettle();

    expect(await keyIn(scene.backups.vault), otherKey);
    await scene.clickAfresh(copyPart(0, 'restore'));
    expect(scene.sounds.asked, [AppSound.open]);
  });

  testWidgets('a question that was open when the check began takes no '
      '`trocar`, and takes `manter`', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    final held = scene.backups.answers.heldList = Completer();
    await clickPart(tester, copyPart(0, 'restore'));
    await clickPart(tester, backupsPart('save'));
    await tester.pump(doubleClickTime);

    await clickPart(tester, copyPart(0, 'confirm'));
    expect(scene.state.isRestoring, isFalse);
    expect(scene.backups.handed, isEmpty);
    expect(copyPart(0, 'question'), findsOne);

    await clickPart(tester, copyPart(0, 'keep'));
    expect(copyPart(0, 'question'), findsNothing);
    held.complete();
    await tester.pumpAndSettle();
    expect(scene.state.isChecking, isFalse);
  });

  testWidgets('`manter` while a key is checked leaves the focus on the box: '
      '`restaurar` takes none', (tester) async {
    final shown = await pumpBackupsPanel(tester, drawnBackups('backups'));
    await clickPart(tester, backupsPart('change'));
    await clickPart(tester, copyPart(2, 'restore'));
    await focusField(tester, backupsPart('secretField'));
    shown.state.value = shown.state.value.copyWith(isChecking: true);
    await tester.pump(doubleClickTime);
    // By `esquecer`, which would have the focus back, and by `trocar`.
    for (final button in [
      backupsPart('forget'),
      copyPart(2, 'confirm'),
      copyPart(2, 'keep'),
    ]) {
      await pressTab(tester);
      expect(hasFocus(tester, button), isTrue, reason: '$button');
    }

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(copyPart(2, 'question'), findsNothing);
    expect(hasFocus(tester, find.byType(PanelBox)), isTrue);
    expect(hasFocus(tester, backupsBox), isFalse);
  });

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
