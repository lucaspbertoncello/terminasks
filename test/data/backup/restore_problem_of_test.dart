import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/backup/restore_problem_of.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

SqliteException _sqlite(int code) {
  return SqliteException(extendedResultCode: code, message: 'refused');
}

final Map<String, (Object, RestoreProblem)> _problems = {
  'a disk with no room, for the system': (
    const FileSystemException('refused', 'a', OSError('', 112)),
    RestoreProblem.diskFull,
  ),
  'a disk with no room, for SQLite': (
    _sqlite(SqlError.SQLITE_FULL),
    RestoreProblem.diskFull,
  ),
  'any other refusal of the system': (
    const FileSystemException('refused', 'a', OSError('', 5)),
    RestoreProblem.folder,
  ),
  'a file that SQLite does not open': (
    _sqlite(SqlError.SQLITE_CANTOPEN),
    RestoreProblem.folder,
  ),
  'a file that another program holds': (
    _sqlite(SqlError.SQLITE_BUSY),
    RestoreProblem.inUse,
  ),
  'a table that is locked': (
    _sqlite(SqlError.SQLITE_LOCKED),
    RestoreProblem.inUse,
  ),
  'a disk that does not answer SQLite': (
    // SQLITE_IOERR_READ, a more exact code of SQLITE_IOERR.
    _sqlite(266),
    RestoreProblem.folder,
  ),
  'a broken page': (_sqlite(SqlError.SQLITE_CORRUPT), RestoreProblem.damaged),
  'a format that SQLite does not know': (
    _sqlite(SqlError.SQLITE_ERROR),
    RestoreProblem.damaged,
  ),
};

void main() {
  for (final MapEntry(key: name, value: (error, problem))
      in _problems.entries) {
    test('$name is ${problem.name}', () {
      expect(restoreProblemOf(error), problem);
    });
  }
}
