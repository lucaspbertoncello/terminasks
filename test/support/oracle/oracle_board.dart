import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/day_shift.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task.dart';

import 'oracle_categories.dart';
import 'oracle_file.dart';
import 'oracle_tasks.dart';

/// The shifts by the name that today's app gives them.
const Map<String, DayShift> oracleShifts = {
  'manha': DayShift.morning,
  'tarde': DayShift.afternoon,
  'noite': DayShift.evening,
  'livre': DayShift.any,
};

/// The list of each facet in a filter of today's app.
const Map<FilterFacet, String> oracleFacetNames = {
  FilterFacet.category: 'categories',
  FilterFacet.priority: 'priorities',
  FilterFacet.shift: 'shifts',
  FilterFacet.status: 'statuses',
};

/// The entries of the list [name] of the board cases.
List<Map<String, Object?>> oracleBoardCases(String name) {
  return oracleEntries(_boardRules()[name]);
}

/// The tasks that the board cases are about, in the order of the file.
List<Task> oracleBoardTasks() {
  return oracleBoardCases('tasks').map(oracleTask).toList();
}

/// The ids of the categories that the board cases know.
Set<String> oracleBoardCategoryIds() {
  final categories = oracleCategories(_boardRules()['categories']);
  return {for (final category in categories) category.id};
}

/// The code of this app for the option [value] of [facet] in today's app.
String oracleFacetCode(FilterFacet facet, Object? value) {
  final code = '$value';
  return facet == FilterFacet.shift ? oracleShifts[code]?.code ?? code : code;
}

/// The filter written in [json], an object of an oracle file.
BoardFilter oracleBoardFilter(Object? json) {
  final fields = json as Map<String, Object?>;
  var filter = BoardFilter.empty.withText(fields['text'] as String);
  for (final MapEntry(key: facet, value: name) in oracleFacetNames.entries) {
    for (final value in fields[name] as List<Object?>) {
      filter = filter.toggled(facet, oracleFacetCode(facet, value));
    }
  }
  return filter;
}

Map<String, Object?> _boardRules() {
  return readOracleFile('board_rules.json') as Map<String, Object?>;
}
