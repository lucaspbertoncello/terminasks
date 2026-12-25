import 'dart:io';

import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/database_cause.dart';

/// Explains in Portuguese, for the screen, why the data did not open.
String failureReason(Object error) => switch (databaseCause(error)) {
  SqliteException(
    resultCode: SqlError.SQLITE_CORRUPT || SqlError.SQLITE_NOTADB,
  ) =>
    'o arquivo está estragado ou não é um banco do terminasks',
  SqliteException(resultCode: SqlError.SQLITE_BUSY || SqlError.SQLITE_LOCKED) =>
    'outro programa está usando o arquivo',
  SqliteException(resultCode: SqlError.SQLITE_CANTOPEN) ||
  FileSystemException() => 'não consegui abrir a pasta ou o arquivo',
  final other => 'erro inesperado: $other',
};
