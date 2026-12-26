import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/ui/backup/backups_state.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/bucket_calls.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/sample_failures.dart';
import '../../support/pump/pump_until_done.dart';

const RestoreFailure _damaged = RestoreFailure(RestoreProblem.damaged);
const RestoreFailure _newer = RestoreFailure(RestoreProblem.newer);
final CopyProblem _damagedYesterday = (
  copy: copyOfYesterday,
  text: 'esta cópia está estragada',
);

/// The app with the copy of the day before on this computer, broken, and also
/// in the bucket.
Future<BackupScene> _openWithBrokenCopy(WidgetTester tester) async {
  final scene = await BackupScene.open(copies: [copyOfYesterday]);
  await scene.look(tester);
  expect(scene.answers.copies, [copyOfYesterday]);
  scene.folder
    ..asksForFiles = true
    ..prepareFailures.add(_damaged);
  return scene;
}

void main() {
  testWidgets('a copy that is broken here gives its place to the one in the '
      'bucket, and is restored', (tester) async {
    final scene = await _openWithBrokenCopy(tester);
    final held = scene.answers.heldCopies[copyOfYesterday] = Completer();

    unawaited(scene.backups.restore(copyOfYesterday, isWanted: () => true));
    await scene.settle(tester);
    expect(scene.state.fetching, copyOfYesterday);

    held.complete();
    await scene.settle(tester);

    expect(scene.bucket.calls.last, fetchYesterdayCall);
    expect(scene.folder.written, [copyOfYesterday]);
    expect(scene.state.onDisk, [copyOfYesterday]);
    expect(scene.state.copyProblem, isNull);
    expect(scene.handed.single.copy, copyOfYesterday);
  });

  for (final (what, change, reported)
      in <(String, void Function(BackupScene), Object?)>[
        (
          'is broken too',
          (scene) => scene.folder.prepareFailures.add(_damaged),
          null,
        ),
        (
          'is refused for another reason',
          (scene) => scene.folder.prepareFailures.add(_newer),
          null,
        ),
        (
          'does not come',
          (scene) => scene.answers.copyFailsWith[copyOfYesterday] =
              const BucketUnreachable(),
          null,
        ),
        (
          'does not fit on the disk',
          (scene) => scene.folder.failsWith = diskFull,
          diskFull,
        ),
      ]) {
    testWidgets('when the one in the bucket $what, the copy is still '
        'broken', (tester) async {
      final scene = await _openWithBrokenCopy(tester);
      change(scene);

      await scene.restore(tester, copyOfYesterday);

      expect(scene.bucket.calls.where((call) => call == fetchYesterdayCall), [
        if (reported == null) fetchYesterdayCall,
      ]);
      expect(scene.state.copyProblem, _damagedYesterday);
      expect(scene.state.fetching, isNull);
      expect(scene.errors.errors, [?reported]);
      expect(scene.handed, isEmpty);
    });
  }

  testWidgets('a broken copy that is only on this computer asks nothing of '
      'S3', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);
    scene.folder.prepareFailures.add(_damaged);

    await scene.restore(tester, copyOfToday);

    expect(scene.state.copyProblem?.text, _damagedYesterday.text);
    expect(scene.bucket.calls, isEmpty);
  });

  testWidgets('nor does one that the bucket, with a key, does not have', (
    tester,
  ) async {
    // It never goes to the bucket.
    final aside = copyNamed('2026-12-24-090000-antes-de-restaurar.sqlite');
    final scene = await BackupScene.open(copies: [aside, copyOfToday]);
    await scene.look(tester);
    expect(scene.answers.copies, [copyOfToday]);
    scene.folder.prepareFailures.add(_damaged);
    final calls = [...scene.bucket.calls];

    await scene.restore(tester, aside);

    expect(scene.bucket.calls, calls);
    expect(scene.state.copyProblem, (
      copy: aside,
      text: _damagedYesterday.text,
    ));
    expect(scene.handed, isEmpty);
  });

  testWidgets('given up while a broken copy is prepared, the one in the '
      'bucket is not asked for', (tester) async {
    final scene = await _openWithBrokenCopy(tester);

    await pumpUntilDone(
      tester,
      () => scene.backups.restore(
        copyOfYesterday,
        // Until the copy is found broken.
        isWanted: () => scene.folder.prepareFailures.isNotEmpty,
      ),
    );

    expect(scene.folder.prepareFailures, isEmpty);
    expect(scene.bucket.calls, isNot(contains(fetchYesterdayCall)));
    expect(scene.folder.written, isEmpty);
    expect(scene.state.copyProblem, isNull);
    expect(scene.handed, isEmpty);
  });

  testWidgets('a copy of a newer version does not come again', (tester) async {
    final scene = await _openWithBrokenCopy(tester);
    scene.folder.prepareFailures
      ..clear()
      ..add(_newer);

    await scene.restore(tester, copyOfYesterday);

    expect(scene.bucket.calls, isNot(contains(fetchYesterdayCall)));
    expect(scene.state.copyProblem?.text, RestoreProblem.newer.text);
  });

  testWidgets('one that just came from the bucket broken does not come '
      'again', (tester) async {
    final scene = await BackupScene.openWithOneInBucket(tester);
    scene.folder.prepareFailures.add(_damaged);

    await scene.restore(tester, copyOfYesterday);

    expect(scene.bucket.calls.where((call) => call == fetchYesterdayCall), [
      fetchYesterdayCall,
    ]);
    expect(scene.state.copyProblem, _damagedYesterday);
    expect(scene.handed, isEmpty);
  });
}
