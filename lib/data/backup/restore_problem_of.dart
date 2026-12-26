import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/backup/backup_problem_of.dart';
import 'package:terminasks/data/database/database_cause.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

/// What [error], of the disk or of SQLite, says of the copy that it keeps from
/// taking the place of the data.
RestoreProblem restoreProblemOf(Object error) => switch (databaseCause(error)) {
  // Another program, or the disk, is in the way: the copy may be whole.
  SqliteException(resultCode: SqlError.SQLITE_BUSY || SqlError.SQLITE_LOCKED) =>
    RestoreProblem.inUse,
  SqliteException(resultCode: SqlError.SQLITE_IOERR) => RestoreProblem.folder,
  final cause => switch (backupProblemOf(cause)) {
    BackupProblem.diskFull => RestoreProblem.diskFull,
    BackupProblem.folder => RestoreProblem.folder,
    // What else SQLite has against a file is in the file.
    BackupProblem.damaged || BackupProblem.other => RestoreProblem.damaged,
  },
};
