import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells_painter.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_grid.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_map.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../look/heatmap_state.dart';
import '../look/pump_and_compare.dart';
import '../look/pump_look.dart';
import '../look/today_look.dart';
import '../oracle/measured_moment.dart';
import '../oracle/oracle_categories.dart';
import '../oracle/oracle_heat_tasks.dart';
import '../oracle/oracle_heatmap.dart';
import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// The sides of a cell in pixels of the screen: the first one inside it, and
/// the first one past it.
typedef PhysicalCell = ({int left, int top, int right, int bottom});

/// The width of the map in the window of 1920 px.
const double fullMapWidth = 1886;

// The box of the map in the window: its left side, how much wider than the map
// the window is, and how far above the grid the box starts.
const double _left = 17;
const double _aroundMap = 34;
const double _aboveGrid = 40;

/// The day on which the heatmap was measured.
final Day measuredToday = Day.of(measuredMoment);

/// The cells of the days on the screen.
final Finder heatmapGrid = find.byKey(const ValueKey('grid'));

/// The name of the month with this [code], as `2026-05`.
Finder heatmapMonth(String code) => find.byKey(ValueKey('month:$code'));

/// What paints the cells on the screen.
HeatmapCellsPainter shownCells(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(
    find.descendant(of: heatmapGrid, matching: find.byType(CustomPaint)),
  );
  return switch (paint.painter) {
    final HeatmapCellsPainter painter => painter,
    final other => throw StateError('$other does not paint the cells'),
  };
}

/// Where the cell of [day] is on a screen of [pixelRatio].
PhysicalCell physicalCellOf(
  WidgetTester tester,
  Day day, {
  double pixelRatio = 1,
}) {
  final cell = shownCells(tester).geometry.cellOf(day);
  return (
    left: (cell.left * pixelRatio).round(),
    top: (cell.top * pixelRatio).round(),
    right: (cell.right * pixelRatio).round(),
    bottom: (cell.bottom * pixelRatio).round(),
  );
}

/// The map of the measured tasks, with [openDay] open.
Heatmap measuredHeatmap({
  Day? openDay,
  Day? today,
  HeatChoice choice = const HeatChoice(),
}) {
  return Heatmap.of(
    oracleHeatTasks(),
    categories: oracleCategories(oracleHeatValue('categories')),
    choice: choice,
    openDay: openDay ?? measuredToday,
    today: today ?? measuredToday,
  );
}

/// Shows the map of [heatmap] in the corner of the screen, [width] wide, inside
/// [capturedKey]. Shown again, it is the same map with something changed.
Future<void> pumpHeatmapMap(
  WidgetTester tester,
  Heatmap heatmap, {
  double width = fullMapWidth,
  Tone tone = Tone.dark,
  double pixelRatio = 1,
  bool isMotionReduced = false,
  ValueChanged<Day>? onChooseMonth,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(tone).bg,
        child: Align(
          alignment: Alignment.topLeft,
          child: _map(heatmap, width, onChooseMonth),
        ),
      ),
    ),
    tone: tone,
    physicalSize: const Size(1920, 1080) * pixelRatio,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
}

/// Shows only the grid of a map, where the map has it, inside [capturedKey].
///
/// The LayoutBuilder of the map paints the whole of it again when anything in
/// it is built: only here is it seen whether the grid asks for its own paint.
Future<void> pumpHeatmapGrid(
  WidgetTester tester,
  HeatmapCells cells,
  HeatmapGeometry geometry, {
  Tone tone = Tone.dark,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: Stack(
        children: [
          Positioned.fromRect(
            key: const ValueKey('grid'),
            rect: geometry.grid,
            child: HeatmapGrid(cells: cells, geometry: geometry),
          ),
        ],
      ),
    ),
    tone: tone,
  );
}

/// Shows the map of [state] where it was measured, everything in its place, and
/// tells what differs in the parts named in [covers].
Future<List<String>> compareHeatmapMap(
  WidgetTester tester,
  HeatmapState state, {
  required Tone tone,
  required Set<String> covers,
}) {
  final grid =
      state.look.parts['grid'] ?? (throw StateError('No grid was measured'));
  return pumpAndCompare(
    tester,
    state.look,
    _map(state.heatmap, state.window.width - _aroundMap, null),
    at: 'grid',
    shift: Offset(_left - grid.rect.left, -_aboveGrid),
    covers: covers,
    tone: tone,
    isMotionReduced: true,
  );
}

/// Shows the map of [state], whose grid was not measured, where the state
/// `heatmap` has it.
Future<void> pumpMeasuredMap(
  WidgetTester tester,
  HeatmapState state, {
  required Tone tone,
}) {
  final look = TodayLook.read('heatmap', file: 'heatmap_look.json');
  return pumpLook(
    tester,
    state.look,
    _map(state.heatmap, fullMapWidth, null),
    at: look.parts['map']?.rect ?? (throw StateError('No map was measured')),
    tone: tone,
    isMotionReduced: true,
  );
}

Widget _map(Heatmap heatmap, double width, ValueChanged<Day>? onChooseMonth) {
  return SizedBox(
    width: width,
    child: HeatmapMap(heatmap: heatmap, onChooseMonth: onChooseMonth ?? (_) {}),
  );
}
