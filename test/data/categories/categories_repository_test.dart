import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/categories/category_name.dart';

import '../../support/database/refused_writes.dart';
import '../../support/database/sample_rows.dart';

Category _category(String name, {CategoryColor color = CategoryColor.green}) {
  return Category(id: 'id of $name', name: name, color: color);
}

void main() {
  late AppDatabase database;
  late CategoriesRepository categories;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    categories = CategoriesRepository(database, now: () => savedMoment);
    await database.customStatement('DELETE FROM categories');
  });
  tearDown(() => database.close());

  test('puts each new one at the end of the list, and tells it', () async {
    final seen = StreamIterator(categories.watchAll());
    addTearDown(seen.cancel);
    Future<List<Category>> next() async {
      expect(await seen.moveNext(), isTrue);
      return seen.current;
    }

    expect(await next(), isEmpty);
    // Out of the order of the names and of the ids.
    final list = [_category('Horta'), _category('Casa'), _category('Jardim')];
    for (var count = 1; count <= list.length; count++) {
      await categories.add(list[count - 1]);
      expect(await next(), list.sublist(0, count));
    }
  });

  test('lists by the position, and by the id when it is the same', () async {
    for (final (id, position) in [('a', 2), ('d', 0), ('c', 1), ('b', 1)]) {
      await insertRow(database, 'categories', {
        ...categoryRow,
        'id': id,
        'name': id,
        'name_key': id,
        'position': position,
      });
    }

    final list = await categories.watchAll().first;

    expect([for (final category in list) category.id], ['d', 'b', 'c', 'a']);
  });

  test('goes after the last one, even with a gap in the list', () async {
    await insertRow(database, 'categories', {...categoryRow, 'position': 7});

    await categories.add(_category('Casa'));

    final rows = await rowsOf(database, 'categories');
    expect(rows.last, {
      'id': 'id of Casa',
      'name': 'Casa',
      'name_key': 'casa',
      'color': 'green',
      'position': 8,
      'created_at': savedAt,
      'updated_at': savedAt,
    });
  });

  test('refuses a name that another one has, whatever its accents', () async {
    await categories.add(_category('Casa'));

    await expectLater(
      categories.add(_category('casá')),
      throwsA(isWriteFailure(isDiskFull: false)),
    );
    expect(await categories.watchAll().first, [_category('Casa')]);
  });

  test('takes every color', () async {
    final list = [
      for (final color in CategoryColor.values)
        _category('Cor ${color.code}', color: color),
    ];
    for (final category in list) {
      await categories.add(category);
    }

    expect(await categories.watchAll().first, list);
  });

  test('takes the longest name', () async {
    final longest = _category('ã' * maxCategoryNameLength);
    await categories.add(longest);

    expect(await categories.watchAll().first, [longest]);
  });
}
