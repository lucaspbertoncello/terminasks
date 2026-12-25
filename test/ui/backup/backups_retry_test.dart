import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/sample_failures.dart';

const Duration _instant = Duration(milliseconds: 1);

void main() {
  testWidgets('it is tried again in 15 minutes, until it is made', (
    tester,
  ) async {
    final scene = await BackupScene.open();
    scene.folder.failsWith = diskFull;
    await scene.run(tester);
    scene.folder.failsWith = null;

    await scene.pass(tester, backupPause - _instant);
    expect(scene.folder.written, isEmpty);
    await scene.pass(tester, _instant);

    expect(scene.folder.written, [copyMadeNow]);
    expect(
      scene.container.read(backupsProvider),
      BackupsState(onDisk: [copyMadeNow, copyOfYesterday]),
    );
    // Not disposed: a timer that was left would fail the test.
  });

  testWidgets('each reason is told once', (tester) async {
    final scene = await BackupScene.open();
    final told = <String>[];
    scene.container.listen(statusMessageProvider, (_, message) {
      if (message != null) {
        told.add(message.text);
      }
    });

    scene.folder.failsWith = diskFull;
    await scene.run(tester);
    await scene.pass(tester, backupPause);
    expect(scene.errors.errors, [diskFull, diskFull]);
    expect(told, [diskFullText]);

    scene.folder.failsWith = noFolder;
    await scene.pass(tester, backupPause);
    scene.folder.failsWith = diskFull;
    await scene.pass(tester, backupPause);
    expect(told, [diskFullText, noFolderText]);
    scene.container.dispose();
  });

  testWidgets('asked before the 15 minutes, it counts them again', (
    tester,
  ) async {
    final scene = await BackupScene.open();
    scene.folder.failsWith = diskFull;
    await scene.run(tester);
    await scene.pass(tester, const Duration(minutes: 10));
    await scene.run(tester);
    expect(scene.errors.all, hasLength(2));

    await scene.pass(tester, backupPause - _instant);
    expect(scene.errors.all, hasLength(2));
    await scene.pass(tester, _instant);
    expect(scene.errors.all, hasLength(3));
    scene.container.dispose();
  });
}
