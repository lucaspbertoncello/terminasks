import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/backup/check_copy.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/backup/restore_failure.dart';

import '../../support/backup/data_folder.dart';
import '../../support/backup/hot_journal.dart';
import '../../support/backup/is_restore_failure.dart';
import '../../support/backup/titled_data.dart';

/// Changes a closed database of the app, as another program would.
Future<void> _change(File file, void Function(Database database) change) async {
  await saveData(file);
  final database = sqlite3.open(file.path);
  change(database);
  database.close();
}

/// Leaves a database that is not of the app, with this [version].
Future<void> _saveOther(File file, {required int version}) async {
  sqlite3.open(file.path)
    ..execute('CREATE TABLE songs (title TEXT)')
    ..userVersion = version
    ..close();
}

/// What each file is, and what keeps it from being restored.
final Map<String, (Future<void> Function(File file), RestoreProblem?)> _files =
    {
      'a database of the app': (saveData, null),
      'one with a piece of the middle changed': (
        (file) async {
          await saveData(file);
          final bytes = file.readAsBytesSync();
          final middle = bytes.length ~/ 2;
          bytes.fillRange(middle, middle + 8192, 0xFF);
          file.writeAsBytesSync(bytes);
        },
        RestoreProblem.damaged,
      ),
      'half of one': (
        (file) async {
          await saveData(file);
          final bytes = file.readAsBytesSync();
          file.writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2));
        },
        RestoreProblem.damaged,
      ),
      'a plain text': (
        (file) => file.writeAsString('not a database, ' * 500),
        RestoreProblem.damaged,
      ),
      'an empty file': ((file) => file.create(), RestoreProblem.damaged),
      'the database of another program': (
        (file) => _saveOther(file, version: AppDatabase.version),
        RestoreProblem.damaged,
      ),
      'the database of another program, with a greater version': (
        (file) => _saveOther(file, version: AppDatabase.version + 1),
        RestoreProblem.damaged,
      ),
      'one that never got a version': (
        (file) => _change(file, (database) => database.userVersion = 0),
        RestoreProblem.damaged,
      ),
      'one of a newer version of the app': (
        (file) => _change(
          file,
          (database) => database.userVersion = AppDatabase.version + 1,
        ),
        RestoreProblem.newer,
      ),
      'a file that is not there': ((file) async {}, RestoreProblem.folder),
    };

/// What SQLite throws when it answers this [code].
Matcher _refusedWith(int code) {
  return isA<SqliteException>().having(
    (error) => error.resultCode,
    'resultCode',
    code,
  );
}

void main() {
  late File file;

  setUp(() => file = File('${newDataFolder().path}/copy.sqlite'));

  for (final MapEntry(key: name, value: (save, problem)) in _files.entries) {
    test('$name: ${problem?.name ?? 'nothing is wrong'}', () async {
      await save(file);
      final before = file.existsSync() ? file.readAsBytesSync() : null;

      expect(
        await checkCopy(file),
        problem == null
            ? isNull
            : isRestoreFailure(
                problem,
                // What is wrong with the copy itself is no error of the disk.
                cause: problem == RestoreProblem.folder
                    ? _refusedWith(SqlError.SQLITE_CANTOPEN)
                    : isNull,
              ),
      );

      // It looks at the file, and changes nothing in it.
      expect(file.existsSync() ? file.readAsBytesSync() : null, before);
      expect(file.parent.listSync(), hasLength(before == null ? 0 : 1));
    });
  }

  test('one that another program holds has the refusal of SQLite '
      'behind it', () async {
    await saveData(file);
    final other = sqlite3.open(file.path)..execute('BEGIN EXCLUSIVE');
    addTearDown(other.close);

    expect(
      await checkCopy(file),
      isRestoreFailure(
        RestoreProblem.inUse,
        cause: _refusedWith(SqlError.SQLITE_BUSY),
      ),
    );
  });

  test('undoes what the journal of the copy has to undo', () async {
    await leaveHotJournal(file);

    expect(await checkCopy(file), isNull);

    expect(journalBeside(file).existsSync(), isFalse);
    expect(titlesIn(file), {oldTitle});
  });

  test('lets the file go, whole or not', () async {
    for (final save in [saveData, (File file) => file.writeAsString('text')]) {
      await save(file);

      await checkCopy(file);

      // On Windows, only a file that nobody holds can be deleted.
      file.deleteSync();
    }
  });
}
