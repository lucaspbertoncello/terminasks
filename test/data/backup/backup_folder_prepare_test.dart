import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/backup/backup_folder.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/hold_file.dart';
import '../../support/backup/hot_journal.dart';
import '../../support/backup/is_restore_failure.dart';
import '../../support/backup/titled_data.dart';
import '../../support/backup/titles_at_startup.dart';
import '../../support/backup/watch_renames.dart';

const String _database = 'terminasks.sqlite';
const String _prepared = '$_database.parcial';
const String _name = '2026-12-24-081200.sqlite';

void main() {
  late CopiesPlace place;
  late File copyFile;
  final BackupCopy copy = copyNamed(_name);

  setUp(() async {
    place = CopiesPlace();
    copyFile = place.file(_name);
    place.copies.createSync();
    await saveData(place.database);
  });

  Future<void> expectRefused(RestoreProblem problem) {
    return expectLater(
      place.folder.prepare(copy),
      throwsA(isRestoreFailure(problem)),
    );
  }

  test('leaves the copy beside the database, and changes nothing '
      'else', () async {
    await saveData(copyFile, title: newTitle);
    final bytes = copyFile.readAsBytesSync();

    await place.folder.prepare(copy);

    expect(place.dataNames, unorderedEquals([_database, 'copias', _prepared]));
    expect(place.beside('.parcial').readAsBytesSync(), bytes);
    expect(place.names, [_name]);
    expect(copyFile.readAsBytesSync(), bytes);
    expect(titlesIn(place.database), {oldTitle});
  });

  test('takes the journal of the copy, and leaves the two as they '
      'were', () async {
    await leaveHotJournal(copyFile);

    await place.folder.prepare(copy);

    expect(place.dataNames, unorderedEquals([_database, 'copias', _prepared]));
    expect(titlesIn(place.beside('.parcial')), {oldTitle});
    expect(place.names, unorderedEquals([_name, '$_name-journal']));
    expect(titlesIn(copyFile), {oldTitle});
  });

  test('does not undo a copy with the journal of another one', () async {
    await leaveHotJournal(place.beside('.conferindo'));
    await saveData(copyFile, title: newTitle);

    await place.folder.prepare(copy);

    expect(titlesIn(place.beside('.parcial')), {newTitle});
    expect(place.dataNames, unorderedEquals([_database, 'copias', _prepared]));
  });

  for (final (problem, save) in <(RestoreProblem, void Function(File))>[
    (RestoreProblem.damaged, (file) => file.writeAsStringSync('text')),
    (
      RestoreProblem.newer,
      (file) => sqlite3.open(file.path)
        ..userVersion = AppDatabase.version + 1
        ..close(),
    ),
    (RestoreProblem.gone, (file) => file.deleteSync()),
  ]) {
    test('a copy that is ${problem.name} is refused, and what was there '
        'stays', () async {
      await saveData(copyFile, title: newTitle);
      save(copyFile);
      place.beside('.parcial').writeAsStringSync('the one of before');

      await expectRefused(problem);

      expect(
        place.dataNames,
        unorderedEquals([_database, 'copias', _prepared]),
      );
      expect(place.beside('.parcial').readAsStringSync(), 'the one of before');
      expect(titlesIn(place.database), {oldTitle});
    });
  }

  test('a file that cannot be written is a problem of the folder', () async {
    await saveData(copyFile, title: newTitle);
    Directory(place.beside('.conferindo').path).createSync();

    await expectRefused(RestoreProblem.folder);

    expect(place.beside('.parcial').existsSync(), isFalse);
  });

  test('a disk with no room is told, and nothing is left', () async {
    await saveData(copyFile, title: newTitle);

    await IOOverrides.runZoned(
      () => expectLater(
        BackupFolder(database: place.database).prepare(copy),
        throwsA(isRestoreFailure(RestoreProblem.diskFull)),
      ),
      createFile: (path) {
        final file = Zone.root.run(() => File(path));
        return path.endsWith('.conferindo') ? _FileWithNoRoom(file) : file;
      },
    );

    expect(place.dataNames, unorderedEquals([_database, 'copias']));
  });

  test('waits for a program that holds what was just written', () async {
    await saveData(copyFile, title: newTitle);
    var refusals = 1;

    await watchRenames(
      () => BackupFolder(database: File(place.database.path)).prepare(copy),
      beforeRename: (from, _) {
        if (refusals-- > 0) {
          throw FileSystemException('held', from, const OSError('', 32));
        }
      },
    );

    expect(titlesIn(place.beside('.parcial')), {newTitle});
  }, skip: onlyWindowsHolds);

  group('with a swap to end', () {
    setUp(() async {
      place.database.deleteSync();
      await saveData(place.beside('.parcial'), title: 'a que falta entrar');
    });

    test('a broken copy does not take away what ends it', () async {
      copyFile.writeAsStringSync('text');

      await expectRefused(RestoreProblem.damaged);

      expect(await titlesAtStartup(place.database), {'a que falta entrar'});
    });

    test('another copy that was checked takes its place', () async {
      await saveData(copyFile, title: newTitle);

      await place.folder.prepare(copy);

      expect(await titlesAtStartup(place.database), {newTitle});
    });
  });
}

/// A file that gets its first half, and then finds the disk full.
final class _FileWithNoRoom extends Fake implements File {
  _FileWithNoRoom(this._file);

  final File _file;

  @override
  String get path => _file.path;

  @override
  Future<bool> exists() => _file.exists();

  @override
  Future<FileSystemEntity> delete({bool recursive = false}) => _file.delete();

  @override
  Future<RandomAccessFile> open({FileMode mode = FileMode.read}) async {
    await _file.writeAsString('half');
    throw FileSystemException('no room', path, const OSError('', 112));
  }
}
