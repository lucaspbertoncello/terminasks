import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/bucket_calls.dart';
import '../../support/backup/day_copies.dart';

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  testWidgets('asked in the middle of a turn, it gives one more at the '
      'end', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.copies.add(copyOfToday);

    final held = scene.answers.heldList = Completer();
    for (var time = 0; time < 3; time++) {
      unawaited(scene.backups.look());
      await scene.settle(tester);
      expect(scene.bucket.calls, [listCall]);
    }

    held.complete();
    await scene.settle(tester);
    expect(scene.bucket.calls, [listCall, listCall]);

    await scene.look(tester);
    expect(scene.bucket.calls, [listCall, listCall, listCall]);
  });

  testWidgets('the copy of the day does not wait for one that is going up', (
    tester,
  ) async {
    final scene = await BackupScene.open();
    final held = scene.answers.heldCopies[copyOfYesterday] = Completer();
    unawaited(scene.backups.look());
    await scene.settle(tester);
    expect(scene.bucket.calls, [listCall, sendYesterdayCall]);

    unawaited(scene.backups.run());
    await scene.pass(tester, Duration.zero);
    expect(scene.state.onDisk, [copyMadeNow, copyOfYesterday]);
    expect(scene.bucket.calls, [listCall, sendYesterdayCall]);

    held.complete();
    await scene.settle(tester);
    expect(scene.answers.copies, [copyOfYesterday, copyMadeNow]);
  });

  testWidgets('what nobody foresaw goes to who asked, and does not hold the '
      'next time', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    final surprise = scene.answers.listFailsWith = StateError('surprise');

    Object? thrown;
    unawaited(scene.backups.look().catchError((Object e) => thrown = e));
    await scene.settle(tester);
    expect(thrown, same(surprise));

    scene.answers.listFailsWith = null;
    await scene.look(tester);
    expect(scene.answers.copies, [copyOfToday]);
  });
}
