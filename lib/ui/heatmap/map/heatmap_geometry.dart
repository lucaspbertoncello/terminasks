import 'dart:math';
import 'dart:ui';

import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_year.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

/// Where each day of a year goes in the width the map got, with every side on
/// a whole pixel.
///
/// The places are added up as they are, and only each side of a box is rounded:
/// a rounded cell, 53 times over, would end up to 16 px away.
final class HeatmapGeometry {
  /// Measures the map of [year] in [width], from its top left corner.
  factory HeatmapGeometry.of(
    HeatYear year, {
    required double width,
    required TerminalMetrics metrics,
  }) {
    final columns = year.columns;
    final gaps = (columns - 1) * _gap;
    final room = width - _side * 2 - _weekdaysWidth - gaps;
    final cell = max(_smallest, min(_largest, _asChrome(room / columns)));
    final whole = _weekdaysWidth + columns * cell + gaps;
    return HeatmapGeometry._(
      year,
      metrics,
      columns: columns,
      cell: cell,
      left: (width - whole) / 2 + _weekdaysWidth,
    );
  }

  const HeatmapGeometry._(
    this._year,
    this._metrics, {
    required this._columns,
    required this.cell,
    required this._left,
  });

  /// The height of the name of a month, before the whole pixels.
  static const double monthHeight = 22;

  // Around what is in the map.
  static const double _top = 14;
  static const double _side = 20;
  static const double _bottom = 16;

  // Between the months and the grid, and between two cells.
  static const double _underMonths = 4;
  static const double _gap = 3;

  static const double _weekdaysWidth = 44;
  static const double _smallest = 11;
  static const double _largest = 20;
  static const double _gridTop = _top + monthHeight + _underMonths;

  // The mark of today: its share of the width of the cell, its thickness and
  // what is left under it.
  static const double _markShare = 0.62;
  static const double _markHeight = 2;
  static const double _underMark = 2;

  final HeatYear _year;
  final TerminalMetrics _metrics;
  final int _columns;

  // Where the first column starts, before the whole pixels.
  final double _left;

  /// The side of a cell, from 11 to 20, before the whole pixels.
  final double cell;

  /// The height of the whole map, with the line at its foot.
  double get height {
    return _metrics.snap(_exactTop(DateTime.daysPerWeek - 1) + cell + _bottom) +
        _metrics.hairline;
  }

  /// The box of all the cells.
  Rect get grid {
    return cellAt(
      0,
      0,
    ).expandToInclude(cellAt(_columns - 1, DateTime.daysPerWeek - 1));
  }

  /// Where the names of the months start.
  double get monthsTop => _metrics.snap(_top);

  /// The left side of [column], counted from 0.
  double columnLeft(int column) => _metrics.snap(_exactLeft(column));

  /// The top of [row], from 0, Monday.
  double rowTop(int row) => _metrics.snap(_exactTop(row));

  /// The cell of [column] and [row], which may be of no day.
  Rect cellAt(int column, int row) {
    return Rect.fromLTRB(
      columnLeft(column),
      rowTop(row),
      _metrics.snap(_exactLeft(column) + cell),
      _metrics.snap(_exactTop(row) + cell),
    );
  }

  /// The cell of [day], a day of the year of the map.
  Rect cellOf(Day day) {
    final (:column, :row) = _year.placeOf(day);
    return cellAt(column, row);
  }

  /// The mark of today at the foot of the cell of [column] and [row].
  Rect todayMarkAt(int column, int row) {
    final width = cell * _markShare;
    final left = _exactLeft(column) + (cell - width) / 2;
    final bottom = cellAt(column, row).bottom - _metrics.snap(_underMark);
    return Rect.fromLTRB(
      _metrics.snap(left),
      bottom - _metrics.snap(_markHeight),
      _metrics.snap(left + width),
      bottom,
    );
  }

  /// The place of the name of the weekday of [row], as high as its cells.
  Rect weekdayAt(int row) {
    final Rect(:left, :top, :bottom) = cellAt(0, row);
    return Rect.fromLTRB(
      _metrics.snap(_left - _weekdaysWidth),
      top,
      left,
      bottom,
    );
  }

  /// Where the line of small text in the middle of [row] starts. It may be
  /// higher than the row.
  double weekdayLineTop(int row) {
    return _metrics.snap(
      _exactTop(row) + (cell - TerminalTypography.smallLine) / 2,
    );
  }

  /// The day under [inMap], or null between two cells and outside the year.
  Day? dayAt(Offset inMap) {
    if (!grid.contains(inMap)) {
      return null;
    }
    final column = _stepAt(inMap.dx - _exactLeft(0));
    final row = _stepAt(inMap.dy - _exactTop(0));
    return cellAt(column, row).contains(inMap)
        ? _year.dayAt(column, row)
        : null;
  }

  /// The column or the row whose cell may be [distance] away from the first
  /// one. Half of each gap counts, as a rounded cell goes a little into it.
  int _stepAt(double distance) => (distance + _gap / 2) ~/ (cell + _gap);

  double _exactLeft(int column) => _left + column * (cell + _gap);

  double _exactTop(int row) => _gridTop + row * (cell + _gap);
}

/// [length] as Chrome keeps it: rounded down to 1/64 of a pixel.
double _asChrome(double length) => (length * 64).floorToDouble() / 64;
