import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/day_copies.dart';
import '../../support/pump/pump_until_done.dart';

/// The panel closed, or the app, in the middle of a restore: nothing changes.
void main() {
  late bool isWanted;

  setUp(() => isWanted = true);

  /// Starts to restore the copy that is only in the bucket, and stops while it
  /// comes. Gives what ends with the restore, and what lets the copy come.
  Future<(Future<void>, Completer<void>)> startToFetch(
    WidgetTester tester,
    BackupScene scene,
  ) async {
    final held = scene.answers.heldCopies[copyOfYesterday] = Completer();
    final restore = scene.backups.restore(
      copyOfYesterday,
      isWanted: () => isWanted,
    );
    await scene.settle(tester);
    expect(scene.state.fetching, copyOfYesterday);
    return (restore, held);
  }

  void expectNothingChanged(BackupScene scene) {
    expect(scene.folder.prepared, isNull);
    expect(scene.handed, isEmpty);
    expect(scene.state.copyProblem, isNull);
    expect(scene.state.fetching, isNull);
    expect(scene.errors.all, isEmpty);
  }

  testWidgets('given up while the copy comes, it stays on this computer, and '
      'is not prepared', (tester) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    // It would say so.
    scene.folder.prepareFailures.add(
      const RestoreFailure(RestoreProblem.newer),
    );
    final (restore, held) = await startToFetch(tester, scene);

    isWanted = false;
    held.complete();
    await pumpUntilDone(tester, () => restore);

    expectNothingChanged(scene);
    expect(scene.folder.prepareFailures, hasLength(1));
    expect(scene.state.onDisk, [copyOfToday, copyOfYesterday]);
  });

  testWidgets('given up once, it is not wanted again by who opens the panel '
      'before the copy comes', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    // Not wanted the first time that it asks, and wanted in all the others.
    var questions = 0;

    await pumpUntilDone(
      tester,
      () => scene.backups.restore(copyOfToday, isWanted: () => questions++ > 0),
    );

    expectNothingChanged(scene);
  });

  testWidgets('given up while the copy comes, what goes wrong with it is not '
      'told', (tester) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    scene.answers.copyFailsWith[copyOfYesterday] = const BucketUnreachable();
    final (restore, held) = await startToFetch(tester, scene);

    isWanted = false;
    held.complete();
    await pumpUntilDone(tester, () => restore);

    expectNothingChanged(scene);
  });

  testWidgets('given up while the copy is prepared, it is let go', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    var wasPrepared = false;

    await pumpUntilDone(
      tester,
      () => scene.backups.restore(
        copyOfToday,
        isWanted: () {
          wasPrepared = scene.folder.prepared != null;
          return !wasPrepared;
        },
      ),
    );

    expect(wasPrepared, isTrue);
    expectNothingChanged(scene);
  });

  testWidgets('given up while the writes end, it is let go', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    final write = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => write.future));
    final restore = scene.backups.restore(
      copyOfToday,
      isWanted: () => isWanted,
    );
    await scene.settle(tester);
    expect(scene.folder.prepared, copyOfToday);

    isWanted = false;
    write.complete();
    await pumpUntilDone(tester, () => restore);

    expectNothingChanged(scene);
  });

  testWidgets('another restore in the middle of one is ignored, and one after '
      'it is not', (tester) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    final (restore, held) = await startToFetch(tester, scene);

    await scene.restore(tester, copyOfToday);
    expect(scene.handed, isEmpty);
    expect(scene.state.fetching, copyOfYesterday);

    held.complete();
    await pumpUntilDone(tester, () => restore);
    expect([for (final handed in scene.handed) handed.copy], [copyOfYesterday]);

    await scene.restore(tester, copyOfToday);
    expect(scene.handed, hasLength(2));
  });

  testWidgets('leaving while the copy comes ends it, with nothing told', (
    tester,
  ) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    final (restore, _) = await startToFetch(tester, scene);

    scene.container.dispose();
    await pumpUntilDone(tester, () => restore);

    expect(scene.folder.written, isEmpty);
    expect(scene.folder.prepared, isNull);
    expect(scene.handed, isEmpty);
    expect(scene.errors.all, isEmpty);
  });

  testWidgets('leaving while the writes end lets the copy go', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    final write = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => write.future));
    final restore = scene.backups.restore(
      copyOfToday,
      isWanted: () => isWanted,
    );
    await scene.settle(tester);
    expect(scene.folder.prepared, copyOfToday);

    scene.container.dispose();
    write.complete();
    await pumpUntilDone(tester, () => restore);

    expect(scene.folder.prepared, isNull);
    expect(scene.handed, isEmpty);
  });
}
