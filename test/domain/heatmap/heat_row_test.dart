import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/heatmap/heat_row.dart';

final List<Category> _categories = [
  Category(id: 'home', name: 'Casa', color: CategoryColor.blue),
  Category(id: 'work', name: 'Trabalho', color: CategoryColor.cyan),
  Category(id: 'study', name: 'Estudo', color: CategoryColor.violet),
];

void main() {
  test('only the categories with something done, the largest first', () {
    final rows = heatCategoryRows({
      'none': 2,
      'work': 8,
      'home': 4,
    }, _categories);

    expect(rows, [
      (name: '+trabalho', color: CategoryColor.cyan, count: 8, sixteenths: 16),
      (name: '+casa', color: CategoryColor.blue, count: 4, sixteenths: 8),
      (name: 'sem categoria', color: null, count: 2, sixteenths: 4),
    ]);
  });

  test('a tie goes in the order of the categories, with none last', () {
    final rows = heatCategoryRows({
      'none': 1,
      'study': 1,
      'work': 1,
      'home': 1,
    }, _categories);

    expect(
      [for (final row in rows) row.name],
      ['+casa', '+trabalho', '+estudo', 'sem categoria'],
    );
  });

  test('a tie keeps the order in a list too long for a stable sort', () {
    // A sort of Dart keeps a tie in order only up to 33 items.
    final many = [
      for (var i = 0; i < 40; i++)
        Category(id: 'c$i', name: 'c$i', color: CategoryColor.blue),
    ];

    final rows = heatCategoryRows({
      'none': 1,
      for (final category in many) category.id: 1,
    }, many);

    expect(
      [for (final row in rows) row.name],
      [for (var i = 0; i < 40; i++) '+c$i', 'sem categoria'],
    );
  });

  test('the bar goes in the nearest sixteenth', () {
    final rows = heatCategoryRows({'home': 13, 'work': 10}, _categories);

    expect([for (final row in rows) row.sixteenths], [16, 12]);
  });

  test('nothing done has no row', () {
    expect(heatCategoryRows(const {}, _categories), isEmpty);
  });

  test('the seven days of the week, with no color', () {
    final rows = heatWeekdayRows(const [4, 2, 0, 1, 0, 0, 0]);

    expect(
      [for (final row in rows) row.name],
      ['segunda', 'terça', 'quarta', 'quinta', 'sexta', 'sábado', 'domingo'],
    );
    expect([for (final row in rows) row.count], [4, 2, 0, 1, 0, 0, 0]);
    expect([for (final row in rows) row.sixteenths], [16, 8, 0, 4, 0, 0, 0]);
    expect(rows.every((row) => row.color == null), isTrue);
  });

  test('a week with nothing done has seven empty rows', () {
    final rows = heatWeekdayRows(const [0, 0, 0, 0, 0, 0, 0]);

    expect(rows, hasLength(7));
    expect(rows.every((row) => row.sixteenths == 0), isTrue);
  });

  test('the rows cannot be changed', () {
    final rows = heatCategoryRows({'home': 1}, _categories);

    expect(rows.removeLast, throwsUnsupportedError);
    expect(
      heatWeekdayRows(const [0, 0, 0, 0, 0, 0, 0]).removeLast,
      throwsUnsupportedError,
    );
  });
}
