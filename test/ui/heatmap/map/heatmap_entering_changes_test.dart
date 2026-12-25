import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../../support/heatmap/coming_days.dart';
import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pixels/compare_colors.dart';
import '../../../support/pump/pump_heatmap_map.dart';

const Duration _middle = Duration(milliseconds: 300);

void main() {
  final heatmap = measuredHeatmap();

  testWidgets('another day opened in the middle neither starts it over nor '
      'cuts it', (tester) async {
    final other = measuredHeatmap(openDay: Day(2026, 11, 11));
    await pumpHeatmapMap(tester, other, entersInMotion: true);
    await tester.pump(_middle * 2);
    final alone = await capturePng(tester);
    await tester.pumpWidget(const SizedBox());

    await pumpHeatmapMap(tester, heatmap, entersInMotion: true);
    await tester.pump(_middle);
    await pumpHeatmapMap(tester, other);
    await tester.pump(_middle);

    expect(listEquals(await capturePng(tester), alone), isTrue);
    await tester.pump(_middle * 2);
    expect(listEquals(await capturePng(tester), alone), isFalse);
  });

  testWidgets('another year opened in the middle is all there', (tester) async {
    final other = measuredHeatmap(openDay: Day(2025, 11, 11));
    await pumpHeatmapMap(tester, other);
    final alone = await capturePng(tester);
    await tester.pumpWidget(const SizedBox());

    await pumpHeatmapMap(tester, heatmap, entersInMotion: true);
    await tester.pump(_middle);
    await pumpHeatmapMap(tester, other);

    expect(listEquals(await capturePng(tester), alone), isTrue);
  });

  testWidgets('asked for after the map is there, it does not start', (
    tester,
  ) async {
    await pumpHeatmapMap(tester, heatmap);
    final before = await capturePng(tester);

    await pumpHeatmapMap(tester, heatmap, entersInMotion: true);

    expect(listEquals(await capturePng(tester), before), isTrue);
  });

  testWidgets('the mouse over a day that is still coming lights its stretch '
      'from where it is', (tester) async {
    // In the 20th week, which is on its way.
    final day = Day(2026, 5, 13);
    final window = clayPalette(Tone.dark).bg;
    final level = darkHeatLevels[heatmap.levelOf(day)];
    Future<void> expectSeen(double share) async {
      final photo = await capturePixels(tester);
      final (:left, :top, :right, :bottom) = physicalCellOf(tester, day);
      final seen = photo.at((left + right) ~/ 2, (top + bottom) ~/ 2);
      final color = Color.lerp(window, level, share) ?? level;
      expect(isCloseColor(seen, color, 1), isTrue, reason: colorCode(seen));
    }

    await pumpHeatmapMap(tester, heatmap, entersInMotion: true);
    await tester.pump(const Duration(milliseconds: 230));
    final before = await capturePng(tester);

    final mouse = await addMouse(tester);
    await mouse.moveTo(cellInWindow(tester, day).center);
    await tester.pump();
    expect(textOfTip(tester), isNotNull);
    expect(listEquals(await capturePng(tester), before), isTrue);

    await tester.pump(const Duration(milliseconds: 50));
    // Its week started at 209.
    final resting = arrivedAfter(280 - 209) / 2;
    await expectSeen(resting + (1 - resting) * Curves.ease.transform(0.2));
    await tester.pump(const Duration(milliseconds: 200));
    await expectSeen(1);
  });
}
