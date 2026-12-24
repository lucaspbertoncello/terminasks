import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

/// The categories written in [json], a list of an oracle file.
List<Category> oracleCategories(Object? json) {
  return [
    for (final entry in (json as List<Object?>).cast<Map<String, Object?>>())
      Category(
        id: entry['id'] as String,
        name: entry['name'] as String,
        color: CategoryColor.values.singleWhere(
          (color) => color.code == entry['color'],
        ),
      ),
  ];
}
