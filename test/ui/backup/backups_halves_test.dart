import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/backup/backup_bucket_provider.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/bucket_calls.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/sample_failures.dart';
import '../../support/backup/vault_with.dart';
import '../../support/fakes/fake_backup_bucket.dart';
import '../../support/fakes/fake_backup_folder.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/pump/pump_until_done.dart';

/// What waits 15 minutes is only the half that failed: the copy, or the sending.
void main() {
  testWidgets('a copy that is made in the second try goes up', (tester) async {
    final scene = await BackupScene.open(copies: []);
    scene.folder.failsWith = diskFull;
    await scene.run(tester);
    expect(scene.bucket.calls, [listCall]);

    await scene.pass(tester, backupPause);
    expect(scene.bucket.calls, [listCall]);

    scene.folder.failsWith = null;
    await scene.pass(tester, backupPause);
    expect(scene.answers.copies, [copyMadeNow]);
    // Not disposed: a timer that was left would fail the test.
  });

  testWidgets('so do the ones of a folder that is read only in the second '
      'try', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.folder.readFailsWith = noFolder;
    await scene.run(tester);
    expect(scene.bucket.calls, [listCall]);

    scene.folder.readFailsWith = null;
    await scene.pass(tester, backupPause);
    expect(scene.folder.written, isEmpty);
    expect(scene.answers.copies, [copyOfToday]);
    // Not disposed: a timer that was left would fail the test.
  });

  testWidgets('with no key, it is told of when it is made in the second '
      'try', (tester) async {
    final scene = await BackupScene.open(copies: [], hasKey: false);
    scene.folder.failsWith = diskFull;
    await scene.run(tester);
    scene.folder.failsWith = null;

    await scene.pass(tester, backupPause);

    expect(scene.told, [diskFullText, 'sem cópia de segurança no S3 · :copia']);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('it does not go up with a key that S3 refused', (tester) async {
    final scene = await BackupScene.open();
    scene.folder.failsWith = diskFull;
    scene.answers.listFailsWith = const BucketRefused(unknownKey);
    await scene.run(tester);
    expect(scene.bucket.calls, [listCall]);

    await scene.pass(tester, backupPause);
    expect(scene.bucket.calls, [listCall]);

    scene.folder.failsWith = null;
    await scene.pass(tester, backupPause);
    expect(scene.folder.written, [copyMadeNow]);
    expect(scene.bucket.calls, [listCall]);
  });

  testWidgets('nor with one that S3 refused after the list', (tester) async {
    final scene = await BackupScene.open();
    scene.folder.failsWith = diskFull;
    scene.answers.copyFailsWith[copyOfYesterday] = const BucketRefused(
      noPermission,
    );
    await scene.run(tester);
    expect(scene.bucket.calls, hasLength(2));

    scene.folder.failsWith = null;
    await scene.pass(tester, backupPause);
    expect(scene.folder.written, [copyMadeNow]);
    expect(scene.bucket.calls, hasLength(2));
  });

  testWidgets('a silent S3 does not make the copy be looked for again', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.listFailsWith = const BucketUnreachable();
    await scene.run(tester);
    expect(scene.folder.tidied, 1);

    scene.answers.listFailsWith = null;
    await scene.pass(tester, backupPause);

    expect(scene.answers.copies, [copyOfToday]);
    expect(scene.folder.tidied, 1);
  });

  testWidgets('looking never needs the data, nor does trying again', (
    tester,
  ) async {
    // No database is given: asking for it would throw.
    final bucket = FakeBackupBucket();
    bucket.answersTo(exampleKey).listFailsWith = const BucketUnreachable();
    final container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        backupFolderProvider.overrideWithValue(FakeBackupFolder()),
        secretStoreProvider.overrideWithValue(await vaultWith(exampleKey)),
        backupBucketProvider.overrideWithValue(bucket),
        readNowProvider.overrideWithValue(() => measuredMoment),
      ],
    );
    await pumpUntilDone(tester, container.read(backupsProvider.notifier).look);
    expect(container.read(backupsProvider).bucket, isA<BucketSilent>());

    await tester.pump(backupPause);
    await tester.pump(Duration.zero);

    expect(bucket.calls, [listCall, listCall]);
    container.dispose();
  });
}
