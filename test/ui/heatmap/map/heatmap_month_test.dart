import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_colors.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/input/click_on.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pixels/ground_of.dart';
import '../../../support/pixels/style_of.dart';
import '../../../support/pump/pump_heatmap_map.dart';

final TerminalColors _colors = clayPalette(Tone.dark);

void main() {
  testWidgets('a click on a month tells its first day, also on the open one', (
    tester,
  ) async {
    final chosen = <Day>[];
    await pumpHeatmapMap(tester, measuredHeatmap(), onChooseMonth: chosen.add);

    await clickOn(tester, heatmapMonth('2026-05'));
    await clickOn(tester, heatmapMonth('2026-12'));

    expect(chosen, [Day(2026, 5, 1), Day(2026, 12, 1)]);
  });

  testWidgets('the keyboard goes from month to month', (tester) async {
    final chosen = <Day>[];
    await pumpHeatmapMap(tester, measuredHeatmap(), onChooseMonth: chosen.add);

    await pressTab(tester);
    await pressTab(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);

    expect(chosen, [Day(2026, 2, 1)]);
  });

  testWidgets('the letters start where the column of the month does', (
    tester,
  ) async {
    await pumpHeatmapMap(tester, measuredHeatmap(), width: 1246);

    final letters = tester.getRect(find.text('mai'));
    final (:column, row: _) = measuredHeatmap().year.placeOf(Day(2026, 5, 1));
    expect(letters.left, shownCells(tester).geometry.columnLeft(column));
    expect(tester.getSize(heatmapMonth('2026-05')).height, 22);
  });

  testWidgets('at 1.25 each month is on whole pixels', (tester) async {
    await pumpHeatmapMap(
      tester,
      measuredHeatmap(),
      width: 1246,
      pixelRatio: 1.25,
    );

    expectWholePixels([
      for (var month = 1; month <= 12; month++)
        tester.getRect(heatmapMonth('2026-${'$month'.padLeft(2, '0')}')),
    ], 1.25);
  });

  testWidgets('the mouse lights a month little by little', (tester) async {
    await pumpHeatmapMap(tester, measuredHeatmap());
    final month = heatmapMonth('2026-05');
    final mouse = await addMouse(tester);
    expect(styleOf(tester, 'mai')?.color, _colors.fg3);

    await mouse.moveTo(tester.getCenter(month));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 70));
    final half = Curves.ease.transform(0.5);
    expect(
      styleOf(tester, 'mai')?.color,
      isSameColorAs(Color.lerp(_colors.fg3, _colors.fg, half)!),
    );
    expect(
      groundOf(tester, month),
      isSameColorAs(Color.lerp(null, _colors.bg3, half)!),
    );

    await tester.pump(const Duration(milliseconds: 60));
    expect(styleOf(tester, 'mai')?.color, isNot(_colors.fg));
    expect(groundOf(tester, month), isNot(_colors.bg3));
    await tester.pump(const Duration(milliseconds: 10));
    expect(styleOf(tester, 'mai')?.color, _colors.fg);
    expect(groundOf(tester, month), _colors.bg3);
  });

  testWidgets('a month that is chosen stays lit under the mouse, and the one '
      'that was open goes back at once', (tester) async {
    await pumpHeatmapMap(tester, measuredHeatmap());
    final mouse = await addMouse(tester);
    await mouse.moveTo(tester.getCenter(heatmapMonth('2026-05')));
    await tester.pumpAndSettle();

    await pumpHeatmapMap(tester, measuredHeatmap(openDay: Day(2026, 5, 1)));

    expect(groundOf(tester, heatmapMonth('2026-05')), _colors.bg3);
    expect(styleOf(tester, 'mai')?.color, _colors.fg);
    expect(styleOf(tester, 'mai')?.fontWeight, FontWeight.w600);
    expect(styleOf(tester, 'dez')?.color, _colors.fg3);
    expect(styleOf(tester, 'dez')?.fontWeight, FontWeight.w400);
  });
}
