import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/backup/backup_repository_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';

/// Asks for the copy of [database] of 24/12/2026, 08:12, in [folder], as the
/// app does.
Future<BackupCopy?> makeCopy(AppDatabase database, BackupFolder folder) {
  final container = ProviderContainer.test(
    overrides: [appDatabaseProvider.overrideWithValue(database)],
  );
  return container
      .read(backupRepositoryProvider)
      .copyInto(folder, moment: DateTime(2026, 12, 24, 8, 12));
}
