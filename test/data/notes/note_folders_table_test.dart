import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/table_rules.dart';

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  Future<void> insert([SampleRow changes = const {}]) {
    return insertRow(database, 'note_folders', {...noteFolderRow, ...changes});
  }

  test('takes a folder', () async {
    await insert();

    final row = await database.select(database.noteFoldersTable).getSingle();
    expect(
      row,
      NoteFolderRow(
        id: 'folder-1',
        name: 'recipes',
        createdAt: savedMoment,
        updatedAt: savedMoment,
      ),
    );
  });

  testInstantColumns(insert, ['created_at', 'updated_at']);
  testEmptyColumns(insert, table: 'note_folders', row: noteFolderRow);

  test('takes a name of 1 letter and one of 60', () async {
    await insert({'id': 'short', 'name': 'a'});
    await expectLater(insert({'id': 'long', 'name': 'a' * 60}), completes);
  });

  for (final length in [0, 61]) {
    test('refuses a name of $length letters', () async {
      await expectLater(
        insert({'name': 'a' * length}),
        refusedByCheck('length(name) BETWEEN 1 AND 60'),
      );
    });
  }

  test('refuses the same id twice', () async {
    await insert();

    await expectLater(
      insert(),
      refusedWith('UNIQUE constraint failed: note_folders.id'),
    );
  });
}
