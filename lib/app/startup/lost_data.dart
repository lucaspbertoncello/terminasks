import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/logs/report_error_provider.dart';

/// Whether the data that [backups] has copies of are gone: their file is not
/// there, or is empty. With no copy, it is only the first time on this
/// computer.
///
/// It is asked before the database opens, which begins an empty one in that
/// place, and after a swap that was cut is ended: until then, the place is empty
/// and nothing was lost. Never throws: what cannot be read is told to [report].
Future<bool> hasLostData(
  BackupFolder backups, {
  required ReportError report,
}) async {
  final file = backups.database;
  try {
    final isGone = !await file.exists() || await file.length() == 0;
    return isGone && (await backups.list()).isNotEmpty;
  } on Exception catch (error, stackTrace) {
    report(error, stackTrace);
    return false;
  }
}
