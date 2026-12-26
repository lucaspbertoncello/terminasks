import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/domain/settings/tone.dart';

/// Puts a copy that was prepared in the place of the data, and opens the app
/// again. Until then the window stays in this tone and in this font.
///
/// Every provider leaves with it, the ones of who asked too. It never throws:
/// what goes wrong is told by the app that opens.
typedef RestoreBackup = Future<void> Function(
  BackupCopy copy, {
  required Tone tone,
  required AppFont font,
});

/// Who puts a copy in the place of the data. The startup overrides it: it is
/// the only one that opens and closes the database.
final Provider<RestoreBackup> restoreBackupProvider = Provider(
  (ref) => throw UnimplementedError('The startup restores the copies.'),
);
