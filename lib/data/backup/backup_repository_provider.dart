import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_repository.dart';
import 'package:terminasks/data/database/app_database_provider.dart';

/// The copies of the database of the app.
final Provider<BackupRepository> backupRepositoryProvider = Provider(
  (ref) => BackupRepository(ref.watch(appDatabaseProvider)),
);
