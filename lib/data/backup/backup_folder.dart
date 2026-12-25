import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:terminasks/data/backup/guard_backup.dart';
import 'package:terminasks/data/backup/rename_when_free.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_schedule.dart';

const String _folderName = 'copias';

/// What goes after the name of a file that is still being written.
const String _partial = '.parcial';

/// What SQLite puts after the name of a file, for what it may have to undo.
const String _journal = '-journal';

/// The copies on this computer, in the folder `copias`, beside the database.
/// The tests put another in its place.
///
/// What the disk or SQLite refuses is a `BackupFailure`.
class BackupFolder {
  /// The copies of [database]. Nothing touches the disk until it is asked.
  BackupFolder({required this.database});

  /// The file of the database.
  final File database;

  final Set<BackupCopy> _beingWritten = {};

  Directory get _folder {
    return Directory(p.join(database.parent.path, _folderName));
  }

  /// The copies that are there, the newest first. Without the folder, none.
  Future<List<BackupCopy>> list() async {
    return [
      for (final name in await _fileNames()) ?BackupCopy.fromFileName(name),
    ]..sort();
  }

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
        await _deleteIfFree(target);
        await _deleteIfFree(File('${target.path}$_journal'));
        _beingWritten.remove(copy);
      }
    });
  }

  /// Deletes the expired copies, and what a power cut left half done.
  ///
  /// What does not let itself be deleted stays for the next time.
  Future<void> tidy() async {
    for (final copy in expiredBackups(await list())) {
      await _deleteIfFree(fileOf(copy));
    }
    // After the copies: without its journal, one that stayed could be broken.
    for (final name in await _fileNames()) {
      if (await _isLeftover(name)) {
        await _deleteIfFree(_fileNamed(name));
      }
    }
  }

  Future<List<String>> _fileNames() => guardBackup(() async {
    if (!await _folder.exists()) {
      return [];
    }
    return [
      await for (final entry in _folder.list())
        if (entry is File) p.basename(entry.path),
    ];
  });

  Future<bool> _isLeftover(String name) async {
    if (name.endsWith(_partial) || name.endsWith('$_partial$_journal')) {
      return !_beingWritten.any((copy) => name.startsWith(copy.fileName));
    }
    if (!name.endsWith(_journal)) {
      return false;
    }
    final copy = BackupCopy.fromFileName(
      name.substring(0, name.length - _journal.length),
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

/// Deletes [file], if it is there and nobody holds it.
Future<void> _deleteIfFree(File file) async {
  try {
    await file.delete();
  } on FileSystemException {
    // It is only in the way: the next tidy tries again.
  }
}
