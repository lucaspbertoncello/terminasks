import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';

import '../../../support/heatmap/measured_heatmap.dart';

void main() {
  final heatmap = measuredHeatmap(
    openDay: Day(2026, 5, 13),
    choice: const HeatChoice(unit: HeatUnit.week),
  );
  final cells = HeatmapCells.of(heatmap);

  test('there is one cell for each day of the year, in its order', () {
    expect(cells.all, hasLength(365));
    for (final (index, cell) in cells.all.indexed) {
      expect(cell.day, Day(2026, 1, 1).addDays(index));
      expect((
        column: cell.column,
        row: cell.row,
      ), heatmap.year.placeOf(cell.day));
    }
  });

  test('each cell knows what the heatmap says of its day', () {
    for (final cell in cells.all) {
      final day = cell.day;
      expect(cell.level, heatmap.levelOf(day), reason: '$day');
      expect(cell.isFuture, heatmap.isFuture(day), reason: '$day');
      expect(cell.isInStretch, heatmap.isInStretch(day), reason: '$day');
      expect(cell.text, heatmap.textOf(day), reason: '$day');
    }
  });

  test('one cell is today, and one is open', () {
    expect(cells.all.where((cell) => cell.isToday).single.day, measuredToday);
    expect(cells.all.where((cell) => cell.isOpen).single, same(cells.open));
    expect(cells.open.day, Day(2026, 5, 13));
  });

  test('another year has no today', () {
    final before = HeatmapCells.of(measuredHeatmap(openDay: Day(2025, 3, 1)));

    expect(before.all.where((cell) => cell.isToday), isEmpty);
    expect(before.open.day, Day(2025, 3, 1));
  });

  test('the months start where the year says, and the one of the open day is '
      'open', () {
    expect(cells.months, [
      for (final (:first, :column, span: _) in heatmap.year.months)
        (first: first, column: column, isOpen: first.month == DateTime.may),
    ]);
  });

  test('a day finds its cell', () {
    for (final cell in cells.all) {
      expect(cells.cellOf(cell.day), same(cell));
    }
  });

  group('a day finds the cells that a click on it would choose', () {
    HeatmapStretch? stretchOf(Day day, HeatUnit unit) {
      return HeatmapCells.of(
        measuredHeatmap(
          openDay: day,
          choice: HeatChoice(unit: unit),
        ),
      ).stretchOf(day);
    }

    final day = Day(2026, 5, 13);
    test('itself, its week or its month, and none with the whole year', () {
      expect(stretchOf(day, HeatUnit.day), (first: 132, last: 132));
      expect(stretchOf(day, HeatUnit.week), (first: 130, last: 136));
      expect(stretchOf(day, HeatUnit.month), (first: 120, last: 150));
      expect(stretchOf(day, HeatUnit.year), isNull);
    });

    test('only the ones of the year, in the weeks at its ends', () {
      expect(stretchOf(Day(2026, 1, 2), HeatUnit.week), (first: 0, last: 3));
      expect(stretchOf(Day(2026, 12, 28), HeatUnit.week), (
        first: 361,
        last: 364,
      ));
    });
  });
}
