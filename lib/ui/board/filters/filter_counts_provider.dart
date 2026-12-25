import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:terminasks/domain/board/filter_counts.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';

/// How many tasks of the open day each option of a facet would bring, by the
/// code of the option.
///
/// An option that would bring none is not in the map, which is empty while the
/// tasks or the categories load and when their reading fails.
final filterCountsProvider = Provider.family<Map<String, int>, FilterFacet>((
  ref,
  facet,
) {
  final tasks = ref.watch(dayTasksProvider);
  final categories = ref.watch(categoriesProvider);
  final filter = ref.watch(boardFilterProvider);
  return switch ((tasks, categories)) {
    (AsyncData(value: final tasks), AsyncData(value: final categories)) =>
      filterCounts(
        tasks,
        filter,
        facet,
        categoryIds: {for (final category in categories) category.id},
      ),
    _ => const {},
  };
});
