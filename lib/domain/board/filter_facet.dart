import 'package:terminasks/domain/board/day_shift.dart';
import 'package:terminasks/domain/tasks/task.dart';

/// What the board may be filtered by.
enum FilterFacet {
  /// The category.
  category(code: 'category', label: 'categoria', allLabel: 'todas'),

  /// The priority.
  priority(code: 'priority', label: 'prioridade', allLabel: 'todas'),

  /// The part of the day.
  shift(code: 'shift', label: 'turno', allLabel: 'todos'),

  /// The column.
  status(code: 'status', label: 'status', allLabel: 'todos');

  const FilterFacet({
    required this.code,
    required this.label,
    required this.allLabel,
  });

  /// What is saved for this facet.
  final String code;

  /// The name of this facet on screen.
  final String label;

  /// What the screen tells when no option of the facet is chosen.
  final String allLabel;
}

/// The option of the categories for a task with none.
const String noCategoryCode = 'none';

/// The code of the option of [facet] that [task] falls in.
///
/// A category that is not among [categoryIds] counts as none.
String facetCode(
  FilterFacet facet,
  Task task, {
  required Set<String> categoryIds,
}) {
  final categoryId = task.categoryId;
  return switch (facet) {
    FilterFacet.category =>
      categoryId != null && categoryIds.contains(categoryId)
          ? categoryId
          : noCategoryCode,
    FilterFacet.priority => '${task.priority.level}',
    FilterFacet.shift => shiftOf(task).code,
    FilterFacet.status => task.status.code,
  };
}
