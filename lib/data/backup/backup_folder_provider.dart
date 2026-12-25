import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/data/backup/backup_folder.dart';

/// The copies on this computer. The startup overrides it with the ones beside
/// the database it opened.
final Provider<BackupFolder> backupFolderProvider = Provider(
  (ref) => throw UnimplementedError('The startup gives the copies.'),
);
