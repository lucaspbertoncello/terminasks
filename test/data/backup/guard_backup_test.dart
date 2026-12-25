import 'dart:io';

import 'package:drift/drift.dart' show CouldNotRollBackException;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' show SqlError;
import 'package:terminasks/data/backup/guard_backup.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

import '../../support/backup/is_backup_failure.dart';

void main() {
  Future<void> failWith(Object error) {
    return guardBackup<void>(() async => throw error);
  }

  final full = SqliteException(
    extendedResultCode: SqlError.SQLITE_FULL,
    message: 'refused',
  );

  test('gives what it did', () async {
    expect(await guardBackup(() async => 7), 7);
  });

  test('a refusal of SQLite becomes a BackupFailure, with the error as '
      'cause', () async {
    await expectLater(
      failWith(full),
      throwsA(isBackupFailure(BackupProblem.diskFull, cause: same(full))),
    );
  });

  test('the cause comes out of the wrappers of drift', () async {
    final wrapped = CouldNotRollBackException(
      full,
      StackTrace.empty,
      StateError('no transaction is active'),
    );

    await expectLater(
      failWith(wrapped),
      throwsA(isBackupFailure(BackupProblem.diskFull, cause: same(full))),
    );
  });

  test('a refusal of the disk becomes a BackupFailure', () async {
    const refused = FileSystemException('refused');

    await expectLater(
      failWith(refused),
      throwsA(isBackupFailure(BackupProblem.folder, cause: same(refused))),
    );
  });

  for (final error in const <Exception>[
    FileSystemException('refused'),
    FormatException('not of S3'),
  ]) {
    test('the trace of a ${error.runtimeType} says where it was '
        'born', () async {
      Future<void> refuseHere() async => throw error;

      StackTrace? trace;
      try {
        await guardBackup(refuseHere);
      } on Exception catch (_, stackTrace) {
        trace = stackTrace;
      }

      expect('$trace', contains('refuseHere'));
    });
  }

  for (final error in [
    StateError('closed'),
    const FormatException('not of S3'),
    const BackupFailure(BackupProblem.damaged, cause: 'the first error'),
  ]) {
    test('lets a ${error.runtimeType} go on as it came', () async {
      await expectLater(failWith(error), throwsA(same(error)));
    });
  }
}
