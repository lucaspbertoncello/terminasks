import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/bucket_calls.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/sample_failures.dart';

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  testWidgets('what the bucket does not have goes up, the newest first', (
    tester,
  ) async {
    final onBoth = copyNamed('2026-12-22-081200.sqlite');
    final onlyThere = copyNamed('2026-12-21-081200.sqlite');
    final scene = await BackupScene.open(
      copies: [
        copyOfYesterday,
        copyOfToday,
        onBoth,
        copyNamed('2026-12-24-070000-antes-de-restaurar.sqlite'),
        copyNamed('2026-11-24-081200.sqlite'),
      ],
    );
    scene.answers.copies.addAll([onBoth, onlyThere]);

    await scene.run(tester);

    expect(scene.bucket.calls, [listCall, sendTodayCall, sendYesterdayCall]);
    expect(
      scene.state.bucket,
      BucketListed(
        bucket: 'examplebucket',
        copies: [copyOfToday, copyOfYesterday, onBoth, onlyThere],
      ),
    );
    expect(scene.told, isEmpty);
    expect(scene.errors.all, isEmpty);
  });

  testWidgets('the copy that was just made goes up too', (tester) async {
    final scene = await BackupScene.open();

    await scene.run(tester);

    expect(scene.answers.copies, [copyMadeNow, copyOfYesterday]);
  });

  testWidgets('one goes at a time, and enters the list when it is there', (
    tester,
  ) async {
    final scene = await BackupScene.open(
      copies: [copyOfToday, copyOfYesterday],
    );
    final held = scene.answers.heldCopies[copyOfToday] = Completer();
    unawaited(scene.backups.look());
    await scene.settle(tester);
    expect(scene.bucket.calls, [listCall, sendTodayCall]);
    expect(
      scene.state.bucket,
      BucketListed(bucket: 'examplebucket', copies: const []),
    );

    final heldLast = scene.answers.heldCopies[copyOfYesterday] = Completer();
    held.complete();
    await scene.settle(tester);
    expect(scene.bucket.calls, [listCall, sendTodayCall, sendYesterdayCall]);
    expect(
      scene.state.bucket,
      BucketListed(bucket: 'examplebucket', copies: [copyOfToday]),
    );

    heldLast.complete();
    await scene.settle(tester);
  });

  testWidgets('it is looking until the first list, which then stays while it '
      'is asked for again', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.heldList = Completer();
    unawaited(scene.backups.look());
    await scene.settle(tester);
    expect(scene.state.bucket, const BucketLooking(bucket: 'examplebucket'));

    scene.answers.heldList?.complete();
    await scene.settle(tester);
    final listed = BucketListed(bucket: 'examplebucket', copies: [copyOfToday]);
    expect(scene.state.bucket, listed);

    final held = scene.answers.heldList = Completer();
    unawaited(scene.backups.look());
    await scene.settle(tester);
    expect(scene.bucket.calls, [listCall, sendTodayCall, listCall]);
    expect(scene.state.bucket, listed);
    held.complete();
    await scene.settle(tester);
  });

  testWidgets('a copy that cannot be read is reported, and the next one '
      'goes', (tester) async {
    final scene = await BackupScene.open(
      copies: [copyOfToday, copyOfYesterday],
    );
    scene.answers.copyFailsWith[copyOfToday] = noFolder;

    await scene.look(tester);

    expect(scene.errors.errors, [noFolder]);
    expect(
      scene.state.bucket,
      BucketListed(bucket: 'examplebucket', copies: [copyOfYesterday]),
    );
    expect(scene.told, isEmpty);
  });

  testWidgets('what S3 refused before is there until all of it goes', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.copyFailsWith[copyOfToday] = const BucketRefused(
      noPermission,
    );
    await scene.look(tester);
    scene.answers.copyFailsWith.clear();

    final held = scene.answers.heldCopies[copyOfToday] = Completer();
    unawaited(scene.backups.look());
    await scene.settle(tester);
    expect(
      scene.state.bucket,
      BucketListed(
        bucket: 'examplebucket',
        copies: const [],
        refusal: noPermission,
      ),
    );

    held.complete();
    await scene.settle(tester);
    expect(
      scene.state.bucket,
      BucketListed(bucket: 'examplebucket', copies: [copyOfToday]),
    );
    // The bar told it for its 7 s.
    await tester.pump(const Duration(seconds: 7));
  });

  testWidgets('what S3 refused before stays when a copy cannot be read', (
    tester,
  ) async {
    final scene = await BackupScene.open(
      copies: [copyOfToday, copyOfYesterday],
    );
    scene.answers.copyFailsWith[copyOfToday] = const BucketRefused(
      noPermission,
    );
    await scene.look(tester);

    scene.answers.copyFailsWith[copyOfToday] = noFolder;
    await scene.look(tester);
    expect(
      scene.state.bucket,
      BucketListed(
        bucket: 'examplebucket',
        copies: [copyOfYesterday],
        refusal: noPermission,
      ),
    );
    // The bar told it for its 7 s.
    await tester.pump(const Duration(seconds: 7));
  });
}
