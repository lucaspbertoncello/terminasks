import 'dart:io';

import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/database_cause.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

/// What a system answers when the disk is full: 112 and 39 on Windows, 28 on
/// Linux and on the Mac.
const Set<int> _diskFullCodes = {112, 39, 28};

/// What [error], of the disk or of SQLite, says of the copy that it stopped.
BackupProblem backupProblemOf(Object error) => switch (databaseCause(error)) {
  SqliteException(:final resultCode) => _problemOfSqlite(resultCode),
  FileSystemException(:final osError) =>
    _diskFullCodes.contains(osError?.errorCode)
        ? BackupProblem.diskFull
        : BackupProblem.folder,
  _ => BackupProblem.other,
};

BackupProblem _problemOfSqlite(int resultCode) => switch (resultCode) {
  SqlError.SQLITE_FULL => BackupProblem.diskFull,
  SqlError.SQLITE_CORRUPT || SqlError.SQLITE_NOTADB => BackupProblem.damaged,
  SqlError.SQLITE_CANTOPEN ||
  SqlError.SQLITE_READONLY ||
  SqlError.SQLITE_PERM => BackupProblem.folder,
  _ => BackupProblem.other,
};
