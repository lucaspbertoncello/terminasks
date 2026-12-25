import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';

/// The days of a month, and how many cells of its grid come before the first
/// one. The weeks of the grid start on Monday.
typedef MonthDays = ({int blanks, List<Day> days});

/// The month of [day], as a grid shows it.
MonthDays monthDays(Day day) {
  final first = day.monthStart;
  return (
    blanks: first.weekday - DateTime.monday,
    days: [
      for (var index = 0; index < day.monthEnd.dayOfMonth; index++)
        first.addDays(index),
    ],
  );
}

/// The month of [day] and its year, as `dezembro de 2026`.
String monthTitle(Day day) => '${monthLong(day.month)} de ${day.year}';
