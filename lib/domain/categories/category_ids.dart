import 'package:terminasks/domain/categories/category.dart';

/// The ids of [categories], to tell a task of one of them from a task whose
/// category is gone.
Set<String> categoryIds(List<Category> categories) {
  return {for (final category in categories) category.id};
}
