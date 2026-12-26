import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/sample_failures.dart';
import '../../support/backup/vault_with.dart';
import '../../support/pump/pump_until_done.dart';

/// Closing the app, or restoring a copy: every provider leaves at once, with
/// what is under way. It never waits, and leaves no message, no error and no
/// timer behind.
void main() {
  /// Closes the app in the middle of [underWay], which then has to end by
  /// itself.
  Future<void> leave(
    WidgetTester tester,
    BackupScene scene,
    Future<void> underWay,
  ) async {
    await scene.settle(tester);
    scene.container.dispose();
    await pumpUntilDone(tester, () => underWay);
    await scene.settle(tester);

    expect(scene.told, isEmpty);
    expect(scene.errors.all, isEmpty);
  }

  testWidgets('leaving while the list comes ends it', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.heldList = Completer();

    await leave(tester, scene, scene.backups.run());

    expect(scene.bucket.calls, hasLength(1));
  });

  testWidgets('leaving while a copy goes up ends it, and the next one does '
      'not go', (tester) async {
    final scene = await BackupScene.open(
      copies: [copyOfToday, copyOfYesterday],
    );
    scene.answers.heldCopies[copyOfToday] = Completer();

    await leave(tester, scene, scene.backups.run());

    expect(scene.bucket.calls, hasLength(2));
    expect(scene.answers.copies, isEmpty);
  });

  testWidgets('leaving while the vault is read asks nothing of S3', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    final held = scene.vault.held = Completer();
    final run = scene.backups.run();
    await scene.settle(tester);
    scene.container.dispose();
    held.complete();

    await leave(tester, scene, run);

    expect(scene.bucket.calls, isEmpty);
  });

  testWidgets('leaving while the folder is looked at asks nothing of '
      'S3', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.folder.readFailsWith = noFolder;
    final look = scene.backups.look();
    scene.container.dispose();

    await pumpUntilDone(tester, () => look);

    expect(scene.bucket.calls, isEmpty);
    expect(scene.errors.all, isEmpty);
  });

  testWidgets('leaving while a key is checked does not save it', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday], hasKey: false);
    scene.answers.heldList = Completer();
    final saved = scene.save(exampleKey);
    expect(scene.state.isChecking, isTrue);

    await leave(tester, scene, saved);

    expect(scene.vault.secret, isNull);
  });

  testWidgets('leaving while a key goes to the vault lets it get there', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday], hasKey: false);
    final held = scene.vault.held = Completer();
    final saved = scene.save(exampleKey);
    await scene.settle(tester);
    scene.container.dispose();
    held.complete();

    await leave(tester, scene, saved);

    expect(await keyIn(scene.vault), exampleKey);
    expect(scene.bucket.calls, hasLength(1));
  });

  testWidgets('leaving while a key is forgotten lets it go', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    final held = scene.vault.held = Completer();
    final forgotten = scene.backups.forgetKey();
    await scene.settle(tester);
    scene.container.dispose();
    held.complete();

    await leave(tester, scene, forgotten);

    expect(scene.vault.secret, isNull);
  });

  testWidgets('leaving takes away the wait of the next try', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.listFailsWith = const BucketUnreachable();
    await scene.look(tester);
    expect(scene.state.bucket, isA<BucketSilent>());

    // A timer that was left would fail the test.
    scene.container.dispose();
  });
}
