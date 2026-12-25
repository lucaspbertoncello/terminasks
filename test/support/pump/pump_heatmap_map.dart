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

/// The width of the map in the window of 1920 px.
const double fullMapWidth = 1886;

// The box of the map in the window: its left side, how much wider than the map
// the window is, and how far above the grid the box starts.
const double _left = 17;
const double _aroundMap = 34;
const double _aboveGrid = 40;

/// Shows the map of [heatmap] in the corner of the screen, [width] wide, inside
/// [capturedKey]. The window has the width that gives the map that one. Shown
/// again, it is the same map with something changed. With [entersInMotion], its
/// days come in little by little.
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
}) {
  return pumpThemed(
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
            entersInMotion: entersInMotion,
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
            child: _WithGridFocus(
              builder: (focusNode) => HeatmapGrid(
                cells: cells,
                geometry: geometry,
                entersInMotion: false,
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
  bool entersInMotion = false,
  ValueChanged<Day>? onChooseMonth,
  ValueChanged<Day>? onOpenDay,
  FocusNode? gridFocusNode,
}) {
  return SizedBox(
    width: width,
    child: _WithGridFocus(
      focusNode: gridFocusNode,
      builder: (focusNode) => HeatmapMap(
        heatmap: heatmap,
        entersInMotion: entersInMotion,
        gridFocusNode: focusNode,
        onChooseMonth: onChooseMonth ?? (_) {},
        onOpenDay: onOpenDay ?? (_) {},
      ),
    ),
  );
}

/// Gives what [builder] draws the focus of a grid: [focusNode], or one of its
/// own.
class _WithGridFocus extends StatefulWidget {
  const _WithGridFocus({required this.builder, this.focusNode});

  final FocusNode? focusNode;
  final Widget Function(FocusNode focusNode) builder;

  @override
  State<_WithGridFocus> createState() => _WithGridFocusState();
}

class _WithGridFocusState extends State<_WithGridFocus> {
  final FocusNode _own = FocusNode();

  @override
  void dispose() {
    _own.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(widget.focusNode ?? _own);
  }
}
