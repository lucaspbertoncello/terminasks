import 'dart:io';

import 'package:drift/drift.dart' show MigrationStrategy;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:terminasks/data/categories/categories_repository.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/data/database/newer_database_exception.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/starting_categories.dart';

import '../../support/database/sample_rows.dart';

/// Dies after the tables were created and before drift saves the version.
final class _DyingDatabase extends AppDatabase {
  _DyingDatabase(super.executor);

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: super.migration.onCreate,
    beforeOpen: (_) => throw const FormatException('died'),
  );
}

void main() {
  late File file;

  setUp(() {
    final folder = Directory.systemTemp.createTempSync('terminasks-creation-');
    addTearDown(() => folder.deleteSync(recursive: true));
    file = File('${folder.path}/terminasks.sqlite');
  });

  Future<List<Category>> read(AppDatabase database) {
    return CategoriesRepository(database, now: DateTime.now).watchAll().first;
  }

  /// Opens the file with the app as it is, reads its categories and closes it.
  Future<List<Category>> reopen() async {
    final database = AppDatabase(NativeDatabase(file));
    try {
      return await read(database);
    } finally {
      await database.close();
    }
  }

  final startsWithTheFive = isA<List<Category>>().having(
    (list) => [
      for (final category in list) (name: category.name, color: category.color),
    ],
    'names and colors',
    startingCategories,
  );

  test('a new one has the starting categories, in their order', () async {
    expect(await reopen(), startsWithTheFive);
  });

  test('they were created when it was opened, each with its id', () async {
    final database = AppDatabase(
      NativeDatabase(file),
      now: () => savedMoment.toLocal(),
    );
    addTearDown(database.close);

    final rows = await rowsOf(database, 'categories');
    expect(rows.map((row) => row['id']).toSet(), hasLength(5));
    expect(rows.map((row) => row['id']), everyElement(hasLength(36)));
    expect(rows.map((row) => row['created_at']), everyElement(savedAt));
    expect(rows.map((row) => row['updated_at']), everyElement(savedAt));
  });

  test('the deleted ones do not come back', () async {
    final database = AppDatabase(NativeDatabase(file));
    await database.customStatement('DELETE FROM categories');
    await database.close();

    expect(await reopen(), isEmpty);
  });

  test('opens again after it died between the tables and the rows', () async {
    final dying = AppDatabase(
      NativeDatabase(file),
      now: () => throw const FormatException('died'),
    );
    await expectLater(read(dying), throwsFormatException);
    await dying.close();

    expect(await reopen(), startsWithTheFive);
  });

  test('opens again after it died before drift saved the version', () async {
    final dying = _DyingDatabase(NativeDatabase(file));
    await expectLater(read(dying), throwsFormatException);
    await dying.close();

    expect(await reopen(), startsWithTheFive);
  });

  for (final (name, version, refusal) in [
    ('greater', AppDatabase.version + 1, isA<NewerDatabaseException>()),
    ('unknown', -1, isStateError),
  ]) {
    test('a file with a $name version is refused, and stays as it '
        'was', () async {
      await reopen();
      sqlite3.open(file.path)
        ..userVersion = version
        ..close();
      final bytes = file.readAsBytesSync();

      await expectLater(reopen(), throwsA(refusal));

      expect(file.readAsBytesSync(), bytes);
    });
  }
}
