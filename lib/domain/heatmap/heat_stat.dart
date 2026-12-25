import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/calendar/day_text.dart';
import 'package:terminasks/domain/heatmap/heat_streaks.dart';
import 'package:terminasks/domain/heatmap/heat_summary.dart';
import 'package:terminasks/domain/heatmap/heat_text.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';

/// One number of the summary: its name, its value and the small text beside it,
/// or null when it has none.
typedef HeatStat = ({String name, String value, String? note});

/// The numbers of [summary] and of [streaks], from four to six: a selection by
/// day has neither the active days nor the best one, and a stretch with nothing
/// done has no best day.
List<HeatStat> heatStats(
  HeatSummary summary,
  HeatStreaks streaks, {
  required HeatUnit unit,
}) {
  final isOneDay = unit == HeatUnit.day;
  final best = summary.best;
  final current = streaks.current;
  return List.unmodifiable(<HeatStat>[
    (name: 'feitas', value: '${summary.done}', note: 'de ${summary.total}'),
    (name: 'conclusão', value: '${summary.percent}%', note: null),
    (name: 'horas', value: heatTimeText(summary.minutes), note: null),
    if (!isOneDay)
      (
        name: 'dias ativos',
        value: '${summary.activeDays}',
        note: 'de ${summary.days}',
      ),
    if (!isOneDay && best != null)
      (
        name: 'melhor dia',
        value: _bestDayText(best.day),
        note: heatDoneText(best.done),
      ),
    (
      name: 'sequência',
      value: current == 1 ? '1 dia' : '$current dias',
      note: 'maior do ano: ${streaks.longest}',
    ),
  ]);
}

// As `sex 11/12`.
String _bestDayText(Day day) {
  return '${weekdayShort(day.weekday)} ${dayMonthDigits(day)}';
}
