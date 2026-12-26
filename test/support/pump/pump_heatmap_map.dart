import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_grid.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_map.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../look/heatmap_state.dart';
import '../look/pump_and_compare.dart';
import '../look/pump_look.dart';
import '../look/today_look.dart';
import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';
import 'with_grid_focus.dart';

/// The width of the map in the window of 1920 px.
const double fullMapWidth = 1886;

// The box of the map in the window: its left side, how much wider than the map
// the window is, and how far above the grid the box starts.
const double _left = 17;
const double _aroundMap = 34;
const double _aboveGrid = 40;

/// Shows the map of [heatmap] in the corner of the screen, [width] wide, inside
/// [capturedKey]. The window has the width that gives the map that one. Shown
/// again, it is the same map with something changed. The first time, its days
/// are waited for until all are in their place, unless [entersInMotion] leaves
/// them on their way in.
Future<void> pumpHeatmapMap(
  WidgetTester tester,
  Heatmap heatmap, {
  double width = fullMapWidth,
  Tone tone = Tone.dark,
  double pixelRatio = 1,
  bool isMotionReduced = false,
  bool entersInMotion = false,
  ValueChanged<Day>? onChooseMonth,
  ValueChanged<Day>? onOpenDay,
  FocusNode? gridFocusNode,
}) async {
  final shown = _gridState();
  await pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(tone).bg,
        child: Align(
          alignment: Alignment.topLeft,
          child: _map(
            heatmap,
            width,
            onChooseMonth: onChooseMonth,
            onOpenDay: onOpenDay,
            gridFocusNode: gridFocusNode,
          ),
        ),
      ),
    ),
    tone: tone,
    physicalSize: Size(width + _aroundMap, 1080) * pixelRatio,
    pixelRatio: pixelRatio,
    isMotionReduced: isMotionReduced,
  );
  if (_gridState() != shown && !entersInMotion) {
    await _waitOutEntrance(tester);
  }
}

/// Shows only the grid of a map, where the map has it, inside [capturedKey].
///
/// Nothing is around it to be painted again: what changes is what the grid
/// itself asks for.
Future<void> pumpHeatmapGrid(
  WidgetTester tester,
  HeatmapCells cells,
  HeatmapGeometry geometry, {
  Tone tone = Tone.dark,
}) async {
  final shown = _gridState();
  await pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: Stack(
        children: [
          Positioned.fromRect(
            key: const ValueKey('grid'),
            rect: geometry.grid,
            child: WithGridFocus(
              builder: (focusNode) => HeatmapGrid(
                cells: cells,
                geometry: geometry,
                focusNode: focusNode,
                onOpenDay: (_) {},
              ),
            ),
          ),
        ],
      ),
    ),
    tone: tone,
  );
  if (_gridState() != shown) {
    await _waitOutEntrance(tester);
  }
}

/// The state of the grid on the screen, which is another one when a map appears.
State? _gridState() {
  final grid = find.byType(HeatmapGrid).evaluate().singleOrNull;
  return (grid as StatefulElement?)?.state;
}

/// Lets the entrance of a map that was just shown end, in one frame: what comes
/// after it, as the blink of today, starts then. A frame is left to be drawn, as
/// after a first `pumpWidget`: it is in the next `pump` that a focus just asked
/// for is seen.
Future<void> _waitOutEntrance(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
  tester.binding.scheduleFrame();
}

/// Shows the map of [state] where it was measured, everything in its place, and
/// tells what differs in the parts named in [covers]. What [prepare] does comes
/// before.
Future<List<String>> compareHeatmapMap(
  WidgetTester tester,
  HeatmapState state, {
  required Tone tone,
  required Set<String> covers,
  Future<void> Function()? prepare,
}) {
  final grid =
      state.look.parts['grid'] ?? (throw StateError('No grid was measured'));
  return pumpAndCompare(
    tester,
    state.look,
    _map(state.heatmap, state.window.width - _aroundMap),
    at: 'grid',
    shift: Offset(_left - grid.rect.left, -_aboveGrid),
    covers: covers,
    tone: tone,
    isMotionReduced: true,
    prepare: prepare,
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
    _map(state.heatmap, fullMapWidth),
    at: look.parts['map']?.rect ?? (throw StateError('No map was measured')),
    tone: tone,
    isMotionReduced: true,
  );
}

Widget _map(
  Heatmap heatmap,
  double width, {
  ValueChanged<Day>? onChooseMonth,
  ValueChanged<Day>? onOpenDay,
  FocusNode? gridFocusNode,
}) {
  return SizedBox(
    width: width,
    child: WithGridFocus(
      focusNode: gridFocusNode,
      builder: (focusNode) => HeatmapMap(
        heatmap: heatmap,
        gridFocusNode: focusNode,
        onChooseMonth: onChooseMonth ?? (_) {},
        onOpenDay: onOpenDay ?? (_) {},
      ),
    ),
  );
}
