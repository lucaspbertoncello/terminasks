import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

import '../../support/database/refused_writes.dart';
import '../../support/database/sample_rows.dart';

/// [categoryRow] as the app reads it.
final Category _garden = Category(
  id: 'category-1',
  name: 'garden',
  color: CategoryColor.green,
);

final Category _renamed = Category(
  id: 'category-1',
  name: 'Saúde',
  color: CategoryColor.blue,
);

final SampleRow _houseRow = {
  ...categoryRow,
  'id': 'category-2',
  'name': 'house',
  'name_key': 'house',
  'position': 3,
};

void main() {
  late AppDatabase database;
  late CategoriesRepository categories;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    categories = CategoriesRepository(database, now: () => laterMoment);
    await database.customStatement('DELETE FROM categories');
    await insertRow(database, 'categories', _houseRow);
    await insertRow(database, 'categories', categoryRow);
  });
  tearDown(() => database.close());

  test('all gives the categories in the order of the list', () async {
    final list = await categories.all();

    expect([for (final one in list) one.id], ['category-1', 'category-2']);
  });

  test('all that the database refuses is a write failure', () async {
    await database.customStatement('ALTER TABLE categories RENAME TO lost');

    await expectLater(
      categories.all(),
      throwsA(isWriteFailure(isDiskFull: false)),
    );
  });

  test(
    'save writes the name, its key and the color, and keeps the place',
    () async {
      await categories.save(_renamed);

      expect(await rowOf(database, 'categories', 'category-1'), {
        ...categoryRow,
        'name': 'Saúde',
        'name_key': 'saude',
        'color': 'blue',
        'updated_at': savedLater,
      });
      expect(await rowOf(database, 'categories', 'category-2'), _houseRow);
    },
  );

  test('save of one that is not there writes nothing', () async {
    await categories.save(
      Category(id: 'gone', name: 'Saúde', color: CategoryColor.blue),
    );

    expect(await categories.all(), [
      _garden,
      Category(id: 'category-2', name: 'house', color: CategoryColor.green),
    ]);
  });

  test('a name that another one has is refused by save', () async {
    final before = await rowsOf(database, 'categories');

    await expectLater(
      categories.save(
        Category(id: 'category-1', name: 'Hoúse', color: CategoryColor.blue),
      ),
      throwsA(isWriteFailure(isDiskFull: false)),
    );
    expect(await rowsOf(database, 'categories'), before);
  });

  test(
    'a save and a delete that the database refuses change nothing',
    () async {
      final before = await rowsOf(database, 'categories');
      await refuseWrites(database, 'categories');

      await expectLater(
        categories.save(_renamed),
        throwsA(isWriteFailure(isDiskFull: false)),
      );
      await expectLater(
        categories.delete('category-1'),
        throwsA(isWriteFailure(isDiskFull: false)),
      );
      expect(await rowsOf(database, 'categories'), before);
    },
  );
}
