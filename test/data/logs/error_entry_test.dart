import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/data/logs/error_entry.dart';
import 'package:terminasks/data/tasks/tasks_repository.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';
import 'package:terminasks/domain/secrets/secret_store_failure.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';

import '../../support/database/refused_writes.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/tasks/sample_task.dart';

/// What the person wrote, which no entry may have.
const String _secret = 'buy a ring in secret';

final SqliteException _refusal = SqliteException(
  extendedResultCode: SqlExtendedError.SQLITE_CONSTRAINT_TRIGGER,
  message: _secret,
  explanation: _secret,
  causingStatement: "INSERT INTO tasks (title) VALUES ('$_secret')",
  parametersToStatement: const [_secret],
);

void main() {
  for (final (name, error, line) in [
    ('an error with no code', StateError(_secret), 'StateError'),
    (
      'an exception with only a text', const FormatException(_secret), //
      'FormatException',
    ),
    ('a text thrown as an error', _secret, 'String'),
    ('a refusal of SQLite', _refusal, 'SqliteException 1811'),
    (
      'a path that is not there',
      const PathNotFoundException(_secret, OSError(_secret, 3), _secret),
      'PathNotFoundException 3',
    ),
    (
      'a failure of the disk with no code',
      const FileSystemException(_secret, _secret),
      'FileSystemException',
    ),
    (
      'a write that failed',
      WriteFailure(isDiskFull: false, cause: _refusal),
      'SqliteException 1811',
    ),
    (
      'a copy that the disk stopped',
      const BackupFailure(
        BackupProblem.folder,
        cause: PathNotFoundException(_secret, OSError(_secret, 3), _secret),
      ),
      'PathNotFoundException 3',
    ),
    (
      'a copy that failed around what drift wrapped',
      BackupFailure(BackupProblem.other, cause: _rollback(_refusal)),
      'SqliteException 1811',
    ),
    (
      'a restore that the system stopped',
      const RestoreFailure(
        RestoreProblem.inUse,
        cause: FileSystemException(_secret, _secret, OSError(_secret, 32)),
      ),
      'FileSystemException 32',
    ),
    (
      'a restore with no error behind it',
      const RestoreFailure(RestoreProblem.gone),
      'RestoreFailure gone',
    ),
    ('what drift wrapped', _rollback(_refusal), 'SqliteException 1811'),
    (
      'a write that failed around what drift wrapped',
      WriteFailure(isDiskFull: false, cause: _rollback(_refusal)),
      'SqliteException 1811',
    ),
    (
      'a refusal of the vault',
      const SecretStoreFailure(SecretStoreProblem.refused, code: 1312),
      'SecretStoreFailure refused 1312',
    ),
    (
      'a failure of the vault with no code',
      const SecretStoreFailure(SecretStoreProblem.missingProgram),
      'SecretStoreFailure missingProgram',
    ),
  ]) {
    test('$name is told by its kind and code, and nothing else', () {
      expect(errorEntry(error, null), line);
    });
  }

  test('the library goes at the end of the line', () {
    expect(
      errorEntry(
        _refusal,
        StackTrace.fromString('#0 here'),
        library: 'widgets',
      ),
      'SqliteException 1811 · widgets\n#0 here',
    );
  });

  test('the stack comes below, up to 40 lines of it', () {
    final lines = [for (var line = 0; line < 60; line++) '#$line call'];

    for (final (count, kept) in [(39, 39), (40, 40), (41, 40), (60, 40)]) {
      final stack = StackTrace.fromString('${lines.take(count).join('\n')}\n');
      expect(errorEntry(StateError(_secret), stack).split('\n'), [
        'StateError',
        ...lines.take(kept),
      ]);
    }
  });

  test('a write that the real database refused leads to the code of the app, '
      'without what was being written', () async {
    final folder = Directory.systemTemp.createTempSync('terminasks-entry-');
    addTearDown(() => folder.deleteSync(recursive: true));
    final database = openAppDatabase(
      File('${folder.path}/terminasks.sqlite'),
      now: () => measuredMoment,
    );
    addTearDown(database.close);
    final tasks = TasksRepository(database, now: () => measuredMoment);
    final task = sampleTask();
    await tasks.add(task);
    await refuseWrites(database, 'tasks');

    late final String entry;
    try {
      await tasks.save(task.copyWith(title: _secret));
    } on WriteFailure catch (failure, stackTrace) {
      entry = errorEntry(failure, stackTrace);
    }

    expect(entry, startsWith('SqliteException 1811\n'));
    expect(entry, contains('package:terminasks/data/tasks/'));
    expect(entry, isNot(contains(_secret)));
  });
}

CouldNotRollBackException _rollback(Object cause) {
  return CouldNotRollBackException(
    cause,
    StackTrace.empty,
    StateError(_secret),
  );
}
