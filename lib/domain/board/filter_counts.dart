import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// How many of [tasks] each option of [facet] would bring, with the other
/// facets and the text of [filter] as they are.
///
/// An option that would bring none is not in the map.
Map<String, int> filterCounts(
  Iterable<Task> tasks,
  BoardFilter filter,
  FilterFacet facet, {
  required Set<String> categoryIds,
}) {
  final others = filter.cleared(facet);
  final counts = <String, int>{};
  for (final task in tasks) {
    if (!others.matches(task, categoryIds: categoryIds)) {
      continue;
    }
    final code = facetCode(facet, task, categoryIds: categoryIds);
    counts[code] = (counts[code] ?? 0) + 1;
  }
  return counts;
}
