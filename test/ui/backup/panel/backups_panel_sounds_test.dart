import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';
import 'package:terminasks/ui/shared/pressable/double_click_time.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_backups_view.dart';
import '../../../support/pump/pump_categories_panel.dart';

const BucketRefused _refused = BucketRefused(
  BackupRefusal(RefusalCause.unknownKey),
);

void main() {
  testWidgets('a question opens and closes', (tester) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);

    await scene.clickAfresh(copyPart(0, 'restore'));
    expect(scene.sounds.asked, [AppSound.open]);

    await tester.pump(doubleClickTime);
    await scene.clickAfresh(copyPart(0, 'keep'));
    expect(scene.sounds.asked, [AppSound.close]);

    await clickPart(tester, copyPart(0, 'restore'));
    scene.sounds.clear();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(scene.sounds.asked, [AppSound.close]);
    expect(scene.isOpen, isTrue);
  });

  testWidgets('`cancelar` closes, and `trocar a chave` says nothing', (
    tester,
  ) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);

    await scene.clickAfresh(backupsPart('change'));
    expect(scene.sounds.asked, isEmpty);

    await scene.clickAfresh(backupsPart('cancel'));
    expect(scene.sounds.asked, [AppSound.close]);
  });

  testWidgets('a key is saved', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);

    await scene.clickAfresh(backupsPart('save'));

    expect(scene.sounds.asked, [AppSound.save]);
  });

  testWidgets('a key that S3 refuses fails, each time', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    scene.backups.answers.listFailsWith = _refused;

    for (var time = 0; time < 2; time++) {
      await scene.clickAfresh(backupsPart('save'));
      expect(scene.sounds.asked, [AppSound.error]);
    }
  });

  testWidgets('an empty field fails, each time', (tester) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);
    await clickPart(tester, backupsPart('change'));

    for (var time = 0; time < 2; time++) {
      await scene.clickAfresh(backupsPart('save'));
      expect(scene.sounds.asked, [AppSound.error]);
    }
  });

  testWidgets('a vault that keeps no key and lets none go fails', (
    tester,
  ) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    scene.backups.vault.failure = const SecretStoreFailure(
      SecretStoreProblem.refused,
    );

    for (final name in ['save', 'forget']) {
      await scene.clickAfresh(backupsPart(name));
      expect(scene.sounds.asked, [AppSound.error], reason: name);
    }
  });

  testWidgets('a key is forgotten', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);

    await scene.clickAfresh(backupsPart('forget'));

    expect(scene.sounds.asked, [AppSound.delete]);
  });

  testWidgets('a key asked to be forgotten twice is deleted once', (
    tester,
  ) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    final held = scene.backups.vault.held = Completer();

    await scene.clickAfresh(backupsPart('forget'));
    await clickPart(tester, backupsPart('forget'));
    held.complete();
    await tester.pumpAndSettle();

    expect(scene.sounds.asked, [AppSound.delete]);
  });

  testWidgets('a key forgotten in the middle of a check is only deleted', (
    tester,
  ) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    final held = scene.backups.answers.heldList = Completer();
    scene.backups.answers.listFailsWith = _refused;
    await clickPart(tester, backupsPart('save'));

    await scene.clickAfresh(backupsPart('forget'));
    held.complete();
    await tester.pumpAndSettle();

    expect(scene.sounds.asked, [AppSound.delete]);
  });

  testWidgets('a check given up by an `esquecer` that fails is not heard', (
    tester,
  ) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    final held = scene.backups.answers.heldList = Completer();
    scene.backups.vault.failure = const SecretStoreFailure(
      SecretStoreProblem.refused,
    );
    await clickPart(tester, backupsPart('save'));

    await scene.clickAfresh(backupsPart('forget'));
    held.complete();
    await tester.pumpAndSettle();

    expect(scene.sounds.asked, [AppSound.error]);
  });

  testWidgets('a copy that is not restored fails, each time', (tester) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);
    scene.backups.folder.prepareFailures.addAll([
      for (var time = 0; time < 2; time++)
        const RestoreFailure(RestoreProblem.newer),
    ]);

    for (var time = 0; time < 2; time++) {
      await clickPart(tester, copyPart(0, 'restore'));
      await tester.pump(doubleClickTime);
      await scene.clickAfresh(copyPart(0, 'confirm'));
      expect(scene.sounds.asked, [AppSound.error]);
    }
  });

  testWidgets('a copy that is restored says nothing', (tester) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);
    await clickPart(tester, copyPart(0, 'restore'));

    await tester.pump(doubleClickTime);
    await scene.clickAfresh(copyPart(0, 'confirm'));

    expect(scene.backups.handed, hasLength(1));
    expect(scene.sounds.asked, isEmpty);
  });
}
