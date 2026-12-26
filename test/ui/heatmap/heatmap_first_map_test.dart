import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';

import '../../support/heatmap/coming_days.dart';
import '../../support/heatmap/shown_heatmap.dart';
import '../../support/motion/reduce_motion.dart';
import '../../support/pixels/capture_pixels.dart';
import '../../support/pixels/compare_colors.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_heatmap.dart';
import '../../support/tasks/sample_task.dart';

/// Longer than the days take to come in.
const Duration _entrance = Duration(milliseconds: 1100);

/// Opens the same day of [year], and waits for it.
Future<void> _openYear(WidgetTester tester, int year) async {
  tester.container().read(openDayProvider.notifier).open(Day(year, 12, 24));
  await waitForDatabase(tester);
}

/// The color in the middle of the cell of [day].
Future<Color> _colorOf(WidgetTester tester, Day day) async {
  final middle = cellInWindow(tester, day).center;
  return (await capturePixels(tester)).at(middle.dx.floor(), middle.dy.floor());
}

/// Whether the screen is another one after [_entrance].
Future<bool> _comesIn(WidgetTester tester) async {
  final before = await capturePng(tester);
  await tester.pump(_entrance);
  return !listEquals(await capturePng(tester), before);
}

void main() {
  testWidgets('the first map comes in little by little, and the next ones '
      'are there at once', (tester) async {
    // Of the open month, and not today: the blink of today would change the
    // screen without any entrance.
    final day = Day(2026, 12, 2);
    await pumpHeatmap(
      tester,
      tasks: [sampleTask().copyWith(day: day, status: TaskStatus.done)],
    );
    expect(await _colorOf(tester, day), clayPalette(Tone.dark).bg);

    await tester.pump(_entrance);
    final level = heatmapOnScreen(tester)?.levelOf(day);
    expect(level, isPositive);
    final arrived = await _colorOf(tester, day);
    expect(isCloseColor(arrived, darkHeatLevels[level ?? 0], 1), isTrue);

    // Today, which blinks, is not in these.
    await _openYear(tester, 2025);
    expect(await _comesIn(tester), isFalse);
    await _openYear(tester, 2027);
    expect(await _comesIn(tester), isFalse);
  });

  testWidgets('with motion reduced the first map is there at once', (
    tester,
  ) async {
    reduceMotion(tester);
    await pumpHeatmap(tester);
    expect(heatmapOnScreen(tester), isNotNull);

    expect(await _comesIn(tester), isFalse);
  });
}
