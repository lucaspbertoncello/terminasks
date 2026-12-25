import 'package:terminasks/domain/calendar/day.dart';

/// A year in columns of weeks, Monday on top. It works for the years 1 to 9998.
final class HeatYear {
  /// Creates the grid of [year].
  const HeatYear(this.year);

  /// The year of the grid.
  final int year;

  /// The 1st of January.
  Day get first => Day(year, DateTime.january, 1);

  /// The 31st of December.
  Day get last => Day(year, DateTime.december, 31);

  /// How many weeks have a day of the year: 53 or 54.
  int get columns => placeOf(last).column + 1;

  // The cells of the first column that are before the year.
  int get _blanks => first.weekday - DateTime.monday;

  /// The day in the cell of [column] and [row], counted from 0, or null when
  /// the cell is empty.
  Day? dayAt(int column, int row) {
    final offset = column * DateTime.daysPerWeek + row - _blanks;
    final isInYear = offset >= 0 && offset <= first.daysUntil(last);
    return isInYear ? first.addDays(offset) : null;
  }

  /// The cell of [day], a day of this year.
  ({int column, int row}) placeOf(Day day) {
    final cell = _blanks + first.daysUntil(day);
    return (
      column: cell ~/ DateTime.daysPerWeek,
      row: cell % DateTime.daysPerWeek,
    );
  }

  /// The twelve months: the first day of each, the column where it is and how
  /// many columns go from there to the next month.
  List<({Day first, int column, int span})> get months {
    final starts = [
      for (var month = DateTime.january; month <= DateTime.december; month++)
        Day(year, month, 1),
    ];
    final edges = [for (final day in starts) placeOf(day).column, columns];
    return [
      for (final (index, day) in starts.indexed)
        (
          first: day,
          column: edges[index],
          span: edges[index + 1] - edges[index],
        ),
    ];
  }
}
