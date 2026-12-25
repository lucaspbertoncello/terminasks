import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

/// The color of a new category beside the [existing] ones: the first one that
/// none of them has, or blue when all are taken.
CategoryColor nextCategoryColor(Iterable<Category> existing) {
  final taken = {for (final category in existing) category.color};
  return CategoryColor.values.firstWhere(
    (color) => !taken.contains(color),
    orElse: () => CategoryColor.blue,
  );
}
