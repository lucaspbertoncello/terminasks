import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/app/startup/failure_reason.dart';
import 'package:terminasks/data/database/newer_database_exception.dart';

const String _broken =
    'o arquivo está estragado ou não é um banco do terminasks';
const String _inUse = 'outro programa está usando o arquivo';
const String _unreachable = 'não consegui abrir a pasta ou o arquivo';

/// The codes of https://sqlite.org/rescode.html, with an extended one of each
/// kind that has it.
const Map<int, String> _reasons = {
  11: _broken,
  267: _broken,
  26: _broken,
  5: _inUse,
  261: _inUse,
  6: _inUse,
  262: _inUse,
  14: _unreachable,
  526: _unreachable,
};

void main() {
  for (final MapEntry(key: code, value: reason) in _reasons.entries) {
    test('explains the code $code of SQLite', () {
      expect(failureReason(_sqliteError(code)), reason);
    });
  }

  test('explains a folder that does not open', () {
    expect(
      failureReason(const FileSystemException('Creation failed', 'here')),
      _unreachable,
    );
  });

  test('explains a file of a newer version of the app', () {
    expect(
      failureReason(const NewerDatabaseException()),
      'o arquivo é de uma versão mais nova do app',
    );
  });

  test('looks inside the wrappers of drift', () {
    final error = CouldNotRollBackException(
      _sqliteError(5),
      StackTrace.empty,
      _sqliteError(1),
    );

    expect(failureReason(error), _inUse);
  });

  test('brings the text of any other error', () {
    expect(
      failureReason(StateError('no folder')),
      'erro inesperado: Bad state: no folder',
    );
    expect(
      failureReason(_sqliteError(13)),
      'erro inesperado: SqliteException(13): it failed',
    );
  });
}

SqliteException _sqliteError(int code) {
  return SqliteException(extendedResultCode: code, message: 'it failed');
}
