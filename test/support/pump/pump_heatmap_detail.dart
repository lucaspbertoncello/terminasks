import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/heatmap/detail/heatmap_detail.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../look/heatmap_state.dart';
import '../look/pump_look.dart';
import '../pixels/capture_pixels.dart';
import 'pump_themed.dart';

/// The room that the summary has in the window of 1920 px.
const Size fullDetailRoom = Size(1886, 544);

/// Shows the summary of [heatmap] in a room of [size] in the corner of the
/// screen, inside [capturedKey]. Shown again, it is the same summary with
/// something changed.
Future<void> pumpHeatmapDetail(
  WidgetTester tester,
  Heatmap heatmap, {
  Size size = fullDetailRoom,
  bool isNarrow = false,
  Tone tone = Tone.dark,
  VoidCallback? onOpenBoard,
}) {
  return pumpThemed(
    tester,
    RepaintBoundary(
      key: capturedKey,
      child: ColoredBox(
        color: clayPalette(tone).bg,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox.fromSize(
            size: size,
            child: HeatmapDetail(
              heatmap: heatmap,
              isNarrow: isNarrow,
              onOpenBoard: onOpenBoard ?? () {},
            ),
          ),
        ),
      ),
    ),
    tone: tone,
  );
}

/// The summary of [state], as large as it was measured.
Widget measuredDetail(HeatmapState state) {
  final room =
      state.look.parts['summary']?.rect ??
      (throw StateError('No summary was measured'));
  return SizedBox.fromSize(
    size: room.size,
    child: HeatmapDetail(
      heatmap: state.heatmap,
      isNarrow: state.window.width <= 1100,
      onOpenBoard: () {},
    ),
  );
}

/// Shows the summary of [state] where it was measured.
Future<void> pumpMeasuredDetail(
  WidgetTester tester,
  HeatmapState state, {
  Tone tone = Tone.dark,
}) {
  final room =
      state.look.parts['summary']?.rect ??
      (throw StateError('No summary was measured'));
  return pumpLook(
    tester,
    state.look,
    measuredDetail(state),
    at: room,
    tone: tone,
  );
}

/// Where the summary is scrolled.
ScrollPosition detailScroll(WidgetTester tester) {
  return tester.state<ScrollableState>(find.byType(Scrollable)).position;
}

/// The part [name] inside the part [owner], as `note` inside `stat:4`.
Finder detailPart(String owner, [String? name]) {
  final found = find.byKey(ValueKey(owner));
  if (name == null) {
    return found;
  }
  return find.descendant(of: found, matching: find.byKey(ValueKey(name)));
}
