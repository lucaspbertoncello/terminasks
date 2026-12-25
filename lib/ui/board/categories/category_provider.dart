import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';

/// The category with an id, as the one of a task, or null when there is none or
/// they did not come yet.
final categoryProvider = Provider.autoDispose.family<Category?, String?>((
  ref,
  id,
) {
  return ref
      .watch(categoriesProvider)
      .value
      ?.where((category) => category.id == id)
      .firstOrNull;
});
