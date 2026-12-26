import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/sample_failures.dart';

const String _noKeyText = 'sem cópia de segurança no S3 · :copia';
const Duration _instant = Duration(milliseconds: 1);

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  testWidgets('until the vault answers, it is looking, with no name', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    final held = scene.vault.held = Completer();

    unawaited(scene.backups.look());
    await scene.pass(tester, const Duration(minutes: 1));
    expect(scene.state.onDisk, [copyOfToday]);
    expect(scene.state.bucket, const BucketLooking());

    held.complete();
    await scene.settle(tester);
    expect(
      scene.state.bucket,
      BucketListed(bucket: 'examplebucket', copies: [copyOfToday]),
    );
  });

  testWidgets('with no key, S3 is not asked, and a copy that was made is '
      'told of for 6 s', (tester) async {
    final scene = await BackupScene.open(hasKey: false);

    await scene.run(tester);

    expect(scene.state.bucket, const BucketWithoutKey());
    expect(scene.bucket.calls, isEmpty);
    final message = scene.container.read(statusMessageProvider);
    expect(message?.text, _noKeyText);
    expect(message?.kind, StatusMessageKind.info);
    await tester.pump(const Duration(seconds: 6) - _instant);
    expect(scene.container.read(statusMessageProvider), isNotNull);
    await tester.pump(_instant);
    expect(scene.container.read(statusMessageProvider), isNull);
  });

  testWidgets('it is told after the message that is on the bar', (
    tester,
  ) async {
    final scene = await BackupScene.open(hasKey: false);
    scene.container.read(statusMessageProvider.notifier).show('salvo');

    await scene.run(tester);
    expect(scene.told, ['salvo']);

    await tester.pump(const Duration(seconds: 3));
    expect(scene.told, ['salvo', _noKeyText]);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('with no key and no new copy, nothing is told', (tester) async {
    final scene = await BackupScene.open(hasKey: false);
    await scene.run(tester);
    expect(scene.told, [_noKeyText]);

    await scene.run(tester);
    await scene.look(tester);

    expect(scene.told, [_noKeyText]);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('with no key and no copy, only the copy that failed is told', (
    tester,
  ) async {
    final scene = await BackupScene.open(hasKey: false);
    scene.folder.failsWith = diskFull;

    await scene.run(tester);
    await tester.pump(const Duration(seconds: 7));

    expect(scene.told, [diskFullText]);
    scene.container.dispose();
  });

  testWidgets('a vault that did not answer is asked again the next time', (
    tester,
  ) async {
    const locked = SecretStoreFailure(SecretStoreProblem.refused, code: 1312);
    final scene = await BackupScene.open(copies: [copyOfToday]);
    scene.vault.failure = locked;

    await scene.look(tester);
    expect(scene.state.bucket, const BucketWithoutKey());
    expect(scene.errors.errors, [locked]);
    expect(scene.bucket.calls, isEmpty);

    scene.vault.failure = null;
    await scene.look(tester);
    expect(scene.answers.copies, [copyOfToday]);
  });

  testWidgets('a key that was found stays until the app closes', (
    tester,
  ) async {
    final scene = await BackupScene.open(copies: [copyOfToday]);
    await scene.look(tester);
    scene.vault.failure = const SecretStoreFailure(SecretStoreProblem.refused);

    await scene.look(tester);

    expect(scene.bucket.calls, hasLength(3));
    expect(scene.errors.all, isEmpty);
  });
}
