import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/starting_categories.dart';

import '../../support/oracle_file.dart';

void main() {
  final rules = readOracleFile('category_rules.json') as Map<String, Object?>;
  final defaults = (rules['defaults'] as List<Object?>)
      .cast<Map<String, Object?>>();

  test('there are as many starting categories as in today app', () {
    expect(defaults, hasLength(5));
    expect(startingCategories, hasLength(defaults.length));
  });

  for (final (index, entry) in defaults.indexed) {
    test('defaults $index: ${entry['name']}', () {
      final (:name, :color) = startingCategories[index];

      expect(name, entry['name']);
      expect(color.code, entry['color']);
    });
  }
}
