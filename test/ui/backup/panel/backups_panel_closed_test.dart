import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../../support/backup/day_copies.dart';
import '../../../support/backup/example_key.dart';
import '../../../support/backup/fake_backups.dart';
import '../../../support/backup/vault_with.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_backups_view.dart';
import '../../../support/pump/pump_categories_panel.dart';
import '../../../support/pump/type_key.dart';

const BucketRefused _wrongSecret = BucketRefused(
  BackupRefusal(RefusalCause.wrongSecret),
);

/// What was on its way when the panel closed, and what is left of it when it
/// opens again.
void main() {
  testWidgets('a copy that comes after the panel closed is not restored, also '
      'when it is open again', (tester) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);
    final held = Completer<void>();
    scene.backups.answers.heldCopies[copyOfYesterday] = held;
    await clickPart(tester, copyPart(1, 'restore'));
    await clickPart(tester, copyPart(1, 'confirm'));

    await scene.close();
    await scene.open();
    held.complete();
    await tester.pumpAndSettle();

    expect(scene.state.onDisk, contains(copyOfYesterday));
    expect(scene.backups.handed, isEmpty);
  });

  testWidgets('what was wrong with a copy is gone when it opens again', (
    tester,
  ) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);
    scene.backups.folder.prepareFailures.add(
      const RestoreFailure(RestoreProblem.newer),
    );
    await clickPart(tester, copyPart(0, 'restore'));
    await clickPart(tester, copyPart(0, 'confirm'));
    expect(scene.state.copyProblem, isNotNull);

    await scene.close();
    await scene.open();

    expect(scene.state.copyProblem, isNull);
  });

  testWidgets('a key that is accepted after the panel closed is saved', (
    tester,
  ) async {
    final scene = await BackupsViewScene.pump(tester, FakeBackups());
    final held = scene.backups.answers.heldList = Completer();
    await typeKey(tester);
    await clickPart(tester, backupsPart('save'));

    await scene.close();
    expect(scene.state.isChecking, isTrue);
    held.complete();
    await tester.pumpAndSettle();

    expect(await keyIn(scene.backups.vault), exampleKey);
  });

  testWidgets('a key that is refused after the panel closed says why when it '
      'opens again', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    final held = scene.backups.answers.heldList = Completer();
    scene.backups.answers.listFailsWith = _wrongSecret;
    await clickPart(tester, backupsPart('save'));

    await scene.close();
    held.complete();
    await tester.pumpAndSettle();
    await scene.open();

    expect(
      writtenIn(tester, backupsPart('note')),
      'a chave secreta não é a deste id.',
    );
    expect(hasFocus(tester, backupsPart('secretField')), isTrue);
    expect(textIn(tester, backupsPart('secretField')), isEmpty);
  });

  testWidgets('closing it with the reason in sight gives up the key, and what '
      'was typed goes', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    scene.backups.answers.listFailsWith = _wrongSecret;
    await clickPart(tester, backupsPart('save'));
    expect(scene.state.keyProblem, isNotNull);

    await scene.close();
    expect(scene.state.keyProblem, isNull);
    await scene.open();
    expect(backupsPart('secretField'), findsNothing);

    await clickPart(tester, backupsPart('change'));
    expect(fieldsOfKey(tester), [exampleKey.bucket, '', '']);
  });

  for (final isOpenAgain in [false, true]) {
    final how = isOpenAgain ? 'closed and open again' : 'closed';
    testWidgets('with the panel $how, the end of a check and of a copy that '
        'was coming say nothing', (tester) async {
      final scene = await BackupsViewScene.pumpTyped(tester);
      final answers = scene.backups.answers;
      final copy = answers.heldCopies[copyOfYesterday] = Completer();
      final check = answers.heldList = Completer();
      answers
        ..listFailsWith = _wrongSecret
        ..copyFailsWith[copyOfYesterday] = const BucketUnreachable();
      await clickPart(tester, copyPart(1, 'restore'));
      await clickPart(tester, copyPart(1, 'confirm'));
      await clickPart(tester, backupsPart('save'));
      await scene.close();
      if (isOpenAgain) {
        await scene.open();
      }
      scene.sounds.clear();

      copy.complete();
      check.complete();
      await tester.pumpAndSettle();

      expect(scene.state.fetching, isNull);
      expect(scene.state.isChecking, isFalse);
      expect(scene.sounds.asked, isEmpty);
    });
  }
}
