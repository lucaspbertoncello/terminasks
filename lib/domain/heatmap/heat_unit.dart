import 'package:terminasks/domain/calendar/day.dart';

/// The days from [first] to [last], both counting.
typedef DaySpanOfYear = ({Day first, Day last});

/// What one click on the heatmap chooses.
enum HeatUnit {
  /// One day.
  day(label: 'dia'),

  /// A week, from Monday to Sunday.
  week(label: 'semana'),

  /// A month.
  month(label: 'mês'),

  /// A year.
  year(label: 'ano');

  const HeatUnit({required this.label});

  /// The name of this unit on screen.
  final String label;

  /// What is saved for this unit.
  String get code => name;

  /// The days that this unit covers around [day].
  DaySpanOfYear stretchOf(Day day) => switch (this) {
    HeatUnit.day => (first: day, last: day),
    HeatUnit.week => (
      first: day.weekStart,
      last: day.weekStart.addDays(DateTime.daysPerWeek - 1),
    ),
    HeatUnit.month => (first: day.monthStart, last: day.monthEnd),
    HeatUnit.year => (
      first: Day(day.year, DateTime.january, 1),
      last: Day(day.year, DateTime.december, 31),
    ),
  };
}
