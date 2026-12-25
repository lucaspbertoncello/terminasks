import 'dart:io';

import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/backup/backup_problem_of.dart';
import 'package:terminasks/data/database/database_cause.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

/// Runs [act], and turns what the disk or SQLite refuses into a
/// [BackupFailure].
///
/// Any other error goes on as it came.
Future<T> guardBackup<T>(Future<T> Function() act) async {
  try {
    return await act();
  } on Exception catch (error, stackTrace) {
    final cause = databaseCause(error);
    final failure = switch (cause) {
      FileSystemException() ||
      SqliteException() => BackupFailure(backupProblemOf(cause), cause: cause),
      _ => error,
    };
    Error.throwWithStackTrace(failure, stackTrace);
  }
}
