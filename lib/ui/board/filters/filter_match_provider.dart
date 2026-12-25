import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/categories/category_ids.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';

/// Tells whether a task passes the filter, with the categories there are.
final Provider<bool Function(Task task)> filterMatchProvider = Provider((ref) {
  final filter = ref.watch(boardFilterProvider);
  final ids = categoryIds(ref.watch(categoriesProvider).value ?? const []);
  return (task) => filter.matches(task, categoryIds: ids);
});
