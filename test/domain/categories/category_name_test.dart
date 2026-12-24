import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/domain/categories/next_category_color.dart';

import '../../support/oracle_categories.dart';
import '../../support/oracle_file.dart';

List<Map<String, Object?>> _entries(Object? list) {
  return (list as List<Object?>).cast<Map<String, Object?>>();
}

void main() {
  final rules = readOracleFile('category_rules.json') as Map<String, Object?>;
  final existing = oracleCategories(rules['categories']);
  final additions = _entries(rules['add']);
  final keys = _entries(rules['keys']);

  test('there are 14 names to add and 12 keys to compare with', () {
    expect(additions, hasLength(14));
    expect(keys, hasLength(12));
  });

  for (final (index, entry) in additions.indexed) {
    final name = entry['name'] as String;

    test('add $index: "$name"', () {
      final problem = categoryNameProblem(name, existing);

      expect(problem?.text, entry['error']);
      final added = entry['added'];
      if (added != null) {
        final category = Category(
          id: 'novo',
          name: name,
          color: nextCategoryColor(existing),
        );
        expect([category], oracleCategories([added]));
      }
    });
  }

  for (final (index, entry) in keys.indexed) {
    final name = entry['name'] as String;

    test('keys $index: "$name"', () {
      expect(categoryKey(name), entry['key']);
      expect(categoryTag(name), entry['tag']);
    });
  }

  test('takes a name with spaces around it', () {
    expect(categoryNameProblem(' Jardim ', existing), isNull);
  });

  test('measures the name without the spaces around it', () {
    expect(categoryNameProblem('  ${'a' * 24}  ', existing), isNull);
    expect(
      categoryNameProblem('  ${'a' * 25}  ', existing),
      CategoryNameProblem.tooLong,
    );
  });

  test('counts an emoji as two letters, as the browser does', () {
    expect(categoryNameProblem('🌱' * 12, existing), isNull);
    expect(
      categoryNameProblem('🌱' * 13, existing),
      CategoryNameProblem.tooLong,
    );
  });

  test('tells why a name is refused', () {
    expect(categoryNameProblem(' ', existing), CategoryNameProblem.empty);
    expect(categoryNameProblem('casa', existing), CategoryNameProblem.taken);
  });

  test('turns any run of spaces of a tag into one hyphen', () {
    expect(categoryTag(' Horta \t Nova '), '+horta-nova');
  });
}
