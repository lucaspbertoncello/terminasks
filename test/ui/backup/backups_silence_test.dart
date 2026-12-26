import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/bucket_calls.dart';
import '../../support/backup/day_copies.dart';

const Duration _instant = Duration(milliseconds: 1);

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  testWidgets('with no answer, nothing is told, and it is tried again in 15 '
      'minutes', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.listFailsWith = const BucketUnreachable();

    await scene.run(tester);
    expect(scene.state.bucket, const BucketSilent(bucket: 'examplebucket'));

    await scene.pass(tester, backupPause);
    expect(scene.bucket.calls, [listCall, listCall]);
    scene.answers.listFailsWith = null;
    await scene.pass(tester, backupPause - _instant);
    expect(scene.bucket.calls, [listCall, listCall]);
    await scene.pass(tester, _instant);

    expect(scene.answers.copies, [copyOfToday]);
    expect(scene.told, isEmpty);
    expect(scene.errors.all, isEmpty);
  });

  testWidgets('with no answer, the list that was known stays', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    scene.answers.listFailsWith = const BucketUnreachable();

    await scene.look(tester);

    expect(
      scene.state.bucket,
      BucketListed(bucket: 'examplebucket', copies: [copyOfToday]),
    );
    scene.answers.listFailsWith = null;
    await scene.pass(tester, backupPause);
  });

  testWidgets('a copy that did not go stops the ones after it, and in 15 '
      'minutes only what is missing goes', (tester) async {
    final scene = await BackupScene.open(
      copies: [copyOfToday, copyOfYesterday],
    );
    scene.answers.copyFailsWith[copyOfYesterday] = const BucketUnreachable();
    await scene.look(tester);
    final went = BucketListed(bucket: 'examplebucket', copies: [copyOfToday]);
    expect(scene.state.bucket, went);

    scene.answers.copyFailsWith[copyOfToday] = StateError('It is there.');
    await scene.pass(tester, backupPause);
    expect(scene.bucket.calls, [
      listCall,
      sendTodayCall,
      sendYesterdayCall,
      listCall,
      sendYesterdayCall,
    ]);
    expect(scene.state.bucket, went);

    scene.answers.copyFailsWith.clear();
    await scene.pass(tester, backupPause);
    expect(scene.answers.copies, [copyOfToday, copyOfYesterday]);
    expect(scene.told, isEmpty);
  });

  testWidgets('the first one that does not go stops the others', (
    tester,
  ) async {
    final scene = await BackupScene.open(
      copies: [copyOfToday, copyOfYesterday],
    );
    scene.answers.copyFailsWith[copyOfToday] = const BucketUnreachable();

    await scene.look(tester);

    expect(scene.bucket.calls, [listCall, sendTodayCall]);
    scene.container.dispose();
  });

  testWidgets('asked before the 15 minutes, it counts them again', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.listFailsWith = const BucketUnreachable();
    await scene.look(tester);
    await scene.pass(tester, const Duration(minutes: 10));
    await scene.look(tester);

    await scene.pass(tester, backupPause - _instant);
    expect(scene.bucket.calls, [listCall, listCall]);
    await scene.pass(tester, _instant);
    expect(scene.bucket.calls, [listCall, listCall, listCall]);
    scene.container.dispose();
  });
}
