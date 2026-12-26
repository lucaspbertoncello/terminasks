import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/bucket_calls.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/sample_failures.dart';
import '../../support/backup/vault_with.dart';
import '../../support/pump/pump_until_done.dart';

/// The app with the [exampleKey], and the copy of today on its way up.
Future<(BackupScene, Completer<void>)> _openSending(WidgetTester tester) async {
  final scene = await BackupScene.open(copies: [copyOfToday, copyOfYesterday]);
  final held = scene.answers.heldCopies[copyOfToday] = Completer();
  unawaited(scene.backups.look());
  await scene.settle(tester);
  expect(scene.bucket.calls, hasLength(2));
  return (scene, held);
}

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  for (final (how, failure) in [
    ('goes', null),
    ('is refused', const BucketRefused(unknownKey)),
    ('has no answer', const BucketUnreachable()),
  ]) {
    testWidgets('with another key, the copies start at once, and one of before '
        'that then $how changes nothing', (tester) async {
      final (scene, held) = await _openSending(tester);
      await tester.pump(const Duration(minutes: 4));

      expect(await pumpUntilDone(tester, () => scene.save(otherKey)), isTrue);
      await scene.settle(tester);
      final listed = BucketListed(
        bucket: 'otherbucket',
        copies: [copyOfToday, copyOfYesterday],
      );
      expect(scene.state.bucket, listed);
      expect(await keyIn(scene.vault), otherKey);

      final asked = scene.bucket.calls.length;
      if (failure != null) {
        scene.answers.copyFailsWith[copyOfToday] = failure;
      }
      held.complete();
      await scene.pass(tester, backupPause);
      expect(scene.state.bucket, listed);
      expect(scene.bucket.calls, hasLength(asked));
      expect(scene.told, ['chave do S3 guardada']);
    });
  }

  testWidgets('a list of the key of before that comes late changes nothing', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    final held = scene.answers.heldList = Completer();
    unawaited(scene.backups.look());
    await scene.settle(tester);
    await pumpUntilDone(tester, () => scene.save(otherKey));
    await scene.settle(tester);

    held.complete();
    await scene.settle(tester);

    expect(
      scene.state.bucket,
      BucketListed(bucket: 'otherbucket', copies: [copyOfToday]),
    );
    expect(scene.answers.copies, isEmpty);
    await tester.pump(keyNotice);
  });

  testWidgets('another key is looking for its own bucket, and does not show '
      'the list of the one of before', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    final answers = scene.bucket.answersTo(otherKey);
    final checking = answers.heldList = Completer();
    final saved = scene.save(otherKey);
    await scene.settle(tester);
    expect(scene.state.bucket, isA<BucketListed>());
    final listing = answers.heldList = Completer();
    checking.complete();

    await pumpUntilDone(tester, () => saved);
    await scene.settle(tester);

    expect(scene.state.bucket, const BucketLooking(bucket: 'otherbucket'));
    listing.complete();
    await scene.settle(tester);
    await tester.pump(keyNotice);
  });

  testWidgets('a new key that S3 refuses leaves what is going up as it '
      'is', (tester) async {
    final (scene, held) = await _openSending(tester);
    scene.bucket.answersTo(otherKey).listFailsWith = const BucketRefused(
      unknownKey,
    );

    expect(await pumpUntilDone(tester, () => scene.save(otherKey)), isFalse);
    held.complete();
    await scene.settle(tester);

    expect(
      scene.state.bucket,
      BucketListed(
        bucket: 'examplebucket',
        copies: [copyOfToday, copyOfYesterday],
      ),
    );
    expect(await keyIn(scene.vault), exampleKey);
  });

  testWidgets('a new key that the vault does not keep leaves the wait of the '
      'one of before', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.listFailsWith = const BucketUnreachable();
    await scene.look(tester);
    scene.vault.failure = const SecretStoreFailure(SecretStoreProblem.refused);

    expect(await pumpUntilDone(tester, () => scene.save(otherKey)), isFalse);
    scene.answers.listFailsWith = null;
    await scene.pass(tester, backupPause);

    expect(scene.answers.copies, [copyOfToday]);
  });

  testWidgets('another key ends the wait of the one of before', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.listFailsWith = const BucketUnreachable();
    await scene.look(tester);
    expect(scene.state.bucket, isA<BucketSilent>());

    await pumpUntilDone(tester, () => scene.save(otherKey));
    await scene.pass(tester, backupPause);

    expect(scene.bucket.calls, [
      listCall,
      'list otherbucket',
      'list otherbucket',
      'send otherbucket $copyOfToday',
    ]);
  });
}
