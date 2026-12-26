import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/backup/backup_bucket_provider.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/backup/backup_folder_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../database/board_container.dart';
import '../fakes/fake_backup_bucket.dart';
import '../fakes/fake_secret_store.dart';
import '../fakes/recorded_errors.dart';
import '../tasks/sample_task.dart';
import 'example_key.dart';
import 'vault_with.dart';

/// The providers of the app over a database with [tasks], one when they are not
/// given, whose copies go to [folder].
///
/// The clock stands at the measured moment. What the app reports goes to
/// [errors], when they are given. Without a [vault], there is one with the
/// [exampleKey]; without a [bucket], there is an empty one, which takes all.
/// The [overrides] are what else is not as in the app.
Future<ProviderContainer> backupContainer(
  BackupFolder folder, {
  List<Task>? tasks,
  RecordedErrors? errors,
  FakeSecretStore? vault,
  FakeBackupBucket? bucket,
  List<Override> overrides = const [],
}) async {
  final secrets = vault ?? await vaultWith(exampleKey);
  final copies = bucket ?? FakeBackupBucket();
  return boardContainer(
    tasks: tasks ?? [sampleTask()],
    overrides: [
      backupFolderProvider.overrideWithValue(folder),
      reportErrorProvider.overrideWithValue(
        (errors ?? RecordedErrors()).report,
      ),
      secretStoreProvider.overrideWithValue(secrets),
      backupBucketProvider.overrideWith((ref) {
        ref.onDispose(copies.close);
        return copies;
      }),
      ...overrides,
    ],
  );
}
