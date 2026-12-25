import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_heatmap_map.dart';

final TerminalColors _colors = clayPalette(Tone.dark);

/// The two pixels at each side of [cell], in its middle: the outer one and the
/// one inside it.
List<(Color, Color)> _edges(ScreenPixels photo, PhysicalCell cell) {
  final (:left, :top, :right, :bottom) = cell;
  final (x, y) = ((left + right) ~/ 2, (top + bottom) ~/ 2);
  return [
    (photo.at(left, y), photo.at(left + 1, y)),
    (photo.at(right - 1, y), photo.at(right - 2, y)),
    (photo.at(x, top), photo.at(x, top + 1)),
    (photo.at(x, bottom - 1), photo.at(x, bottom - 2)),
  ];
}

Color _halfOver(Color ground, Color color) {
  return Color.alphaBlend(color.withValues(alpha: 0.5), ground);
}

void main() {
  for (final pixelRatio in [1.0, 1.25]) {
    testWidgets('the outline of what has not come is one pixel at '
        '$pixelRatio, at half outside the stretch', (tester) async {
      await pumpHeatmapMap(
        tester,
        measuredHeatmap(openDay: Day(2027, 2, 10)),
        width: 1246,
        pixelRatio: pixelRatio,
      );
      final photo = await capturePixels(tester);

      for (final (day, line) in [
        (Day(2027, 2, 24), _colors.line),
        (Day(2027, 6, 16), _halfOver(_colors.bg, _colors.line)),
      ]) {
        final cell = physicalCellOf(tester, day, pixelRatio: pixelRatio);
        for (final (outer, inner) in _edges(photo, cell)) {
          expect(isCloseColor(outer, line, 1), isTrue, reason: '$day');
          expect(inner, _colors.bg, reason: '$day');
        }
      }
    });

    testWidgets('two cells never touch at $pixelRatio', (tester) async {
      await pumpHeatmapMap(
        tester,
        measuredHeatmap(
          openDay: Day(2025, 7, 16),
          choice: const HeatChoice(unit: HeatUnit.year),
        ),
        width: 1246,
        pixelRatio: pixelRatio,
      );
      final photo = await capturePixels(tester);
      final grid = shownCells(tester).geometry.grid;

      // The 1st of January of 2025 is a Wednesday, and so is the last day.
      final wednesday = physicalCellOf(
        tester,
        Day(2025, 7, 16),
        pixelRatio: pixelRatio,
      );
      final row = [
        for (
          var x = (grid.left * pixelRatio).round();
          x <= (grid.right * pixelRatio).round();
          x++
        )
          photo.at(x, (wednesday.top + wednesday.bottom) ~/ 2),
      ];
      final column = photo
          .column((wednesday.left + wednesday.right) ~/ 2)
          .sublist(
            (grid.top * pixelRatio).round(),
            (grid.bottom * pixelRatio).round() + 1,
          );
      expect(_stretchesIn(row), 53);
      expect(_stretchesIn(column), 7);
    });
  }

  testWidgets('the open day has no outline before it comes', (tester) async {
    final day = Day(2027, 2, 10);
    await pumpHeatmapMap(tester, measuredHeatmap(openDay: day));
    final photo = await capturePixels(tester);

    final cell = physicalCellOf(tester, day);
    // Between its brackets.
    expect(photo.at(cell.left - 5, cell.top), _colors.fg);
    for (final (outer, inner) in _edges(photo, cell)) {
      expect(outer, _colors.bg);
      expect(inner, _colors.bg);
    }
  });

  // As in the photos of today's app: from the left of the cell to the right.
  for (final (width, start, end) in [
    (1886.0, 4, 16),
    (1246.0, 3, 15),
    (946.0, 3, 11),
  ]) {
    testWidgets('today has its mark at the foot in $width px', (tester) async {
      await pumpHeatmapMap(tester, measuredHeatmap(), width: width);
      final photo = await capturePixels(tester);
      final cell = physicalCellOf(tester, measuredToday);

      for (var y = cell.top + 5; y < cell.bottom; y++) {
        final isAtFoot = y >= cell.bottom - 4 && y < cell.bottom - 2;
        // Away from the corners.
        for (var x = cell.left + 2; x < cell.right - 2; x++) {
          final isUnder = x >= cell.left + start && x < cell.left + end;
          expect(
            photo.at(x, y) == _colors.fg,
            isAtFoot && isUnder,
            reason: '(${x - cell.left}, ${y - cell.top})',
          );
        }
      }
    });
  }

  testWidgets('outside the stretch, today and its mark are at half over the '
      'ground of the window', (tester) async {
    final heatmap = measuredHeatmap(openDay: Day(2026, 5, 13));
    await pumpHeatmapMap(tester, heatmap);
    final photo = await capturePixels(tester);
    final cell = physicalCellOf(tester, measuredToday);
    final level = shownCells(tester).levels[heatmap.levelOf(measuredToday)];

    final x = (cell.left + cell.right) ~/ 2;
    for (final (y, color) in [
      (cell.top + 5, level),
      (cell.bottom - 3, _colors.fg),
    ]) {
      expect(
        isCloseColor(photo.at(x, y), _halfOver(_colors.bg, color), 1),
        isTrue,
      );
    }
  });

  // The radius is 16% of the cell and 1 px more: 4.2 and 3.13 px.
  for (final (width, firstWhole) in [(1886.0, 4), (946.0, 3)]) {
    testWidgets('the corners grow with the cell, in $width px', (tester) async {
      final heatmap = measuredHeatmap();
      await pumpHeatmapMap(tester, heatmap, width: width);
      final photo = await capturePixels(tester);
      final cell = physicalCellOf(tester, measuredToday);
      final ground = shownCells(tester).levels[heatmap.levelOf(measuredToday)];

      bool isWhole(int x) {
        return isCloseColor(photo.at(cell.left + x, cell.top), ground, 3);
      }

      expect(isWhole(firstWhole), isTrue);
      expect(isWhole(firstWhole - 1), isFalse);
    });
  }
}

/// How many stretches of [pixels] are not of the ground of the window.
int _stretchesIn(List<Color> pixels) {
  var count = 0;
  var wasGround = true;
  for (final pixel in pixels) {
    final isGround = pixel == _colors.bg;
    if (wasGround && !isGround) {
      count++;
    }
    wasGround = isGround;
  }
  return count;
}
