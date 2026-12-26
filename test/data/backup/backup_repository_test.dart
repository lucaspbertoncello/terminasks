import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/is_backup_failure.dart';
import '../../support/backup/make_copy.dart';
import '../../support/database/sample_rows.dart';

/// One row of each kind that makes the data worth a copy.
final Map<String, SampleRow> _rows = {
  'notes': {...noteRow, 'folder_id': null},
  'routines': routineRow,
  'tasks': {...taskRow, 'category_id': null, 'note_id': null},
};

const String _name = '2026-12-24-081200.sqlite';

void main() {
  late CopiesPlace place;

  setUp(() => place = CopiesPlace());

  /// Opens the database as the app does, until the test ends.
  AppDatabase open() {
    final database = openAppDatabase(place.database, now: () => savedMoment);
    addTearDown(database.close);
    return database;
  }

  /// Opens the copy that was made, until the test ends.
  Database openCopy() {
    final copy = sqlite3.open(place.file(_name).path, mode: OpenMode.readOnly);
    addTearDown(copy.close);
    return copy;
  }

  test('the copy is a whole database, with what this one has', () async {
    final database = open();
    await insertRows(database, _rows);

    final made = await makeCopy(database, place.folder);

    expect(made?.fileName, _name);
    expect(place.names, [_name]);
    final copy = openCopy();
    for (final MapEntry(key: table, value: row) in _rows.entries) {
      expect(copy.select('SELECT * FROM $table'), [row], reason: table);
    }
    expect(copy.select('SELECT id FROM categories'), hasLength(5));
    expect(copy.userVersion, database.schemaVersion);
    expect(copy.select('PRAGMA quick_check').single.values, ['ok']);
  });

  test('the database goes on as it was, and takes the next write', () async {
    final database = open();
    await insertRows(database, _rows);

    await makeCopy(database, place.folder);
    await insertRow(database, 'routines', {...routineRow, 'id': 'routine-2'});

    expect(await rowsOf(database, 'routines'), hasLength(2));
    expect(openCopy().select('SELECT * FROM routines'), hasLength(1));
  });

  for (final MapEntry(key: table, value: row) in _rows.entries) {
    test('copies a database that only has something in $table', () async {
      final database = open();
      await insertRow(database, table, row);

      expect(await makeCopy(database, place.folder), copyNamed(_name));
      expect(place.names, [_name]);
    });
  }

  test('a removed task is worth a copy too', () async {
    final database = open();
    // Only a task of a routine is removed, and the routine alone would do.
    await database.customStatement('PRAGMA foreign_keys = OFF');
    await insertRow(database, 'tasks', {
      ...?_rows['tasks'],
      'routine_id': 'routine-1',
      'removed': 1,
    });

    expect(await makeCopy(database, place.folder), copyNamed(_name));
  });

  test('does not copy a database with only the starting categories', () async {
    final database = open();

    expect(await makeCopy(database, place.folder), isNull);
    expect(await rowsOf(database, 'categories'), hasLength(5));
    expect(place.copies.existsSync(), isFalse);
  });

  test('a second copy in the same second takes the next one', () async {
    final database = open();
    await insertRows(database, _rows);

    await makeCopy(database, place.folder);
    final second = await makeCopy(database, place.folder);

    expect(second?.fileName, '2026-12-24-081201.sqlite');
    expect(place.names, hasLength(2));
  });

  test('a file in the place of the folder is a problem of the '
      'folder', () async {
    final database = open();
    await insertRows(database, _rows);
    File(place.copies.path).writeAsStringSync('not a folder');

    await expectLater(
      makeCopy(database, place.folder),
      throwsA(
        isBackupFailure(
          BackupProblem.folder,
          cause: isA<FileSystemException>(),
        ),
      ),
    );
  });
}
