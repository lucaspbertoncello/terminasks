import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/heatmap/heat_year.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cell.dart';

/// A month in the grid: its first day, the column where it starts and whether
/// the open day is in it.
typedef HeatmapMonthPlace = ({Day first, int column, bool isOpen});

/// The cells from [first] to [last], by their places in the year, from 0.
typedef HeatmapStretch = ({int first, int last});

/// The year of a heatmap read once, day by day, so that drawing it asks
/// nothing of the calendar.
final class HeatmapCells {
  /// Reads the year of [heatmap].
  factory HeatmapCells.of(Heatmap heatmap) {
    final Heatmap(:year, :openDay) = heatmap;
    final all = _read(heatmap);
    return HeatmapCells._(
      year: year,
      unit: heatmap.choice.unit,
      all: all,
      open: all.singleWhere((cell) => cell.isOpen),
      today: all.where((cell) => cell.isToday).firstOrNull,
      months: List.unmodifiable([
        for (final (:first, :column, span: _) in year.months)
          (first: first, column: column, isOpen: first.month == openDay.month),
      ]),
    );
  }

  const HeatmapCells._({
    required this.year,
    required this.unit,
    required this.all,
    required this.open,
    required this.today,
    required this.months,
  });

  /// The grid that the cells are in.
  final HeatYear year;

  /// What one click chooses.
  final HeatUnit unit;

  /// One cell for each day, from the 1st of January on.
  final List<HeatmapCell> all;

  /// The cell of the open day.
  final HeatmapCell open;

  /// The cell of today, or null in another year.
  final HeatmapCell? today;

  /// The twelve months.
  final List<HeatmapMonthPlace> months;

  /// The cell of [day], a day of this year.
  HeatmapCell cellOf(Day day) => all[placeOf(day)];

  /// The cells that a click on [day] would choose, or null with the whole year,
  /// which leaves none out. Only the ones of this year count.
  HeatmapStretch? stretchOf(Day day) {
    if (unit == HeatUnit.year) {
      return null;
    }
    final (:first, :last) = unit.stretchOf(day);
    return (
      first: first.year < year.year ? 0 : placeOf(first),
      last: last.year > year.year ? all.length - 1 : placeOf(last),
    );
  }

  /// The place of [day], a day of this year, among [all].
  int placeOf(Day day) => all.first.day.daysUntil(day);
}

// Column by column, as the days go by.
List<HeatmapCell> _read(Heatmap heatmap) {
  final year = heatmap.year;
  final columns = year.columns;
  return List.unmodifiable([
    for (var column = 0; column < columns; column++)
      for (var row = 0; row < DateTime.daysPerWeek; row++)
        if (year.dayAt(column, row) case final day?)
          HeatmapCell(heatmap, day, column: column, row: row),
  ]);
}
