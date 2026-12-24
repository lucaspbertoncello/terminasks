import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/categories/next_category_color.dart';

import '../../support/oracle_file.dart';

Category _category(int index, CategoryColor color) {
  return Category(id: 'n$index', name: 'Assunto $index', color: color);
}

/// The list that today's app has after [count] categories were added to it.
List<Category> _listOf(int count) {
  final list = <Category>[];
  for (var index = 0; index < count; index++) {
    list.add(_category(index, nextCategoryColor(list)));
  }
  return list;
}

void main() {
  final rules = readOracleFile('category_rules.json') as Map<String, Object?>;
  final cases = (rules['nextColor'] as List<Object?>)
      .cast<Map<String, Object?>>();

  test('there are 10 lists of today app to compare with', () {
    expect(cases, hasLength(10));
  });

  for (final entry in cases) {
    final count = entry['count'] as int;

    test('nextColor after $count categories', () {
      expect(nextCategoryColor(_listOf(count)).code, entry['color']);
    });
  }

  test('takes the first color that is free, not the one after the last', () {
    final list = [
      _category(0, CategoryColor.blue),
      _category(1, CategoryColor.green),
    ];

    expect(nextCategoryColor(list), CategoryColor.cyan);
  });
}
