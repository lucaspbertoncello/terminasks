import 'dart:convert';
import 'dart:io';

import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/database_cause.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

/// Enough of a stack to go from the library that failed to the code of the app.
const int _stackLines = 40;

/// What is written of an error: its kind, its code and its path in the code.
///
/// Never its message, which may have what the person wrote. The [library] that
/// told of it, when there is one, goes at the end of the first line.
String errorEntry(Object error, StackTrace? stack, {String? library}) {
  final cause = _causeOf(error);
  final kind = [cause.runtimeType, ?_codeOf(cause)].join(' ');
  return [
    [kind, ?library].join(' · '),
    if (stack != null)
      ...const LineSplitter().convert('$stack').take(_stackLines),
  ].join('\n');
}

/// The error of the database, inside everything that was put around it.
Object _causeOf(Object error) => switch (databaseCause(error)) {
  WriteFailure(:final cause) ||
  BackupFailure(:final cause) ||
  RestoreFailure(:final cause?) => _causeOf(cause),
  final cause => cause,
};

/// The code that SQLite or the system gave, when there is one. The vault, and a
/// restore with no error behind it, have a name for what stopped them.
Object? _codeOf(Object error) => switch (error) {
  SqliteException(:final extendedResultCode) => extendedResultCode,
  FileSystemException(:final osError) => osError?.errorCode,
  SecretStoreFailure(:final problem, :final code) => [
    problem.name,
    ?code,
  ].join(' '),
  RestoreFailure(:final problem) => problem.name,
  _ => null,
};
