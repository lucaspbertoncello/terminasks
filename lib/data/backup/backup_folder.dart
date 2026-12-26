import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:terminasks/data/backup/backup_swap.dart';
import 'package:terminasks/data/backup/copies_folder.dart';
import 'package:terminasks/data/backup/delete_if_free.dart';
import 'package:terminasks/data/backup/guard_backup.dart';
import 'package:terminasks/data/backup/rename_when_free.dart';
import 'package:terminasks/data/backup/sqlite_journal.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_schedule.dart';

/// What goes after the name of a file that is still being written.
const String _partial = '.parcial';

/// The copies on this computer, in the folder `copias`, beside the database.
/// The tests put another in its place.
///
/// What the disk or SQLite refuses is a `BackupFailure` or, when a copy goes to
/// the place of the database, a `RestoreFailure`.
class BackupFolder {
  /// The copies of [database]. Nothing touches the disk until it is asked.
  BackupFolder({required this.database});

  /// The file of the database.
  final File database;

  final Set<BackupCopy> _beingWritten = {};

  Directory get _folder => copiesFolderOf(database);

  /// The copies that are there, the newest first. Without the folder, none.
  Future<List<BackupCopy>> list() => guardBackup(() => copiesIn(_folder));

  /// Where [copy] is, or would be.
  File fileOf(BackupCopy copy) => _fileNamed(copy.fileName);

  /// The copy to make at [moment], or at the first second after it that has no
  /// file yet.
  Future<BackupCopy> newCopy(DateTime moment, {bool isBeforeRestore = false}) {
    return guardBackup(() async {
      var second = moment;
      while (true) {
        final copy = BackupCopy.madeAt(
          second,
          isBeforeRestore: isBeforeRestore,
        );
        if (!await fileOf(copy).exists()) {
          return copy;
        }
        second = second.add(const Duration(seconds: 1));
      }
    });
  }

  /// Puts [copy] in the folder, in the place of the one with its name.
  ///
  /// [write] fills a file that only gets the name of [copy] when it is whole
  /// and on the disk. What it throws and is not of the disk nor of SQLite goes
  /// on as it came.
  Future<void> put(BackupCopy copy, Future<void> Function(File target) write) {
    return guardBackup(() async {
      final target = _fileNamed('${copy.fileName}$_partial');
      _beingWritten.add(copy);
      try {
        await _folder.create(recursive: true);
        await write(target);
        await _flush(target);
        await renameWhenFree(target, fileOf(copy).path);
      } finally {
        // With its new name there is nothing left to delete.
        await deleteIfFree(target);
        await deleteIfFree(journalOf(target));
        _beingWritten.remove(copy);
      }
    });
  }

  /// Deletes the expired copies, and what a power cut left half done.
  ///
  /// What does not let itself be deleted stays for the next time.
  Future<void> tidy() async {
    for (final copy in expiredBackups(await list())) {
      await deleteIfFree(fileOf(copy));
    }
    // After the copies: without its journal, one that stayed could be broken.
    final names = await guardBackup(() => fileNamesIn(_folder));
    for (final name in names) {
      if (await _isLeftover(name)) {
        await deleteIfFree(_fileNamed(name));
      }
    }
  }

  /// Leaves [copy] beside the database, checked and ready for [swap]. When it
  /// is refused, everything stays as it was.
  Future<void> prepare(BackupCopy copy) => _swap.prepare(fileOf(copy));

  /// Gives up the copy that was prepared. Never throws.
  Future<void> discard() => _swap.discard();

  /// Puts the prepared copy in the place of the database, which has to be
  /// closed, and the one of now among the copies, as made at [moment]. When it
  /// is refused, everything goes back to where it was. If that is refused too,
  /// the place stays empty: after a failure, [finishSwap] runs before the
  /// database opens, or an empty one would begin there.
  Future<void> swap(DateTime moment) async {
    final aside = await newCopy(moment, isBeforeRestore: true);
    await _swap.replaceDatabase(aside: fileOf(aside));
  }

  BackupSwap get _swap => BackupSwap(database);

  Future<bool> _isLeftover(String name) async {
    if (name.endsWith(_partial) || name.endsWith('$_partial$journalEnding')) {
      return !_beingWritten.any((copy) => name.startsWith(copy.fileName));
    }
    if (!name.endsWith(journalEnding)) {
      return false;
    }
    final copy = BackupCopy.fromFileName(
      name.substring(0, name.length - journalEnding.length),
    );
    return copy != null && !await fileOf(copy).exists();
  }

  File _fileNamed(String name) => File(p.join(_folder.path, name));
}

/// Waits until what was written in [file] is on the disk, and not only in the
/// memory of the system.
Future<void> _flush(File file) async {
  final opened = await file.open(mode: FileMode.append);
  try {
    await opened.flush();
  } finally {
    await opened.close();
  }
}
