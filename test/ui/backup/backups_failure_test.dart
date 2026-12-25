import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/sample_failures.dart';
import '../../support/fakes/fake_backup_folder.dart';

const Duration _instant = Duration(milliseconds: 1);

void main() {
  testWidgets('a copy that fails is known, told for 7 s and reported once', (
    tester,
  ) async {
    final scene = await BackupScene.open();
    scene.folder.failsWith = diskFull;

    await scene.run(tester);

    expect(
      scene.container.read(backupsProvider),
      BackupsState(onDisk: [copyOfYesterday], problem: BackupProblem.diskFull),
    );
    final message = scene.container.read(statusMessageProvider);
    expect(message?.text, diskFullText);
    expect(message?.kind, StatusMessageKind.failure);
    expect(scene.errors.errors, [diskFull]);
    expect(scene.folder.tidied, 0);
    await tester.pump(const Duration(seconds: 7) - _instant);
    expect(scene.container.read(statusMessageProvider), isNotNull);
    await tester.pump(_instant);
    expect(scene.container.read(statusMessageProvider), isNull);
    scene.container.dispose();
  });

  testWidgets('it is told after the message that is on the bar', (
    tester,
  ) async {
    final scene = await BackupScene.open();
    scene.folder.failsWith = diskFull;
    scene.container.read(statusMessageProvider.notifier).show('salvo');

    await scene.run(tester);

    expect(scene.container.read(statusMessageProvider)?.text, 'salvo');
    await tester.pump(const Duration(seconds: 3));
    expect(scene.container.read(statusMessageProvider)?.text, diskFullText);
    scene.container.dispose();
  });

  testWidgets('a folder that cannot be read is a copy that failed, and '
      'what was known stays', (tester) async {
    final scene = await BackupScene.open();
    await scene.run(tester);
    scene.folder.readFailsWith = noFolder;

    await scene.run(tester);

    expect(
      scene.container.read(backupsProvider),
      BackupsState(
        onDisk: [copyMadeNow, copyOfYesterday],
        problem: BackupProblem.folder,
      ),
    );
    expect(scene.container.read(statusMessageProvider)?.text, noFolderText);
    expect(scene.errors.errors, [noFolder]);

    scene.folder.readFailsWith = null;
    await scene.pass(tester, backupPause);
    expect(scene.container.read(backupsProvider).problem, isNull);
    // Not disposed: a timer that was left would fail the test.
  });

  testWidgets('what nobody foresaw is a copy that failed too', (tester) async {
    final scene = await BackupScene.open();
    scene.folder.failsWith = StateError('nobody foresaw it');

    await scene.run(tester);

    expect(scene.container.read(backupsProvider).problem, BackupProblem.other);
    expect(scene.errors.errors, [scene.folder.failsWith]);
    scene.container.dispose();
  });

  for (final (what, fail) in <(String, void Function(FakeBackupFolder))>[
    ('tidying', (folder) => folder.tidyFailsWith = noFolder),
    ('reading again', (folder) => folder.readAfterTidyFailsWith = noFolder),
  ]) {
    testWidgets('with the copy made, a failure on $what is only reported', (
      tester,
    ) async {
      final scene = await BackupScene.open();
      fail(scene.folder);

      await scene.run(tester);

      expect(
        scene.container.read(backupsProvider),
        BackupsState(onDisk: [copyMadeNow, copyOfYesterday]),
      );
      expect(scene.container.read(statusMessageProvider), isNull);
      expect(scene.errors.errors, [noFolder]);
      // Not disposed: a timer that was left would fail the test.
    });
  }
}
