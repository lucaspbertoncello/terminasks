import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/domain/tasks/task.dart';

import '../database/board_container.dart';
import '../fakes/fake_backup_bucket.dart';
import '../fakes/fake_backup_folder.dart';
import '../fakes/fake_secret_store.dart';
import '../fakes/recorded_errors.dart';
import '../tasks/sample_task.dart';
import 'example_key.dart';
import 'fake_backups.dart';
import 'vault_with.dart';

/// The providers of the app over a database with [tasks], one when they are not
/// given, whose copies go to [folder].
///
/// The clock stands at the measured moment. What the app reports goes to
/// [errors], when they are given. Without a [vault], there is one with the
/// [exampleKey]; without a [bucket], there is an empty one, which takes all.
/// What the startup is given to restore goes to [handed]. The [overrides] are
/// what else is not as in the app.
Future<ProviderContainer> backupContainer(
  FakeBackupFolder folder, {
  List<Task>? tasks,
  RecordedErrors? errors,
  FakeSecretStore? vault,
  FakeBackupBucket? bucket,
  List<HandedCopy>? handed,
  List<Override> overrides = const [],
}) async {
  final backups = FakeBackups(
    folder: folder,
    vault: vault ?? await vaultWith(exampleKey),
    bucket: bucket,
    handed: handed,
  );
  return boardContainer(
    tasks: tasks ?? [sampleTask()],
    overrides: [
      ...backups.overrides,
      reportErrorProvider.overrideWithValue(
        (errors ?? RecordedErrors()).report,
      ),
      ...overrides,
    ],
  );
}
