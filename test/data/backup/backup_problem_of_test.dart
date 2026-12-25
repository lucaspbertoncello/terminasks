import 'dart:io';

import 'package:drift/drift.dart' show CouldNotRollBackException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show SqlError;
import 'package:terminasks/data/backup/backup_problem_of.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

const Map<String, (int, BackupProblem)> _bySqliteCode = {
  'a full disk': (SqlError.SQLITE_FULL, BackupProblem.diskFull),
  'a broken page': (SqlError.SQLITE_CORRUPT, BackupProblem.damaged),
  'a file that is not a database': (
    SqlError.SQLITE_NOTADB,
    BackupProblem.damaged,
  ),
  'a file that does not open': (SqlError.SQLITE_CANTOPEN, BackupProblem.folder),
  'a folder only for reading': (SqlError.SQLITE_READONLY, BackupProblem.folder),
  'no permission': (SqlError.SQLITE_PERM, BackupProblem.folder),
  'a file in use': (SqlError.SQLITE_BUSY, BackupProblem.other),
};

const Map<String, (int, BackupProblem)> _bySystemCode = {
  'a full disk, on Windows': (112, BackupProblem.diskFull),
  'a full disk while writing, on Windows': (39, BackupProblem.diskFull),
  'a full disk, on Linux and on the Mac': (28, BackupProblem.diskFull),
  'access denied': (5, BackupProblem.folder),
  'a path that is not there': (3, BackupProblem.folder),
};

SqliteException _sqlite(int code) {
  return SqliteException(extendedResultCode: code, message: 'refused');
}

void main() {
  for (final MapEntry(key: name, value: (code, problem))
      in _bySqliteCode.entries) {
    test('$name, for SQLite, is ${problem.name}', () {
      expect(backupProblemOf(_sqlite(code)), problem);
    });
  }

  test('a more exact code of SQLite is the same problem', () {
    // SQLITE_CANTOPEN_ISDIR.
    expect(backupProblemOf(_sqlite(526)), BackupProblem.folder);
  });

  for (final MapEntry(key: name, value: (code, problem))
      in _bySystemCode.entries) {
    test('$name, for the system, is ${problem.name}', () {
      final error = FileSystemException('refused', 'a', OSError('', code));

      expect(backupProblemOf(error), problem);
    });
  }

  test('a file refused with no code is of the folder', () {
    expect(
      backupProblemOf(const FileSystemException('refused')),
      BackupProblem.folder,
    );
  });

  test('looks inside the wrappers of drift', () {
    final wrapped = CouldNotRollBackException(
      _sqlite(SqlError.SQLITE_FULL),
      StackTrace.empty,
      StateError('no transaction is active'),
    );

    expect(backupProblemOf(wrapped), BackupProblem.diskFull);
  });

  test('anything else is other', () {
    expect(backupProblemOf(StateError('closed')), BackupProblem.other);
  });
}
