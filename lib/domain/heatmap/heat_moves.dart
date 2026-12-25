import 'dart:math';

import 'package:terminasks/domain/calendar/day.dart';

// The years that the heatmap shows: the weeks around them still have days.
const int _firstYear = 1;
const int _lastYear = 9998;

bool _isShown(int year) => year >= _firstYear && year <= _lastYear;

/// The day of [year] with the month and the number of [day], or the last day of
/// that month when it is shorter, as 28/02 for 29/02. Null when [year] is out
/// of 1 to 9998.
Day? sameDayInYear(Day day, {required int year}) {
  if (!_isShown(year)) {
    return null;
  }
  final monthEnd = Day(year, day.month, 1).monthEnd;
  return Day(year, day.month, min(day.dayOfMonth, monthEnd.dayOfMonth));
}

/// The day that is [columns] weeks and [rows] days away from [day] on the grid.
///
/// Null when a move only down or up would leave the year, or when any move
/// would leave the years 1 to 9998.
Day? heatMove(Day day, {int columns = 0, int rows = 0}) {
  final moved = day.addDays(columns * DateTime.daysPerWeek + rows);
  final leavesYear = columns == 0 && moved.year != day.year;
  return leavesYear || !_isShown(moved.year) ? null : moved;
}
