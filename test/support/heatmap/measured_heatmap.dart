import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';

import '../oracle/measured_moment.dart';
import '../oracle/oracle_categories.dart';
import '../oracle/oracle_heat_tasks.dart';
import '../oracle/oracle_heatmap.dart';

/// The day on which the heatmap was measured.
final Day measuredToday = Day.of(measuredMoment);

/// The map of the measured tasks, with [openDay] open.
Heatmap measuredHeatmap({
  Day? openDay,
  Day? today,
  HeatChoice choice = const HeatChoice(),
}) {
  return Heatmap.of(
    oracleHeatTasks(),
    categories: oracleCategories(oracleHeatValue('categories')),
    choice: choice,
    openDay: openDay ?? measuredToday,
    today: today ?? measuredToday,
  );
}
