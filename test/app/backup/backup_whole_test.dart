import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/backup/backup_bucket_provider.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/ui/backup/backups_provider.dart';
import 'package:terminasks/ui/backup/backups_state.dart';
import 'package:terminasks/ui/backup/bucket_status.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/example_key.dart';
import '../../support/backup/vault_with.dart';
import '../../support/fakes/fake_backup_bucket.dart';
import '../../support/tasks/sample_task.dart';

const String _first = '2026-12-24-143605.sqlite';
const String _second = '2026-12-25-000010.sqlite';

void main() {
  test('each day leaves one copy of the real database in the real '
      'folder, and it goes up', () async {
    final place = CopiesPlace();
    var now = DateTime(2026, 12, 24, 14, 36, 5);
    final database = openAppDatabase(place.database, now: () => now);
    addTearDown(database.close);
    await TasksRepository(database, now: () => now).add(sampleTask());
    final bucket = FakeBackupBucket();
    final container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        backupFolderProvider.overrideWithValue(place.folder),
        readNowProvider.overrideWithValue(() => now),
        secretStoreProvider.overrideWithValue(await vaultWith(exampleKey)),
        backupBucketProvider.overrideWithValue(bucket),
      ],
    );
    final backups = container.read(backupsProvider.notifier);

    await backups.run();
    expect(place.names, [_first]);
    final copy = sqlite3.open(place.file(_first).path, mode: OpenMode.readOnly);
    addTearDown(copy.close);
    expect(copy.select('SELECT id FROM tasks'), hasLength(1));

    now = DateTime(2026, 12, 24, 23, 59, 59);
    await backups.run();
    expect(place.names, [_first]);

    now = DateTime(2026, 12, 25, 0, 0, 10);
    await backups.run();
    expect(place.names, unorderedEquals([_first, _second]));
    expect(
      container.read(backupsProvider),
      BackupsState(
        onDisk: [copyNamed(_second), copyNamed(_first)],
        bucket: BucketListed(
          bucket: 'examplebucket',
          copies: [copyNamed(_second), copyNamed(_first)],
        ),
      ),
    );
  });
}
