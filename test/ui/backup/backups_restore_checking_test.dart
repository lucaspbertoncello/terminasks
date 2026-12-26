import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/sample_failures.dart';
import '../../support/backup/vault_with.dart';
import '../../support/pump/pump_until_done.dart';

/// A key that is still being checked when the copy is ready: the startup takes
/// every provider away, and the key would leave with them.
void main() {
  late bool isWanted;

  setUp(() => isWanted = true);

  List<BackupCopy> handedOf(BackupScene scene) => [
    for (final handed in scene.handed) handed.copy,
  ];

  /// Starts to check the [otherKey], and gives what lets S3 answer.
  Future<Completer<void>> startToCheck(
    WidgetTester tester,
    BackupScene scene,
  ) async {
    final held = scene.bucket.answersTo(otherKey).heldList = Completer();
    unawaited(scene.save(otherKey));
    await scene.settle(tester);
    expect(scene.state.isChecking, isTrue);
    return held;
  }

  /// Checks a key while a copy comes, which then arrives. Gives what ends with
  /// the restore, and what lets S3 answer to the key.
  Future<(Future<void>, Completer<void>)> arriveWhileChecking(
    WidgetTester tester,
    BackupScene scene,
  ) async {
    final coming = scene.answers.heldCopies[copyOfYesterday] = Completer();
    final restore = scene.backups.restore(
      copyOfYesterday,
      isWanted: () => isWanted,
    );
    await scene.settle(tester);
    final checking = await startToCheck(tester, scene);

    coming.complete();
    await scene.settle(tester);
    expect(scene.folder.prepared, copyOfYesterday);
    expect(scene.handed, isEmpty);
    return (restore, checking);
  }

  testWidgets('a copy that arrives while a key is checked waits for the key to '
      'be in the vault', (tester) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    final (restore, checking) = await arriveWhileChecking(tester, scene);
    final keeping = scene.vault.held = Completer();
    checking.complete();
    await scene.settle(tester);
    expect(scene.handed, isEmpty);

    keeping.complete();
    await pumpUntilDone(tester, () => restore);

    expect(handedOf(scene), [copyOfYesterday]);
    expect(await keyIn(scene.vault), otherKey);
    await tester.pump(keyNotice);
  });

  testWidgets('a key that S3 refuses does not stop the copy', (tester) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    final (restore, checking) = await arriveWhileChecking(tester, scene);
    scene.bucket.answersTo(otherKey).listFailsWith = const BucketRefused(
      unknownKey,
    );

    checking.complete();
    await pumpUntilDone(tester, () => restore);

    expect(handedOf(scene), [copyOfYesterday]);
    expect(await keyIn(scene.vault), exampleKey);
  });

  testWidgets('a key that is forgotten while it is checked holds the copy no '
      'more', (tester) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    final (restore, checking) = await arriveWhileChecking(tester, scene);

    await pumpUntilDone(tester, scene.backups.forgetKey);
    await pumpUntilDone(tester, () => restore);

    expect(handedOf(scene), [copyOfYesterday]);
    checking.complete();
    await tester.pump(keyNotice);
    expect(await keyIn(scene.vault), isNull);
  });

  testWidgets('given up while the key is checked, the copy is let go, and the '
      'key is saved', (tester) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    final (restore, checking) = await arriveWhileChecking(tester, scene);

    isWanted = false;
    checking.complete();
    await pumpUntilDone(tester, () => restore);

    expect(scene.handed, isEmpty);
    expect(scene.folder.prepared, isNull);
    expect(await keyIn(scene.vault), otherKey);
    await tester.pump(keyNotice);
  });

  testWidgets('leaving while the key is checked lets the copy go', (
    tester,
  ) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    final (restore, _) = await arriveWhileChecking(tester, scene);

    scene.container.dispose();
    await pumpUntilDone(tester, () => restore);

    expect(scene.handed, isEmpty);
    expect(scene.folder.prepared, isNull);
    expect(scene.errors.all, isEmpty);
  });

  testWidgets('a key that begins to be checked while the writes end is waited '
      'for too', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    final write = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => write.future));
    final restore = scene.backups.restore(copyOfToday, isWanted: () => true);
    await scene.settle(tester);
    final checking = await startToCheck(tester, scene);

    write.complete();
    await scene.settle(tester);
    expect(scene.handed, isEmpty);

    checking.complete();
    await pumpUntilDone(tester, () => restore);
    expect(handedOf(scene), [copyOfToday]);
    expect(await keyIn(scene.vault), otherKey);
    await tester.pump(keyNotice);
  });
}
