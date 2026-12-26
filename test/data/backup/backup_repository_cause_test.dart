import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/logs/error_entry.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/is_backup_failure.dart';
import '../../support/backup/is_restore_failure.dart';
import '../../support/backup/make_copy.dart';
import '../../support/backup/titled_data.dart';

/// What the log has to have of a copy of the day that could not be checked.
void main() {
  test('the refusal of SQLite goes behind the failure, and its code to the '
      'log', () async {
    final place = CopiesPlace();
    await saveData(place.database);
    final database = AppDatabase(
      NativeDatabase(place.database).interceptWith(_TakesCopiesAway()),
    );
    addTearDown(database.close);

    Object? failure;
    try {
      await makeCopy(database, place.folder);
    } on BackupFailure catch (error) {
      failure = error;
    }

    expect(
      failure,
      isBackupFailure(
        BackupProblem.folder,
        cause: isRestoreFailure(
          RestoreProblem.folder,
          cause: isA<SqliteException>(),
        ),
      ),
    );
    expect(errorEntry(failure!, null), 'SqliteException 14');
  });
}

/// Takes away each copy that SQLite writes, before anybody checks it.
final class _TakesCopiesAway extends QueryInterceptor {
  @override
  Future<void> runCustom(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) async {
    await super.runCustom(executor, statement, args);
    if (statement.startsWith('VACUUM')) {
      File('${args.single}').deleteSync();
    }
  }
}
