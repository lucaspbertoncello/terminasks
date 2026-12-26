import 'dart:ui';

import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';

import '../oracle/oracle_categories.dart';
import '../oracle/oracle_file.dart';
import '../oracle/oracle_heat_tasks.dart';
import '../oracle/oracle_heatmap.dart';
import 'today_look.dart';

/// One state of `heatmap_look.json`: what was measured, and the map that
/// today's app was showing, rolled down by [scroll] pixels below the grid.
typedef HeatmapState = ({
  TodayLook look,
  Size window,
  Heatmap heatmap,
  List<Category> categories,
  double scroll,
});

const String _file = 'heatmap_look.json';

/// The names of all the states that were measured.
List<String> heatmapStateNames() {
  final file = readOracleFile(_file) as Map<String, Object?>;
  return (file['states'] as Map<String, Object?>).keys.toList();
}

/// Reads the state [name], such as `heatmap` or `heatmapDay`.
///
/// Throws an [ArgumentError] when it was not measured.
HeatmapState heatmapState(String name) {
  final look = TodayLook.read(name, file: _file);
  final file = readOracleFile(_file) as Map<String, Object?>;
  final states = file['states'] as Map<String, Object?>;
  final state = states[name] as Map<String, Object?>;
  final data = state['data'];
  final categories = oracleCategories(
    file[data == 'longNames' ? 'longNames' : 'categories'],
  );
  return (
    look: look,
    window: look.window,
    heatmap: Heatmap.of(
      data == 'empty' ? const [] : oracleHeatTasks(),
      categories: categories,
      choice: oracleHeatChoice(state),
      openDay: oracleDay(state['openDay']),
      today: Day.of(DateTime.parse(file['now'] as String)),
    ),
    categories: categories,
    scroll: (state['scroll'] as num).toDouble(),
  );
}
