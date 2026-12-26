import 'dart:math';

import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/board/filter_options.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';

/// One count of the summary: its name, the color of its category, or null when
/// it is not of one, and the bar against the largest count of its list.
typedef HeatRow = ({
  String name,
  CategoryColor? color,
  int count,
  int sixteenths,
});

typedef _Counted = ({String name, CategoryColor? color, int count});

/// The steps of a full bar.
const int heatBarSteps = 16;

/// One row for each category with something in [doneByCategory], the largest
/// first. A tie goes in the order of [categories], with no category last.
List<HeatRow> heatCategoryRows(
  Map<String, int> doneByCategory,
  List<Category> categories,
) {
  final colors = {
    for (final category in categories) category.id: category.color,
  };
  final counted = <_Counted>[
    for (final option in filterOptions(FilterFacet.category, categories))
      if (doneByCategory[option.code] case final count?)
        (name: option.name, color: colors[option.code], count: count),
  ];
  // A sort does not keep a tie in order: the place in the options does.
  final sorted = counted.indexed.toList()
    ..sort((a, b) {
      final byCount = b.$2.count.compareTo(a.$2.count);
      return byCount != 0 ? byCount : a.$1.compareTo(b.$1);
    });
  return _withBars([for (final (_, row) in sorted) row]);
}

/// The seven rows of the days of the week, from [doneByWeekday], Monday first.
List<HeatRow> heatWeekdayRows(List<int> doneByWeekday) {
  return _withBars([
    for (final (index, count) in doneByWeekday.indexed)
      (name: _weekdayName(DateTime.monday + index), color: null, count: count),
  ]);
}

// As `segunda` and `sábado`.
String _weekdayName(int weekday) {
  return weekdayLong(weekday).replaceFirst('-feira', '');
}

List<HeatRow> _withBars(List<_Counted> rows) {
  final largest = rows.fold(0, (most, row) => max(most, row.count));
  return List.unmodifiable([
    for (final (:name, :color, :count) in rows)
      (
        name: name,
        color: color,
        count: count,
        sixteenths: largest == 0 ? 0 : (count / largest * heatBarSteps).round(),
      ),
  ]);
}
