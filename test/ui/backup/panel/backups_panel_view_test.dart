import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';

import '../../../support/backup/day_copies.dart';
import '../../../support/backup/fake_backups.dart';
import '../../../support/input/has_focus.dart';
import '../../../support/oracle/measured_moment.dart';
import '../../../support/pump/pump_backups_panel.dart';
import '../../../support/pump/pump_backups_view.dart';
import '../../../support/pump/pump_categories_panel.dart';

const BucketRefused _wrongSecret = BucketRefused(
  BackupRefusal(RefusalCause.wrongSecret),
);

/// The panel with its providers and no database open.
void main() {
  testWidgets('it reads the folder and the bucket when it opens', (
    tester,
  ) async {
    await BackupsViewScene.pumpWithKey(tester);

    expect(writtenIn(tester, backupsPart('state:0')), 'hoje, 08:12');
    expect(backupsPart('copy:1'), findsOne);
  });

  testWidgets('with no key, the fields come once the vault answers, with the '
      'focus in the bucket', (tester) async {
    final backups = FakeBackups();
    final held = backups.vault.held = Completer();
    await BackupsViewScene.pump(tester, backups);
    expect(backupsPart('bucketField'), findsNothing);

    held.complete();
    await tester.pumpAndSettle();

    expect(hasFocus(tester, backupsPart('bucketField')), isTrue);
  });

  testWidgets('what is of today is of yesterday after midnight', (
    tester,
  ) async {
    var now = measuredMoment;
    await BackupsViewScene.pump(tester, FakeBackups(), now: () => now);
    expect(writtenIn(tester, backupsPart('state:0')), 'hoje, 08:12');

    now = measuredMoment.add(const Duration(days: 1));
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();

    expect(writtenIn(tester, backupsPart('state:0')), contains('ontem'));
  });

  testWidgets('it hands to the startup the copy that comes', (tester) async {
    final scene = await BackupsViewScene.pumpWithKey(tester);

    await clickPart(tester, copyPart(1, 'restore'));
    await clickPart(tester, copyPart(1, 'confirm'));

    expect(scene.backups.handed.single.copy, copyOfYesterday);
  });

  testWidgets('`cancelar` after a key that S3 refused takes the fields away', (
    tester,
  ) async {
    final scene = await BackupsViewScene.pumpTyped(tester);
    scene.backups.answers.listFailsWith = _wrongSecret;
    await clickPart(tester, backupsPart('save'));
    expect(scene.state.keyProblem, isNotNull);

    await clickPart(tester, backupsPart('cancel'));

    expect(scene.state.keyProblem, isNull);
    expect(backupsPart('secretField'), findsNothing);
    expect(hasFocus(tester, backupsPart('change')), isTrue);
  });
}
