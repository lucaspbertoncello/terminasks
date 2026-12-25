import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells_painter.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_month.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_tints.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_heatmap_map.dart';

List<Color> _levels(Tone tone) {
  return TerminalTints(clayPalette(tone), tone).heatLevels;
}

/// The grounds in the middle of the change from the dark tone to the light one.
final List<Color> _halfway = [
  for (final (level, dark) in _levels(Tone.dark).indexed)
    ?Color.lerp(dark, _levels(Tone.light)[level], Curves.ease.transform(0.5)),
];

void main() {
  final heatmap = measuredHeatmap();

  final changes = {
    'another day': measuredHeatmap(openDay: Day(2026, 5, 13)),
    'another measure': measuredHeatmap(
      choice: const HeatChoice(measure: HeatMeasure.hours),
    ),
    'another unit': measuredHeatmap(
      choice: const HeatChoice(unit: HeatUnit.day),
    ),
    'another year': measuredHeatmap(openDay: Day(2025, 12, 24)),
  };
  for (final MapEntry(key: name, value: changed) in changes.entries) {
    testWidgets('$name shows at once', (tester) async {
      Future<Uint8List> photoOf(Heatmap heatmap) async {
        await pumpHeatmapMap(tester, heatmap);
        return capturePng(tester);
      }

      final before = await photoOf(heatmap);
      final after = await photoOf(changed);
      await tester.pumpWidget(const SizedBox());
      final alone = await photoOf(changed);

      expect(listEquals(after, before), isFalse);
      expect(listEquals(after, alone), isTrue);
    });
  }

  testWidgets('with the tone, the grounds of the cells change little by '
      'little', (tester) async {
    await pumpHeatmapMap(tester, heatmap);
    expect(shownCells(tester).levels, _levels(Tone.dark));

    await pumpHeatmapMap(tester, heatmap, tone: Tone.light);
    expect(shownCells(tester).levels, _levels(Tone.dark));
    await tester.pump(const Duration(milliseconds: 150));
    for (final (level, color) in shownCells(tester).levels.indexed) {
      expect(color, isSameColorAs(_halfway[level]));
    }
    await tester.pump(const Duration(milliseconds: 140));
    expect(shownCells(tester).levels, isNot(_levels(Tone.light)));
    await tester.pump(const Duration(milliseconds: 10));
    expect(shownCells(tester).levels, _levels(Tone.light));
  });

  testWidgets('the new grounds reach the screen, halfway and in the end', (
    tester,
  ) async {
    final year = measuredHeatmap(choice: const HeatChoice(unit: HeatUnit.year));
    await pumpHeatmapMap(tester, year);
    final HeatmapCellsPainter(:cells, :geometry) = shownCells(tester);
    // One day of each level.
    final days = {
      for (final cell in cells.all)
        if (!cell.isFuture) cell.level: cell.day,
    };
    expect(days, hasLength(5));

    Future<void> expectGrounds(List<Color> levels) async {
      final photo = await capturePixels(tester);
      for (final MapEntry(key: level, value: day) in days.entries) {
        final (:left, :top, :right, :bottom) = physicalCellOf(tester, day);
        final color = photo.at((left + right) ~/ 2, (top + bottom) ~/ 2);
        final isRight = isCloseColor(color, levels[level], 1);
        expect(isRight, isTrue, reason: 'level $level is ${colorCode(color)}');
      }
    }

    await pumpHeatmapGrid(tester, cells, geometry);
    await pumpHeatmapGrid(tester, cells, geometry, tone: Tone.light);
    await expectGrounds(_levels(Tone.dark));
    await tester.pump(const Duration(milliseconds: 150));
    await expectGrounds(_halfway);
    await tester.pump(const Duration(milliseconds: 150));
    await expectGrounds(_levels(Tone.light));
  });

  testWidgets('with motion reduced, the tone changes at once', (tester) async {
    await pumpHeatmapMap(tester, heatmap, isMotionReduced: true);

    await pumpHeatmapMap(
      tester,
      heatmap,
      tone: Tone.light,
      isMotionReduced: true,
    );

    expect(shownCells(tester).levels, _levels(Tone.light));
  });

  testWidgets('with the tone, all but the grounds of the cells changes at '
      'once', (tester) async {
    final map = measuredHeatmap(today: Day(2026, 12, 18));
    final colors = clayPalette(Tone.light);
    await pumpHeatmapMap(tester, map);
    final geometry = shownCells(tester).geometry;
    final open = geometry.cellOf(measuredToday);
    final today = geometry.cellOf(Day(2026, 12, 18));
    final future = geometry.cellOf(Day(2026, 12, 29));

    await pumpHeatmapMap(tester, map, tone: Tone.light);

    final photo = await capturePixels(tester);
    Color at(Offset place) => photo.at(place.dx.floor(), place.dy.floor());
    // The brackets, the outline of the future, the mark of today and the line
    // under the map.
    expect(at(open.centerLeft - const Offset(5, 0)), colors.fg);
    expect(at(future.centerLeft), colors.line);
    expect(at(today.bottomCenter - const Offset(0, 3)), colors.fg);
    expect(at(Offset(20, geometry.height - 1)), colors.line);
    // And the ground of a cell, which is still the one of the dark tone.
    final level = _levels(Tone.dark)[map.levelOf(Day(2026, 12, 18))];
    expect(isCloseColor(at(today.center), level, 1), isTrue);
  });

  testWidgets('the months are built again only in the frame in which the tone '
      'changes', (tester) async {
    final built = <Type>[];
    addTearDown(() => debugOnRebuildDirtyWidget = null);
    await pumpHeatmapMap(tester, heatmap);
    debugOnRebuildDirtyWidget = (element, _) =>
        built.add(element.widget.runtimeType);

    await pumpHeatmapMap(tester, heatmap, tone: Tone.light);
    expect(built.where((type) => type == HeatmapMonth), hasLength(12));
    built.clear();
    for (var frame = 0; frame < 8; frame++) {
      await tester.pump(const Duration(milliseconds: 40));
    }
    debugOnRebuildDirtyWidget = null;

    expect(built, isNotEmpty);
    expect(built, isNot(contains(HeatmapMonth)));
  });

  testWidgets('the year is read again only when the heatmap changes', (
    tester,
  ) async {
    await pumpHeatmapMap(tester, heatmap);
    final cells = shownCells(tester).cells;

    await pumpHeatmapMap(tester, heatmap, tone: Tone.light);
    expect(shownCells(tester).cells, same(cells));
    await pumpHeatmapMap(tester, heatmap, width: 946);
    expect(shownCells(tester).cells, same(cells));
    expect(shownCells(tester).geometry.cell, 13.3125);
    await pumpHeatmapMap(tester, measuredHeatmap());
    expect(shownCells(tester).cells, isNot(same(cells)));
  });
}
