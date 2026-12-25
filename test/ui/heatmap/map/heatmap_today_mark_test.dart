import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_today_mark.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../../../support/heatmap/coming_days.dart';
import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/motion/watch_paints.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/platform/window_visibility.dart';
import '../../../support/pump/pump_heatmap_map.dart';

const Duration _blink = Duration(milliseconds: 600);
const Duration _almost = Duration(milliseconds: 590);
const Duration _rest = Duration(milliseconds: 10);

final TerminalColors _colors = clayPalette(Tone.dark);

void main() {
  final heatmap = measuredHeatmap();
  final level = darkHeatLevels[heatmap.levelOf(measuredToday)];

  /// Expects [color] in the middle of the place of the mark, seen at [share]
  /// over the ground of the window.
  Future<void> expectMark(
    WidgetTester tester,
    Color color, {
    double share = 1,
    String? reason,
  }) async {
    final photo = await capturePixels(tester);
    final cell = physicalCellOf(tester, measuredToday);
    final seen = photo.at((cell.left + cell.right) ~/ 2, cell.bottom - 3);
    final right = Color.lerp(_colors.bg, color, share) ?? color;
    expect(
      isCloseColor(seen, right, 1),
      isTrue,
      reason: '${reason ?? 'the mark'}: ${colorCode(seen)}',
    );
  }

  testWidgets('today blinks, 600 ms lit and 600 ms out, over the ground of its '
      'cell', (tester) async {
    await pumpHeatmapMap(tester, heatmap);
    await expectMark(tester, _colors.fg, reason: 'at first');
    await tester.pump(_almost);
    await expectMark(tester, _colors.fg, reason: 'at 590');
    await tester.pump(_rest);
    await expectMark(tester, level, reason: 'at 600');
    await tester.pump(_almost);
    await expectMark(tester, level, reason: 'at 1190');
    await tester.pump(_rest);
    await expectMark(tester, _colors.fg, reason: 'at 1200');
  });

  testWidgets('with motion reduced, it is lit and nothing waits', (
    tester,
  ) async {
    await pumpHeatmapMap(tester, heatmap, isMotionReduced: true);
    await tester.pump();

    await tester.binding.delayed(_blink);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump();
    await expectMark(tester, _colors.fg);
  });

  testWidgets('it rests lit while the window is hidden, and is lit for a whole '
      'step when it comes back', (tester) async {
    await pumpHeatmapMap(tester, heatmap);
    await tester.pump(_blink);
    await expectMark(tester, level, reason: 'before');

    hideWindow(tester);
    await tester.binding.delayed(_blink * 2);
    showWindow(tester);
    await tester.pump();
    await expectMark(tester, _colors.fg, reason: 'back');
    await tester.pump(_almost);
    await expectMark(tester, _colors.fg, reason: '590 later');
    await tester.pump(_rest);
    await expectMark(tester, level, reason: '600 later');
  });

  testWidgets('only the mark is painted again when it blinks', (tester) async {
    await pumpHeatmapMap(tester, heatmap);
    // The map settles in one frame more.
    await tester.pump();

    final painted = await watchPaints(() => tester.pump(_blink));

    final mark = find.descendant(
      of: find.byType(HeatmapTodayMark),
      matching: find.byType(CustomPaint),
    );
    expect(painted, [tester.renderObject(mark)]);
    await expectMark(tester, level);
  });

  testWidgets('between two blinks, no frame is asked for', (tester) async {
    await pumpHeatmapMap(tester, heatmap);
    await tester.pump(_blink);
    await expectMark(tester, level);

    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('a year without today has no mark', (tester) async {
    await pumpHeatmapMap(tester, heatmap);
    expect(find.byType(HeatmapTodayMark), findsOne);

    await pumpHeatmapMap(tester, measuredHeatmap(openDay: Day(2025, 5, 13)));

    expect(find.byType(HeatmapTodayMark), findsNothing);
  });

  testWidgets('lit or out, it is seen as much as its cell, over the window', (
    tester,
  ) async {
    final Heatmap away = measuredHeatmap(openDay: Day(2026, 5, 13));
    await pumpHeatmapMap(tester, away);
    await tester.pump(_blink);
    await expectMark(tester, level, share: 0.5, reason: 'out');
    await tester.pump(_blink);
    await expectMark(tester, _colors.fg, share: 0.5, reason: 'lit');

    final mouse = await addMouse(tester);
    await mouse.moveTo(cellInWindow(tester, Day(2026, 12, 10)).center);
    await tester.pump();
    await expectMark(tester, _colors.fg, share: 0.5, reason: 'at first');
    await tester.pump(const Duration(milliseconds: 125));
    final half = 0.5 + Curves.ease.transform(0.5) / 2;
    await expectMark(tester, _colors.fg, share: half, reason: 'halfway');
    await tester.pump(const Duration(milliseconds: 115));
    await tester.pump(_rest);
    await expectMark(tester, _colors.fg, reason: 'in the end');
  });

  testWidgets('another day opened while it is out lights it for a whole step', (
    tester,
  ) async {
    await pumpHeatmapMap(tester, measuredHeatmap(openDay: Day(2026, 12, 23)));
    await tester.pump(_blink);
    await expectMark(tester, level, reason: 'before');

    await pumpHeatmapMap(tester, heatmap);
    await expectMark(tester, _colors.fg, reason: 'opened');
    await tester.pump(_almost);
    await expectMark(tester, _colors.fg, reason: '590 later');
    await tester.pump(_rest);
    await expectMark(tester, level, reason: '600 later');
  });

  testWidgets('while the days come in, it is lit, and blinks from the end on', (
    tester,
  ) async {
    await pumpHeatmapMap(tester, heatmap, entersInMotion: true);
    // Its week, the 52nd, is in its place 1 ms before.
    await tester.pump(const Duration(milliseconds: 1062));
    await expectMark(tester, _colors.fg, reason: 'coming in');

    await tester.pump(_rest);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pump(_almost);
    await expectMark(tester, _colors.fg, reason: '590 after the end');
    await tester.pump(_rest);
    await expectMark(tester, level, reason: '600 after the end');
  });
}
