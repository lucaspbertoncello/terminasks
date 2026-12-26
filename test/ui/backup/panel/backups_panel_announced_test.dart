import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';

import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_backups_view.dart';
import '../../../support/pump/pump_categories_panel.dart';

/// What the screen reader is told since the last time that this was asked.
List<String> _said(WidgetTester tester) {
  return [for (final said in tester.takeAnnouncements()) said.message];
}

/// What goes wrong in the panel is only written in it: the screen reader has to
/// be told.
void main() {
  testWidgets('a key that S3 refuses, each time', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    scene.backups.answers.listFailsWith = const BucketRefused(
      BackupRefusal(RefusalCause.unknownKey),
    );
    expect(_said(tester), isEmpty);

    for (var time = 0; time < 2; time++) {
      await clickPart(tester, backupsPart('save'));
      expect(_said(tester), ['o S3 não conhece este id de chave']);
    }
  });

  testWidgets('a key that the vault does not let go', (tester) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    scene.backups.vault.failure = const SecretStoreFailure(
      SecretStoreProblem.refused,
    );

    await clickPart(tester, backupsPart('forget'));

    expect(_said(tester), ['não consegui tirar do cofre do sistema']);
  });

  testWidgets('a copy that was not restored, each time', (tester) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);

    for (var time = 0; time < 2; time++) {
      scene.backups.folder.prepareFailures.add(
        const RestoreFailure(RestoreProblem.newer),
      );
      await swapCopy(tester, 0);
      expect(_said(tester), ['esta cópia é de uma versão mais nova do app']);
    }
  });

  testWidgets('a copy that is restored has nothing to tell', (tester) async {
    await BackupsViewScene.pumpWithKey(tester);

    await swapCopy(tester, 0);

    expect(_said(tester), isEmpty);
  });
}
