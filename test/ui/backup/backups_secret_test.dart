import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/logs/error_entry.dart';
import 'package:terminasks/domain/backup/bucket_failure.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';

import '../../support/backup/backup_scene.dart';
import '../../support/backup/day_copies.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/sample_failures.dart';
import '../../support/pump/pump_until_done.dart';

void main() {
  testWidgets('nothing that the app knows, tells or reports has the id or the '
      'secret of the key', (tester) async {
    final scene = await BackupScene.openWithNoKey(tester);
    final seen = <String>[];
    scene.container.listen(backupsProvider, (_, state) => seen.add('$state'));
    Future<void> save() => pumpUntilDone(tester, () => scene.save(exampleKey));

    scene.vault.failure = const SecretStoreFailure(SecretStoreProblem.refused);
    await save();
    scene.vault.failure = null;
    scene.answers.listFailsWith = const BucketRefused(unknownKey);
    await save();
    scene.answers.listFailsWith = null;
    scene.answers.copyFailsWith[copyOfToday] = noFolder;
    await save();
    await scene.settle(tester);
    scene.vault.failure = const SecretStoreFailure(SecretStoreProblem.refused);
    await pumpUntilDone(tester, scene.backups.forgetKey);

    expect('${scene.state}', contains('examplebucket'));
    expect(scene.errors.all, hasLength(3));
    final said = [
      ...seen,
      ...scene.told,
      for (final (error, stack) in scene.errors.all) ...[
        '$error',
        errorEntry(error, stack),
      ],
    ].join('\n');
    expect(said, isNot(contains(exampleKey.id)));
    expect(said, isNot(contains(exampleKey.secret)));
    await tester.pump(keyNotice);
  });
}
