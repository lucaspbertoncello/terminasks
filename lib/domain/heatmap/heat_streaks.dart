import 'dart:math';

import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_day.dart';
import 'package:terminasks/domain/heatmap/heat_year.dart';

/// Runs of days in a row with something done: the one that is going on and the
/// longest one of a year.
typedef HeatStreaks = ({int current, int longest});

/// The runs of [year] as they are on [today].
///
/// The longest one goes no further than today. The current one reaches today,
/// or yesterday while nothing is done today, and is 0 outside the year of
/// today.
HeatStreaks heatStreaks(
  Map<Day, HeatDay> days, {
  required int year,
  required Day today,
}) {
  return (
    current: today.year == year ? _currentRun(days, today) : 0,
    longest: _longestRun(days, HeatYear(year), today),
  );
}

bool _hasDone(Map<Day, HeatDay> days, Day day) => (days[day]?.done ?? 0) > 0;

int _longestRun(Map<Day, HeatDay> days, HeatYear year, Day today) {
  final end = today.isBefore(year.last) ? today : year.last;
  var longest = 0;
  var run = 0;
  for (var day = year.first; !day.isAfter(end); day = day.addDays(1)) {
    run = _hasDone(days, day) ? run + 1 : 0;
    longest = max(longest, run);
  }
  return longest;
}

int _currentRun(Map<Day, HeatDay> days, Day today) {
  var day = _hasDone(days, today) ? today : today.addDays(-1);
  var run = 0;
  while (day.year == today.year && _hasDone(days, day)) {
    run++;
    day = day.addDays(-1);
  }
  return run;
}
