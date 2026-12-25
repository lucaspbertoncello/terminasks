import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/heatmap/coming_days.dart';
import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/motion/watch_paints.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_heatmap_map.dart';

const Duration _whole = Duration(milliseconds: 1072);

final Color _window = clayPalette(Tone.dark).bg;

void main() {
  final heatmap = measuredHeatmap();

  /// The color [down] and [right] of the middle of the cell of [day].
  Future<Color> colorNear(
    WidgetTester tester,
    Day day, {
    int right = 0,
    int down = 0,
  }) async {
    final photo = await capturePixels(tester);
    final cell = physicalCellOf(tester, day);
    return photo.at(
      (cell.left + cell.right) ~/ 2 + right,
      (cell.top + cell.bottom) ~/ 2 + down,
    );
  }

  testWidgets('each day grows from its middle, out of nothing', (tester) async {
    // In the 11th week, and of the open month.
    final day = Day(2026, 3, 11);
    final march = measuredHeatmap(openDay: Day(2026, 3, 18));
    final level = darkHeatLevels[march.levelOf(day)];
    await pumpHeatmapMap(tester, march, entersInMotion: true);
    expect(await colorNear(tester, day), _window);

    await tester.pump(const Duration(milliseconds: 110));
    expect(await colorNear(tester, day), _window);
    await tester.pump(const Duration(milliseconds: 50));
    // Half of the way: 13 px of 20.
    final arrived = arrivedAfter(50);
    expect(arrived, closeTo(0.5, 0.02));
    final half = Color.lerp(_window, level, arrived) ?? level;
    expect(isCloseColor(await colorNear(tester, day), half, 1), isTrue);
    expect(
      isCloseColor(await colorNear(tester, day, right: 5), half, 1),
      isTrue,
    );
    expect(await colorNear(tester, day, right: 7), _window);
    expect(await colorNear(tester, day, right: -8), _window);
    expect(await colorNear(tester, day, down: 7), _window);

    await tester.pump(_whole);
    final edge = await colorNear(tester, day, right: 9);
    expect(isCloseColor(edge, level, 1), isTrue);
  });

  testWidgets('the open day is seen from the first frame, small, and its '
      'brackets and the mark of today come with it', (tester) async {
    final (:fg, :bg) = (
      fg: clayPalette(Tone.dark).fg,
      bg: clayPalette(Tone.dark).bg,
    );
    final level = darkHeatLevels[heatmap.levelOf(measuredToday)];
    await pumpHeatmapMap(tester, heatmap, entersInMotion: true);

    // 6 px of 20, with the brackets right around it.
    final middle = await colorNear(tester, measuredToday);
    expect(isCloseColor(middle, level, 1), isTrue);
    expect(await colorNear(tester, measuredToday, right: 7), bg);
    expect(await colorNear(tester, measuredToday, right: -5), isNot(bg));
    expect(await colorNear(tester, measuredToday, right: -15), bg);
    expect(await colorNear(tester, measuredToday, down: 7), bg);

    // The week of today is the 52nd. Half of its way: 13 px.
    await tester.pump(const Duration(milliseconds: 611));
    final ground = await colorNear(tester, measuredToday, right: -5);
    expect(isCloseColor(ground, level, 1), isTrue);
    expect(await colorNear(tester, measuredToday, down: 4), fg);
    expect(await colorNear(tester, measuredToday, down: 7), bg);
    expect(await colorNear(tester, measuredToday, right: -10), isNot(bg));
    expect(await colorNear(tester, measuredToday, right: -15), bg);

    await tester.pump(_whole);
    expect(await colorNear(tester, measuredToday, down: 7), fg);
    expect(await colorNear(tester, measuredToday, right: -15), fg);
  });

  testWidgets('in the end it is the map that never moved, and no clock is '
      'left', (tester) async {
    await pumpHeatmapMap(tester, heatmap, isMotionReduced: true);
    final still = await capturePng(tester);
    await tester.pumpWidget(const SizedBox());

    await pumpHeatmapMap(tester, heatmap, entersInMotion: true);
    expect(listEquals(await capturePng(tester), still), isFalse);
    await tester.pump(_whole - const Duration(milliseconds: 10));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pump(const Duration(milliseconds: 10));

    expect(listEquals(await capturePng(tester), still), isTrue);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('while the days come in, the months and the weekdays are not '
      'painted again', (tester) async {
    await pumpHeatmapMap(tester, heatmap, entersInMotion: true);
    // The map settles in one frame more.
    await tester.pump();

    final painted = await watchPaints(
      () => tester.pump(const Duration(milliseconds: 100)),
    );

    expect(painted.whereType<RenderCustomPaint>(), isNotEmpty);
    expect(painted.whereType<RenderParagraph>(), isEmpty);
  });

  for (final (name, entersInMotion, isMotionReduced) in [
    ('without the entrance', false, false),
    ('with motion reduced', true, true),
  ]) {
    testWidgets('$name, every day is in its place in the first frame', (
      tester,
    ) async {
      await pumpHeatmapMap(tester, heatmap, entersInMotion: true);
      await tester.pump(_whole);
      final arrived = await capturePng(tester);
      await tester.pumpWidget(const SizedBox());

      await pumpHeatmapMap(
        tester,
        heatmap,
        entersInMotion: entersInMotion,
        isMotionReduced: isMotionReduced,
      );

      expect(listEquals(await capturePng(tester), arrived), isTrue);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  }
}
