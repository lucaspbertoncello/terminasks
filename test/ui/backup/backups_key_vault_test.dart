import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/bucket_calls.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/vault_with.dart';
import '../../support/pump/pump_until_done.dart';

// None of these tests disposes its container: a timer that was left would fail
// it.
void main() {
  for (final (problem, text) in [
    (SecretStoreProblem.refused, 'não consegui guardar no cofre do sistema'),
    (
      SecretStoreProblem.missingProgram,
      'falta instalar o libsecret-tools para guardar a chave',
    ),
  ]) {
    testWidgets('a key that the vault does not keep (${problem.name}) is saved '
        'nowhere, and the reason has no field', (tester) async {
      final scene = await BackupScene.openWithNoKey(tester);
      final failure = scene.vault.failure = SecretStoreFailure(problem);

      final isSaved = await pumpUntilDone(tester, () => scene.save(exampleKey));

      expect(isSaved, isFalse);
      expect(scene.state.keyProblem, (text: text, field: null));
      expect(scene.state.isChecking, isFalse);
      expect(scene.state.bucket, const BucketWithoutKey());
      expect(scene.told, isEmpty);
      expect(scene.errors.errors, [failure]);
      expect(scene.bucket.calls, [listCall]);
    });
  }

  testWidgets('a key that got to the vault after it refused is found the next '
      'time', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);
    scene.vault.failure = const SecretStoreFailure(SecretStoreProblem.refused);
    await pumpUntilDone(tester, () => scene.save(exampleKey));

    scene.vault
      ..failure = null
      ..secret = (await vaultWith(exampleKey)).secret;
    await scene.look(tester);

    expect(scene.answers.copies, [copyOfToday]);
  });
}
