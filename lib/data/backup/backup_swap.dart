import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:terminasks/data/backup/check_copy.dart';
import 'package:terminasks/data/backup/copies_folder.dart';
import 'package:terminasks/data/backup/copy_to_disk.dart';
import 'package:terminasks/data/backup/delete_if_free.dart';
import 'package:terminasks/data/backup/rename_when_free.dart';
import 'package:terminasks/data/backup/restore_problem_of.dart';
import 'package:terminasks/data/backup/sqlite_journal.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

/// Ends a swap that the computer turned off in the middle of, and takes away
/// what one that did not begin left beside [database]. It runs before the
/// database opens. True when it ended one.
///
/// Throws only when it cannot end one: the app would begin an empty database in
/// the place of the data. Anything else stays for the next opening.
Future<bool> finishSwap(File database) async {
  final swap = BackupSwap(database);
  await swap.discard();
  if (!await swap._prepared.exists() || await database.exists()) {
    return false;
  }
  await swap._end();
  return true;
}

/// Puts a copy in the place of a closed [database], through files beside it.
///
/// Nothing is written in the place of the data: the copy is whole, checked and
/// on the disk before the first change of name. While there is no database in
/// the place, the prepared copy is what goes there, and nothing takes it away.
final class BackupSwap {
  /// Creates the swap. Nothing touches the disk until it is asked.
  const BackupSwap(this.database);

  /// The file of the database.
  final File database;

  /// The copy that is not checked yet.
  File get _checking => File('${database.path}.conferindo');

  /// The copy that was checked, and waits for the place of the database.
  File get _prepared => File('${database.path}.parcial');

  /// Leaves [copy] beside the database, checked, in the place of another that
  /// was there. Throws a [RestoreFailure], and then nothing changes.
  Future<void> prepare(File copy) async {
    try {
      await _guard(problemOf: _problemOfCopying, () async {
        await _bring(copy);
        if (await checkCopy(_checking) case final problem?) {
          throw RestoreFailure(problem);
        }
        await renameWhenFree(_checking, _prepared.path);
      });
    } finally {
      await _dropChecking();
    }
  }

  /// Gives up the prepared copy. Never throws: what another program holds stays
  /// for the next opening.
  Future<void> discard() async {
    await _dropChecking();
    if (await _prepared.exists() && await database.exists()) {
      await deleteIfFree(_prepared);
    }
  }

  /// Gives the database the name of [aside], among the copies, and puts the
  /// prepared copy in its place. Throws a [RestoreFailure], and then everything
  /// goes back to where it was. If that is refused too, the place stays empty:
  /// after a failure, [finishSwap] runs before the database opens, or an empty
  /// one would begin there.
  ///
  /// The database goes first. From there until the end the place is empty, and
  /// that is how the next opening knows that it has a swap to end.
  Future<void> replaceDatabase({required File aside}) {
    return _guard(problemOf: _problemOfMoving, () async {
      if (!await _prepared.exists()) {
        throw const RestoreFailure(RestoreProblem.gone);
      }
      if (!await database.exists()) {
        return _end();
      }
      await aside.parent.create(recursive: true);
      await renameWhenFree(database, aside.path);
      try {
        await _renameIfThere(journalOf(database), journalOf(aside));
        await renameWhenFree(_prepared, database.path);
      } on FileSystemException {
        await _putBack(aside);
        rethrow;
      }
    });
  }

  /// Copies [copy] to be checked, with the journal it may have.
  Future<void> _bring(File copy) async {
    final journal = journalOf(_checking);
    // The one of another copy would undo in this one what is not of it.
    if (await journal.exists()) {
      await journal.delete();
    }
    await copyToDisk(copy, _checking);
    if (await journalOf(copy).exists()) {
      await copyToDisk(journalOf(copy), journal);
    }
  }

  Future<void> _dropChecking() async {
    await deleteIfFree(_checking);
    await deleteIfFree(journalOf(_checking));
  }

  /// Undoes the first half of a swap, the last change first.
  Future<void> _putBack(File aside) async {
    try {
      await _renameIfThere(journalOf(aside), journalOf(database));
      await renameWhenFree(aside, database.path);
    } on FileSystemException {
      // The place stays empty, and the next opening ends the swap. A database
      // without its journal would be broken: it only goes back after it.
    }
  }

  /// Puts the prepared copy in the empty place of the database.
  Future<void> _end() async {
    if (await journalOf(database).exists()) {
      await _clearJournal();
    }
    await renameWhenFree(_prepared, database.path);
  }

  /// Takes the journal out of the empty place, where it would break the copy.
  /// It is of the last database that was put aside, unless that one has its own.
  Future<void> _clearJournal() async {
    final journal = journalOf(database);
    final aside = await _lastAside();
    if (aside == null || await journalOf(aside).exists()) {
      await journal.delete();
    } else {
      await renameWhenFree(journal, journalOf(aside).path);
    }
  }

  /// The last database that a restore put aside, or null when there is none.
  Future<File?> _lastAside() async {
    final folder = copiesFolderOf(database);
    final last = (await copiesIn(folder))
        .where((copy) => copy.isBeforeRestore)
        .firstOrNull;
    return last == null ? null : File(p.join(folder.path, last.fileName));
  }
}

Future<void> _renameIfThere(File file, File target) async {
  if (await file.exists()) {
    await renameWhenFree(file, target.path);
  }
}

/// Runs [act], and turns what the disk refuses into a [RestoreFailure], with
/// what [problemOf] says of it.
Future<void> _guard(
  Future<void> Function() act, {
  required RestoreProblem Function(FileSystemException error) problemOf,
}) async {
  try {
    await act();
  } on FileSystemException catch (error, stackTrace) {
    Error.throwWithStackTrace(
      RestoreFailure(problemOf(error), cause: error),
      stackTrace,
    );
  }
}

RestoreProblem _problemOfCopying(FileSystemException error) {
  return error is PathNotFoundException
      ? RestoreProblem.gone
      : restoreProblemOf(error);
}

RestoreProblem _problemOfMoving(FileSystemException error) {
  return isHeldByAnother(error)
      ? RestoreProblem.inUse
      : restoreProblemOf(error);
}
