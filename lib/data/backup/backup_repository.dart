import 'dart:io';

import 'package:drift/drift.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/backup/check_copy.dart';
import 'package:terminasks/data/backup/guard_backup.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

/// Makes the copies of the database, with the app open.
final class BackupRepository {
  /// Creates the repository over the database to copy.
  const BackupRepository(this._database);

  final AppDatabase _database;

  /// Puts a copy of the database in [folder], with the name of [moment].
  ///
  /// Gives null, and copies nothing, when the database has no task, fixed task
  /// nor note. Throws a `BackupFailure` when the copy is not made. It cannot
  /// run inside a transaction.
  Future<BackupCopy?> copyInto(
    BackupFolder folder, {
    required DateTime moment,
  }) {
    return guardBackup(() async {
      if (!await _hasData()) {
        return null;
      }
      final copy = await folder.newCopy(moment);
      await folder.put(copy, _copyTo);
      return copy;
    });
  }

  /// Writes the database in [target], and checks what was written: SQLite may
  /// copy a damaged page without a word.
  Future<void> _copyTo(File target) async {
    await _database.customStatement('VACUUM INTO ?', [target.path]);
    if (await checkCopy(target) case final problem?) {
      throw BackupFailure(
        BackupProblem.ofNewCopy(problem),
        cause: RestoreFailure(problem),
      );
    }
  }

  /// Any row counts, also of a removed task and of a stopped routine.
  Future<bool> _hasData() async {
    final hasData =
        existsQuery(_database.select(_database.tasksTable)) |
        existsQuery(_database.select(_database.routinesTable)) |
        existsQuery(_database.select(_database.notesTable));
    final row = await _database.selectExpressions([hasData]).getSingle();
    return row.read(hasData) ?? false;
  }
}
