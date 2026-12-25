import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/backup/backup_repository_provider.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/database/open_app_database.dart';
import 'package:terminasks/domain/backup/backup_copy.dart';
import 'package:terminasks/domain/backup/backup_failure.dart';

import '../../support/backup/copies_place.dart';
import '../../support/backup/copy_named.dart';
import '../../support/backup/is_backup_failure.dart';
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

  /// Opens a database with [_rows] whose [table] cannot be read.
  Future<AppDatabase> openBroken(String table) async {
    final whole = openAppDatabase(place.database, now: () => savedMoment);
    await insertRows(whole, _rows);
    await whole.close();
    _breakTable(place.database, table);
    return open();
  }

  /// Asks for the copy of 24/12/2026, 08:12, as the app does.
  Future<BackupCopy?> copyOf(AppDatabase database) {
    final container = ProviderContainer.test(
      overrides: [appDatabaseProvider.overrideWithValue(database)],
    );
    return container
        .read(backupRepositoryProvider)
        .copyInto(place.folder, moment: DateTime(2026, 12, 24, 8, 12));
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

    final made = await copyOf(database);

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

    await copyOf(database);
    await insertRow(database, 'routines', {...routineRow, 'id': 'routine-2'});

    expect(await rowsOf(database, 'routines'), hasLength(2));
    expect(openCopy().select('SELECT * FROM routines'), hasLength(1));
  });

  for (final MapEntry(key: table, value: row) in _rows.entries) {
    test('copies a database that only has something in $table', () async {
      final database = open();
      await insertRow(database, table, row);

      expect(await copyOf(database), copyNamed(_name));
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

    expect(await copyOf(database), copyNamed(_name));
  });

  test('does not copy a database with only the starting categories', () async {
    final database = open();

    expect(await copyOf(database), isNull);
    expect(await rowsOf(database, 'categories'), hasLength(5));
    expect(place.copies.existsSync(), isFalse);
  });

  test('a second copy in the same second takes the next one', () async {
    final database = open();
    await insertRows(database, _rows);

    await copyOf(database);
    final second = await copyOf(database);

    expect(second?.fileName, '2026-12-24-081201.sqlite');
    expect(place.names, hasLength(2));
  });

  test('a broken database gives no copy, and says that it is '
      'damaged', () async {
    final database = await openBroken('settings');

    await expectLater(
      copyOf(database),
      throwsA(
        isBackupFailure(BackupProblem.damaged, cause: isA<SqliteException>()),
      ),
    );
    expect(place.names, isEmpty);
  });

  test('says that it is damaged also when it breaks on looking for '
      'data', () async {
    final database = await openBroken('tasks');

    await expectLater(
      copyOf(database),
      throwsA(
        isBackupFailure(BackupProblem.damaged, cause: isA<SqliteException>()),
      ),
    );
    expect(place.copies.existsSync(), isFalse);
  });

  test('a file in the place of the folder is a problem of the '
      'folder', () async {
    final database = open();
    await insertRows(database, _rows);
    File(place.copies.path).writeAsStringSync('not a folder');

    await expectLater(
      copyOf(database),
      throwsA(
        isBackupFailure(
          BackupProblem.folder,
          cause: isA<FileSystemException>(),
        ),
      ),
    );
  });
}

/// Writes over the first page of [table], in the closed [file]. SQLite only
/// finds it out when it reads that table.
void _breakTable(File file, String table) {
  final database = sqlite3.open(file.path);
  final pageSize = database.select('PRAGMA page_size').single.values.single;
  final root = database
      .select('SELECT rootpage FROM sqlite_master WHERE name = ?', [table])
      .single
      .values
      .single;
  database.close();
  if (pageSize is! int || root is! int) {
    throw StateError('SQLite did not say where $table is.');
  }
  file.openSync(mode: FileMode.append)
    ..setPositionSync((root - 1) * pageSize)
    ..writeFromSync(List.filled(pageSize, 0xFF))
    ..closeSync();
}
