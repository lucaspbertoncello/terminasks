import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/app/startup/startup_overrides.dart';
import 'package:terminasks/app/startup/startup_restore.dart';
import 'package:terminasks/app/startup/startup_result.dart';
import 'package:terminasks/data/backup/backup_bucket_provider.dart';
import 'package:terminasks/data/clock/read_now_provider.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';
import 'package:terminasks/data/secrets/secret_store_provider.dart';
import 'package:terminasks/ui/backup/restore_backup_provider.dart';

import '../fakes/fake_backup_bucket.dart';
import '../fakes/fake_secret_store.dart';
import '../fakes/recorded_errors.dart';
import '../oracle/measured_moment.dart';

/// The providers of an app that shows [result], with its real files and no
/// screen. Restoring a copy lets go of all of them, closes the database, if one
/// is open, and swaps, as the gate does once its frame is over.
///
/// The [result] has to have a folder of copies. By default the [vault] is
/// empty. What goes wrong is told to [errors].
ProviderContainer restoringContainer(
  StartupResult result, {
  required RecordedErrors errors,
  FakeSecretStore? vault,
  FakeBackupBucket? bucket,
}) {
  final backups = result.backups;
  if (backups == null) {
    throw ArgumentError.value(result, 'result', 'has no folder of copies');
  }
  late final ProviderContainer container;
  return container = ProviderContainer.test(
    retry: (_, _) => null,
    overrides: [
      ...startupOverrides(result),
      readNowProvider.overrideWithValue(() => measuredMoment),
      reportErrorProvider.overrideWithValue(errors.report),
      secretStoreProvider.overrideWithValue(vault ?? FakeSecretStore()),
      backupBucketProvider.overrideWithValue(bucket ?? FakeBackupBucket()),
      restoreBackupProvider.overrideWithValue((
        copy, {
        required tone,
        required font,
      }) async {
        container.dispose();
        await StartupRestore(copy).swap(
          backups,
          close: () async {
            if (result is StartupReady) {
              await result.database.close();
            }
          },
          moment: measuredMoment,
          report: errors.report,
        );
      }),
    ],
  );
}
