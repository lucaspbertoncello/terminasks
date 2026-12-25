import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/day_shift.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_name.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';

/// The most choices of a facet that the summary names one by one.
const int _mostNamed = 2;

/// An option of a facet: what is saved for it and how it is written.
typedef FilterOption = ({String code, String name});

/// The options of [facet], in the order of the list, with [categories] as the
/// categories there are.
List<FilterOption> filterOptions(FilterFacet facet, List<Category> categories) {
  return switch (facet) {
    FilterFacet.category => [
      for (final category in categories)
        (code: category.id, name: categoryTag(category.name)),
      (code: noCategoryCode, name: 'sem categoria'),
    ],
    FilterFacet.priority => [
      for (final priority in TaskPriority.values.reversed)
        (code: '${priority.level}', name: priority.tag),
    ],
    FilterFacet.shift => [
      for (final shift in DayShift.values)
        (code: shift.code, name: shift.label),
    ],
    FilterFacet.status => [
      for (final status in TaskStatus.values)
        (code: status.code, name: status.label),
    ],
  };
}

/// The names of what [filter] has chosen in [facet], in the order of the
/// options; a choice that is no longer an option has none.
List<String> chosenNames(
  FilterFacet facet,
  BoardFilter filter,
  List<Category> categories,
) {
  return [
    for (final option in filterOptions(facet, categories))
      if (filter.chosen(facet).contains(option.code)) option.name,
  ];
}

/// What [filter] has chosen in [facet], as `todas`, `+casa, +lazer` or
/// `3 escolhidas`.
String filterSummary(
  FilterFacet facet,
  BoardFilter filter,
  List<Category> categories,
) {
  final names = chosenNames(facet, filter, categories);
  if (names.isEmpty) {
    return facet.allLabel;
  }
  if (names.length <= _mostNamed) {
    return names.join(', ');
  }
  final counted = switch (facet) {
    FilterFacet.category || FilterFacet.priority => 'escolhidas',
    FilterFacet.shift || FilterFacet.status => 'escolhidos',
  };
  return '${names.length} $counted';
}
