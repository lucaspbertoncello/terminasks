import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database.dart';

import '../../support/database/sample_rows.dart';
import '../../support/database/table_rules.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    // The ones that a new database starts with.
    await database.customStatement('DELETE FROM categories');
  });
  tearDown(() => database.close());

  Future<void> insert([SampleRow changes = const {}]) {
    return insertRow(database, 'categories', {...categoryRow, ...changes});
  }

  test('takes a category', () async {
    await insert();

    final row = await database.select(database.categoriesTable).getSingle();
    expect(
      row,
      CategoryRow(
        id: 'category-1',
        name: 'garden',
        nameKey: 'garden',
        color: 'green',
        position: 0,
        createdAt: savedMoment,
        updatedAt: savedMoment,
      ),
    );
  });

  testInstantColumns(insert, ['created_at', 'updated_at']);
  testEmptyColumns(insert, table: 'categories', row: categoryRow);

  const nameCheck = 'length(name) BETWEEN 1 AND 24 AND name = trim(name)';
  final names = {
    'empty': '',
    'of 25 letters': 'a' * 25,
    'starting with a space': ' garden',
    'ending with a space': 'garden ',
  };
  for (final MapEntry(key: description, value: name) in names.entries) {
    test('refuses a name $description', () async {
      await expectLater(insert({'name': name}), refusedByCheck(nameCheck));
    });
  }

  test('takes a name of 1 letter and one of 24', () async {
    await insert({'id': 'short', 'name': 'a', 'name_key': 'a'});
    await expectLater(
      insert({'id': 'long', 'name': 'a' * 24, 'name_key': 'a' * 24}),
      completes,
    );
  });

  const colors = [
    'blue',
    'cyan',
    'green',
    'yellow',
    'orange',
    'red',
    'violet',
    'pink',
  ];
  for (final color in colors) {
    test('takes the color $color', () async {
      await expectLater(insert({'color': color}), completes);
    });
  }

  test('refuses a color out of the eight', () async {
    await expectLater(
      insert({'color': 'gray'}),
      refusedByCheck(
        "color IN ('blue', 'cyan', 'green', 'yellow', "
        "'orange', 'red', 'violet', 'pink')",
      ),
    );
  });

  test('refuses the same id twice', () async {
    await insert();

    await expectLater(
      insert({'name_key': 'kitchen'}),
      refusedWith('UNIQUE constraint failed: categories.id'),
    );
  });

  test('refuses the same name key twice', () async {
    await insert();

    await expectLater(
      insert({'id': 'category-2'}),
      refusedWith('UNIQUE constraint failed: categories.name_key'),
    );
  });
}
