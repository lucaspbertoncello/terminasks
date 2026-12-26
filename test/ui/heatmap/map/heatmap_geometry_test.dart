import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_year.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/oracle/layout_expectations.dart';

const List<double> _widths = [1886, 1502, 1246, 1086, 946];

HeatmapGeometry _geometry(
  double width, {
  int year = 2026,
  double pixelRatio = 1,
}) {
  return HeatmapGeometry.of(
    HeatYear(year),
    width: width,
    metrics: TerminalMetrics(
      pixelRatio: pixelRatio,
      typography: TerminalTypography(font: AppFont.geist),
    ),
  );
}

List<Day> _daysOf(int year) {
  final HeatYear(:first, :last) = HeatYear(year);
  return [
    for (var count = 0; count <= first.daysUntil(last); count++)
      first.addDays(count),
  ];
}

void main() {
  // From the plan: the measures of today's app, before the whole pixels.
  for (final (width, cell, grid, height) in [
    (1886.0, 20.0, const Rect.fromLTWH(357, 40, 1216, 158), 215.0),
    (1502.0, 20.0, const Rect.fromLTWH(165, 40, 1216, 158), 215.0),
    (1246.0, 18.96875, const Rect.fromLTWH(64.33, 40, 1161.34, 150.78), 208.0),
    (1086.0, 15.953125, const Rect.fromLTWH(64.23, 40, 1001.52, 129.67), 187.0),
    (946.0, 13.3125, const Rect.fromLTWH(64.22, 40, 861.56, 111.19), 168.0),
  ]) {
    test('2026 is as large as today in $width px', () {
      final geometry = _geometry(width);

      expect(geometry.cell, cell);
      expect(
        geometry.grid,
        Rect.fromLTRB(
          grid.left.roundToDouble(),
          grid.top.roundToDouble(),
          grid.right.roundToDouble(),
          grid.bottom.roundToDouble(),
        ),
      );
      expect(geometry.height, height);
    });

    test('each cell of $width px is rounded from its exact place', () {
      final geometry = _geometry(width);
      for (final (column, row) in [(0, 0), (1, 3), (26, 5), (52, 6)]) {
        final left = grid.left + column * (cell + 3);
        final top = grid.top + row * (cell + 3);
        final place = geometry.cellAt(column, row);

        // The table has two decimal places.
        for (final (side, exact) in [
          (place.left, left),
          (place.top, top),
          (place.right, left + cell),
          (place.bottom, top + cell),
        ]) {
          expect(side, side.roundToDouble());
          expect(side, moreOrLessEquals(exact, epsilon: 0.51));
        }
        expect(geometry.columnLeft(column), place.left);
        expect(geometry.rowTop(row), place.top);
      }
    });
  }

  test('a cell goes from 11 px to 20', () {
    expect(_geometry(700).cell, 11);
    expect(_geometry(3000).cell, 20);
  });

  test('the middle of each cell is its day', () {
    final days = _daysOf(2026);
    for (final width in _widths) {
      final geometry = _geometry(width);
      for (final day in days) {
        final cell = geometry.cellOf(day);
        expect(geometry.dayAt(cell.center), day, reason: '$width');
        expect(geometry.dayAt(cell.topLeft), day, reason: '$width');
        expect(
          geometry.dayAt(cell.bottomRight - const Offset(0.1, 0.1)),
          day,
          reason: '$width',
        );
      }
    }
  });

  test('between two cells there is no day', () {
    for (final width in _widths) {
      final geometry = _geometry(width);
      final Rect(:right, :bottom, :center) = geometry.cellOf(Day(2026, 5, 13));

      expect(geometry.dayAt(Offset(right, center.dy)), isNull);
      expect(geometry.dayAt(Offset(right + 1.9, center.dy)), isNull);
      expect(geometry.dayAt(Offset(center.dx, bottom)), isNull);
      expect(geometry.dayAt(Offset(center.dx, bottom + 1.9)), isNull);
    }
  });

  test('outside the year there is no day', () {
    final geometry = _geometry(1886);
    // The 1st of January is a Thursday, and so is the 31st of December.
    final first = geometry.cellOf(Day(2026, 1, 1));
    final last = geometry.cellOf(Day(2026, 12, 31));
    const row = Offset(0, 23);

    expect(geometry.dayAt(first.center - row), isNull);
    expect(geometry.dayAt(last.center + row), isNull);
    // Past the four sides of the grid.
    expect(geometry.dayAt(first.center - const Offset(23, 0)), isNull);
    expect(geometry.dayAt(last.center + const Offset(23, 0)), isNull);
    expect(geometry.dayAt(first.center - row * 4), isNull);
    expect(geometry.dayAt(first.center + row * 4), isNull);
  });

  test('at 1.25 every side is on a whole pixel, and no gap closes', () {
    final days = _daysOf(2026);
    for (final width in _widths) {
      final geometry = _geometry(width, pixelRatio: 1.25);
      final cells = days.map(geometry.cellOf).toList();

      expectWholePixels([geometry.grid, ...cells], 1.25);
      expect(
        geometry.height * 1.25,
        moreOrLessEquals((geometry.height * 1.25).roundToDouble()),
      );
      for (var column = 1; column < 53; column++) {
        final before = geometry.cellAt(column - 1, 0).right;
        // Three physical pixels, less than the 3.75 of the gap by a rounding.
        expect(geometry.columnLeft(column) - before, greaterThan(2.3));
      }
      for (var row = 1; row < 7; row++) {
        final before = geometry.cellAt(0, row - 1).bottom;
        expect(geometry.rowTop(row) - before, greaterThan(2.3));
      }
    }
  });

  test('a year of 54 columns fits', () {
    for (final width in [946.0, 1886.0]) {
      final geometry = _geometry(width, year: 2040);
      final last = geometry.cellOf(Day(2040, 12, 31));

      expect(last.left, geometry.columnLeft(53));
      expect(last.right, geometry.grid.right);
      expect(last.right, lessThanOrEqualTo(width - 20));
      expect(geometry.dayAt(last.center), Day(2040, 12, 31));
      expect(
        geometry.grid.left - 44 - 20,
        moreOrLessEquals(width - 20 - geometry.grid.right, epsilon: 1),
      );
    }
  });
}
