import 'package:drift/drift.dart';
import 'package:terminasks/data/database/app_database.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/categories/category_name.dart';

/// The category saved in [row].
Category categoryFromRow(CategoryRow row) {
  return Category(
    id: row.id,
    name: row.name,
    color: CategoryColor.values.singleWhere((color) => color.code == row.color),
  );
}

/// The row of a new [category], in the place [position] of the list.
Insertable<CategoryRow> newCategoryRow(
  Category category, {
  required int position,
  required DateTime createdAt,
}) {
  return CategoryRow(
    id: category.id,
    name: category.name,
    nameKey: categoryKey(category.name),
    color: category.color.code,
    position: position,
    createdAt: createdAt,
    updatedAt: createdAt,
  );
}

/// The columns that change in a saved [category], and when it changed.
///
/// The place in the list is left out: an update does not touch it.
Insertable<CategoryRow> changedCategoryRow(
  Category category, {
  required DateTime updatedAt,
}) {
  return CategoriesTableCompanion(
    name: Value(category.name),
    nameKey: Value(categoryKey(category.name)),
    color: Value(category.color.code),
    updatedAt: Value(updatedAt),
  );
}
