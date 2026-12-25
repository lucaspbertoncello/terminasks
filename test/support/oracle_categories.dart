import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

import 'oracle_file.dart';

/// The categories written in [json], a list of an oracle file.
List<Category> oracleCategories(Object? json) {
  return [
    for (final entry in oracleEntries(json))
      Category(
        id: entry['id'] as String,
        name: entry['name'] as String,
        color: CategoryColor.values.singleWhere(
          (color) => color.code == entry['color'],
        ),
      ),
  ];
}
