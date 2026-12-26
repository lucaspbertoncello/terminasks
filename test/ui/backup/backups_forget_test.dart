import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/sample_failures.dart';
import '../../support/backup/vault_with.dart';
import '../../support/pump/pump_until_done.dart';

const SecretStoreFailure _refused = SecretStoreFailure(
  SecretStoreProblem.refused,
);
const String _forgotten = 'chave do S3 esquecida';

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  testWidgets('a key that is forgotten leaves the vault, and nothing goes up '
      'any more', (tester) async {
    final scene = await BackupScene.open(
      copies: [copyOfToday, copyOfYesterday],
    );
    final held = scene.answers.heldCopies[copyOfToday] = Completer();
    unawaited(scene.backups.look());
    await scene.settle(tester);

    expect(await pumpUntilDone(tester, scene.backups.forgetKey), isTrue);
    held.complete();
    await scene.settle(tester);

    expect(scene.vault.secret, isNull);
    expect(scene.state.bucket, const BucketWithoutKey());
    expect(scene.bucket.calls, hasLength(2));
    expect(
      scene.container.read(statusMessageProvider)?.kind,
      StatusMessageKind.success,
    );
    await tester.pump(keyNotice);
    await scene.look(tester);
    expect(scene.bucket.calls, hasLength(2));
    expect(scene.told, [_forgotten]);
  });

  testWidgets('with it goes the wait for S3', (tester) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.listFailsWith = const BucketUnreachable();
    await scene.look(tester);
    expect(scene.state.bucket, isA<BucketSilent>());

    await pumpUntilDone(tester, scene.backups.forgetKey);
    await tester.pump(keyNotice);

    // A timer that was left would fail the test.
  });

  testWidgets('a key that the vault does not let go of is still the one', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.answers.listFailsWith = const BucketUnreachable();
    await scene.look(tester);
    scene.vault.failure = _refused;

    expect(await pumpUntilDone(tester, scene.backups.forgetKey), isFalse);

    expect(scene.state.keyProblem, (
      text: 'não consegui tirar do cofre do sistema',
      field: null,
    ));
    expect(scene.errors.errors, [_refused]);
    expect(scene.told, isEmpty);
    scene.answers.listFailsWith = null;
    await scene.pass(tester, backupPause);
    expect(scene.answers.copies, [copyOfToday]);
  });

  testWidgets('forgetting takes away what was wrong with the key', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.backups.saveKey(bucket: '', id: '', secret: '');
    expect(scene.state.keyProblem, isNotNull);

    await pumpUntilDone(tester, scene.backups.forgetKey);

    expect(scene.state.keyProblem, isNull);
    await tester.pump(keyNotice);
  });

  testWidgets('forgetting in the middle of a check gives it up at once, and '
      'the next key counts', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);
    final held = scene.answers.heldList = Completer();
    final givenUp = scene.save(exampleKey);
    await scene.settle(tester);
    expect(scene.state.isChecking, isTrue);
    scene.vault.held = Completer();

    final forgotten = scene.backups.forgetKey();
    expect(scene.state.isChecking, isFalse);
    final heldNext = Completer<void>();
    scene.bucket.answersTo(otherKey).heldList = heldNext;
    final next = scene.save(otherKey);
    held.complete();
    scene.vault.held?.complete();
    expect(await pumpUntilDone(tester, () => givenUp), isFalse);
    expect(await pumpUntilDone(tester, () => forgotten), isTrue);
    // The end of the one that was given up is not the end of the next one.
    expect(scene.state.isChecking, isTrue);
    expect(scene.vault.secret, isNull);

    heldNext.complete();
    expect(await pumpUntilDone(tester, () => next), isTrue);
    await scene.settle(tester);
    expect(await keyIn(scene.vault), otherKey);
    expect(scene.told, [_forgotten, 'chave do S3 guardada']);
    expect(scene.answers.copies, isEmpty);
    expect(
      scene.state.bucket,
      BucketListed(bucket: 'otherbucket', copies: [copyOfToday]),
    );
    await tester.pump(keyNotice);
  });

  testWidgets('a check that is given up and then refused says nothing', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    final held = scene.answers.heldList = Completer();
    final givenUp = scene.save(exampleKey);
    await scene.settle(tester);
    await pumpUntilDone(tester, scene.backups.forgetKey);
    scene.answers.listFailsWith = const BucketRefused(unknownKey);
    held.complete();

    expect(await pumpUntilDone(tester, () => givenUp), isFalse);
    expect(scene.vault.secret, isNull);
    expect(scene.state.keyProblem, isNull);
    expect(scene.state.bucket, const BucketWithoutKey());
    expect(scene.told, [_forgotten]);
    await tester.pump(keyNotice);
  });

  for (final (how, failure, isForgotten) in [
    ('lets it go', null, true),
    ('does not let it go', _refused, false),
  ]) {
    testWidgets('forgetting a key on its way to the vault comes after it, '
        'which then $how', (tester) async {
      final scene = await BackupScene.open(copies: [copyOfToday]);
      await scene.look(tester);
      final writing = scene.vault.held = Completer();
      final saved = scene.save(otherKey);
      await scene.settle(tester);
      final forgotten = scene.backups.forgetKey();
      await scene.settle(tester);
      expect(scene.state.isChecking, isFalse);

      // The vault is read back after it is written, and only then let go.
      final reading = scene.vault.held = Completer();
      writing.complete();
      await scene.settle(tester);
      final leaving = scene.vault.held = Completer();
      reading.complete();
      await scene.settle(tester);
      scene.vault
        ..failure = failure
        ..held = null;
      leaving.complete();
      expect(await pumpUntilDone(tester, () => saved), isFalse);
      expect(await pumpUntilDone(tester, () => forgotten), isForgotten);
      await scene.settle(tester);

      scene.vault.failure = null;
      expect(await keyIn(scene.vault), isForgotten ? isNull : otherKey);
      expect(
        scene.state.bucket,
        isForgotten
            ? const BucketWithoutKey()
            : BucketListed(bucket: 'otherbucket', copies: [copyOfToday]),
      );
      expect(scene.told, [if (isForgotten) _forgotten]);
      await tester.pump(keyNotice);
    });
  }
}
