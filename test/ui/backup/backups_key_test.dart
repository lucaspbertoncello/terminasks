import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/backup/backup_refusal.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/backup/bucket_key.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/bucket_calls.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/vault_with.dart';
import '../../support/pump/pump_until_done.dart';

const Duration _instant = Duration(milliseconds: 1);

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  testWidgets('a key that S3 takes is saved without the blanks around it, and '
      'the copies go up', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);

    final isSaved = await pumpUntilDone(
      tester,
      () => scene.backups.saveKey(
        bucket: ' ${exampleKey.bucket}\n',
        id: '\t${exampleKey.id} ',
        secret: ' ${exampleKey.secret} ',
      ),
    );

    expect(isSaved, isTrue);
    expect(await keyIn(scene.vault), exampleKey);
    expect(scene.state.isChecking, isFalse);
    expect(scene.state.keyProblem, isNull);
    final message = scene.container.read(statusMessageProvider);
    expect(message?.text, 'chave do S3 guardada');
    expect(message?.kind, StatusMessageKind.success);

    await scene.settle(tester);
    expect(
      scene.state.bucket,
      BucketListed(bucket: 'examplebucket', copies: [copyOfToday]),
    );
    await tester.pump(keyNotice - _instant);
    expect(scene.container.read(statusMessageProvider), isNotNull);
    await tester.pump(_instant);
    expect(scene.container.read(statusMessageProvider), isNull);
  });

  testWidgets('texts that are not a key ask nobody', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);
    for (final (bucket, text, field) in [
      (' ', 'falta o bucket', BucketKeyField.bucket),
      (
        'Bucket',
        'nome de bucket só tem letra minúscula, número e hífen',
        BucketKeyField.bucket,
      ),
      ('examplebucket', 'falta o id da chave', BucketKeyField.id),
    ]) {
      final isSaved = await scene.backups.saveKey(
        bucket: bucket,
        id: bucket == 'Bucket' ? exampleKey.id : '',
        secret: exampleKey.secret,
      );

      expect(isSaved, isFalse);
      expect(scene.state.keyProblem, (text: text, field: field));
      expect(scene.state.isChecking, isFalse);
    }
    expect(scene.bucket.calls, isEmpty);
    expect(scene.vault.secret, isNull);
    expect(scene.told, isEmpty);
  });

  testWidgets('it is checking until S3 answers, and the problem of before '
      'leaves', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);
    await scene.backups.saveKey(bucket: '', id: '', secret: '');
    final held = scene.answers.heldList = Completer();

    unawaited(scene.save(exampleKey));
    await scene.settle(tester);
    expect(scene.state.isChecking, isTrue);
    expect(scene.state.keyProblem, isNull);
    expect(scene.vault.secret, isNull);

    held.complete();
    await scene.settle(tester);
    expect(scene.state.isChecking, isFalse);
    await tester.pump(keyNotice);
  });

  testWidgets('while it is checking, another key and giving up do '
      'nothing', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);
    final held = scene.answers.heldList = Completer();
    final saved = scene.save(exampleKey);
    await scene.settle(tester);
    final checking = scene.state;

    expect(await scene.save(otherKey), isFalse);
    expect(
      await scene.backups.saveKey(bucket: '', id: '', secret: ''),
      isFalse,
    );
    scene.backups.dropKeyProblem();
    expect(scene.state, checking);
    expect(scene.bucket.calls, [listCall]);

    held.complete();
    expect(await pumpUntilDone(tester, () => saved), isTrue);
    expect(await keyIn(scene.vault), exampleKey);
    await tester.pump(keyNotice);
  });

  testWidgets('a key that S3 refuses is not saved, and the reason has its '
      'field', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);
    for (final (cause, text, field) in [
      (
        RefusalCause.wrongSecret,
        'a chave secreta não é a deste id',
        BucketKeyField.secret,
      ),
      (RefusalCause.wrongClock, 'o relógio do computador está errado', null),
    ]) {
      scene.answers.listFailsWith = BucketRefused(BackupRefusal(cause));

      final isSaved = await pumpUntilDone(tester, () => scene.save(exampleKey));

      expect(isSaved, isFalse);
      expect(scene.state.keyProblem, (text: text, field: field));
      expect(scene.state.isChecking, isFalse);
    }
    expect(scene.vault.secret, isNull);
    expect(scene.state.bucket, const BucketWithoutKey());
    expect(scene.told, isEmpty);

    scene.backups.dropKeyProblem();
    expect(scene.state.keyProblem, isNull);
  });

  testWidgets('a check that ends as nobody foresaw goes to who asked, and does '
      'not hold the next key', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);
    final surprise = scene.answers.listFailsWith = StateError('surprise');

    Object? thrown;
    Future<bool> saveAndCatch() =>
        scene.save(exampleKey).catchError((Object e) {
          thrown = e;
          return false;
        });
    expect(await pumpUntilDone(tester, saveAndCatch), isFalse);

    expect(thrown, same(surprise));
    expect(scene.state.isChecking, isFalse);
    expect(scene.vault.secret, isNull);
    scene.answers.listFailsWith = null;
    expect(await pumpUntilDone(tester, () => scene.save(exampleKey)), isTrue);
    await tester.pump(keyNotice);
  });

  testWidgets('a key that S3 does not answer about is saved, and tried in 15 '
      'minutes', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);
    scene.answers.listFailsWith = const BucketUnreachable();

    expect(await pumpUntilDone(tester, () => scene.save(exampleKey)), isTrue);
    await scene.settle(tester);

    expect(await keyIn(scene.vault), exampleKey);
    expect(scene.told, ['chave do S3 guardada, sem rede para conferir']);
    expect(
      scene.container.read(statusMessageProvider)?.kind,
      StatusMessageKind.success,
    );
    expect(scene.state.bucket, const BucketSilent(bucket: 'examplebucket'));

    scene.answers.listFailsWith = null;
    await scene.pass(tester, backupPause);
    expect(scene.answers.copies, [copyOfToday]);
  });
}
