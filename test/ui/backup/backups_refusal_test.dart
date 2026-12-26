import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/sample_failures.dart';

const BackupRefusal _wrongClock = BackupRefusal(RefusalCause.wrongClock);
const String _unknownKeyText =
    'as cópias não estão subindo: o S3 não conhece este id de chave';
const String _wrongClockText =
    'as cópias não estão subindo: o relógio do computador está errado';
const Duration _notice = Duration(seconds: 7);
const Duration _instant = Duration(milliseconds: 1);

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  testWidgets('a refusal is known, told for 7 s and not tried again by '
      'itself', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.listFailsWith = const BucketRefused(unknownKey);

    await scene.run(tester);

    expect(
      scene.state.bucket,
      const BucketClosed(bucket: 'examplebucket', refusal: unknownKey),
    );
    final message = scene.container.read(statusMessageProvider);
    expect(message?.text, _unknownKeyText);
    expect(message?.kind, StatusMessageKind.failure);
    await tester.pump(_notice - _instant);
    expect(scene.container.read(statusMessageProvider), isNotNull);
    await tester.pump(_instant);
    expect(scene.container.read(statusMessageProvider), isNull);

    await scene.pass(tester, backupPause);
    expect(scene.bucket.calls, hasLength(1));
    expect(scene.errors.all, isEmpty);
  });

  testWidgets('it is told after the message that is on the bar', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.listFailsWith = const BucketRefused(unknownKey);
    scene.container.read(statusMessageProvider.notifier).show('salvo');

    await scene.look(tester);
    expect(scene.told, ['salvo']);

    await tester.pump(const Duration(seconds: 3));
    expect(scene.told, ['salvo', _unknownKeyText]);
    await tester.pump(_notice);
  });

  testWidgets('a list that is refused leaves the one that was known', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    scene.answers.listFailsWith = const BucketRefused(unknownKey);

    await scene.look(tester);

    expect(
      scene.state.bucket,
      BucketListed(
        bucket: 'examplebucket',
        copies: [copyOfToday],
        refusal: unknownKey,
      ),
    );
    await tester.pump(_notice);
  });

  testWidgets('a copy that is refused stops the ones after it', (tester) async {
    final scene = await BackupScene.open(
      copies: [copyOfToday, copyOfYesterday],
    );
    scene.answers.copyFailsWith[copyOfToday] = const BucketRefused(_wrongClock);

    await scene.look(tester);

    expect(scene.bucket.calls, hasLength(2));
    expect(
      scene.state.bucket,
      BucketListed(
        bucket: 'examplebucket',
        copies: const [],
        refusal: _wrongClock,
      ),
    );
    expect(scene.told, [_wrongClockText]);
    await tester.pump(_notice);
  });

  testWidgets('each reason is told once, and asking tries again', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    for (final refusal in [unknownKey, unknownKey, _wrongClock, unknownKey]) {
      scene.answers.listFailsWith = BucketRefused(refusal);
      await scene.run(tester);
      await tester.pump(_notice);
    }
    expect(scene.bucket.calls, hasLength(4));
    expect(scene.told, [_unknownKeyText, _wrongClockText]);

    scene.answers.listFailsWith = null;
    await scene.look(tester);
    expect(
      scene.state.bucket,
      BucketListed(bucket: 'examplebucket', copies: [copyOfToday]),
    );
  });
}
