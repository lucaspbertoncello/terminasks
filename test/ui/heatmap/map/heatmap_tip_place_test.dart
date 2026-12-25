import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/settings/tone.dart';
import 'package:terminasks/ui/shared/shadow/browser_shadow.dart';
import 'package:terminasks/ui/theme/clay_palette.dart';
import 'package:terminasks/ui/theme/terminal_corners.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/oracle/layout_expectations.dart';
import '../../../support/pump/pump_heatmap_map.dart';

// A Friday, with room above its cell for the tip.
final Day _day = Day(2026, 5, 15);

void main() {
  final heatmap = measuredHeatmap(openDay: _day);
  late FocusNode focus;
  setUp(() => focus = FocusNode());
  tearDown(() => focus.dispose());

  Future<void> pump(
    WidgetTester tester, {
    double width = fullMapWidth,
    double pixelRatio = 1,
    ValueChanged<Day>? onOpenDay,
  }) {
    return pumpHeatmapMap(
      tester,
      heatmap,
      width: width,
      pixelRatio: pixelRatio,
      gridFocusNode: focus,
      onOpenDay: onOpenDay,
    );
  }

  Future<void> pumpFocused(
    WidgetTester tester, {
    double pixelRatio = 1,
    ValueChanged<Day>? onOpenDay,
  }) async {
    await pump(tester, pixelRatio: pixelRatio, onOpenDay: onOpenDay);
    focus.requestFocus();
    await tester.pump();
  }

  void expectOverCell(WidgetTester tester) {
    final tip = tester.getRect(heatmapTip);
    final cell = cellInWindow(tester, _day);
    expect(tip.bottom, cell.top - 8);
    expect(tip.center.dx, moreOrLessEquals(cell.center.dx, epsilon: 0.5));
  }

  testWidgets('it is over the middle of the cell, 8 px above it', (
    tester,
  ) async {
    await pumpFocused(tester);

    expectOverCell(tester);
    expect(tester.getSize(heatmapTip).height, 30);
  });

  testWidgets('it goes with the cell in the frame in which the window changes '
      'its size', (tester) async {
    await pumpFocused(tester);

    for (final width in [1246.0, 946.0, fullMapWidth]) {
      await pump(tester, width: width);
      expectOverCell(tester);
      expect(textOfTip(tester), heatmap.textOf(_day));
    }
  });

  testWidgets('it stays 8 px inside the window', (tester) async {
    await pump(tester, width: 946);
    final mouse = await addMouse(tester);

    for (final (day, side, place) in [
      (Day(2026, 1, 1), (Rect tip) => tip.left, 8),
      (Day(2026, 12, 25), (Rect tip) => tip.right, 980 - 8),
      // The first row, under the names of the months.
      (Day(2026, 5, 11), (Rect tip) => tip.top, 8),
    ]) {
      await mouse.moveTo(cellInWindow(tester, day).center);
      await tester.pump();
      expect(side(tester.getRect(heatmapTip)), place, reason: '$day');
    }
  });

  testWidgets('at 1.25 it is on whole pixels', (tester) async {
    await pumpFocused(tester, pixelRatio: 1.25);

    expectWholePixels([tester.getRect(heatmapTip)], 1.25);
  });

  testWidgets('it is a box that floats, with small corners and its shadow', (
    tester,
  ) async {
    await pumpFocused(tester);

    final box = find.descendant(
      of: heatmapTip,
      matching: find.byType(DecoratedBox),
      matchRoot: true,
    );
    final decoration = tester.widget<DecoratedBox>(box).decoration;
    final colors = clayPalette(Tone.dark);
    expect(
      decoration,
      isA<BoxDecoration>()
          .having((box) => box.color, 'color', colors.bg1)
          .having(
            (box) => box.borderRadius,
            'radius',
            BorderRadius.circular(TerminalCorners.control),
          )
          .having((box) => box.boxShadow, 'shadow', [
            browserShadow(
              color: colors.shadow,
              down: 12,
              blur: 28,
              spread: -12,
            ),
          ]),
    );
  });

  testWidgets('the mouse goes through it, to the day below', (tester) async {
    final opened = <Day>[];
    await pumpFocused(tester, onOpenDay: opened.add);
    final above = cellInWindow(tester, _day.addDays(-1)).center;
    expect(tester.getRect(heatmapTip).contains(above), isTrue);

    await tester.tapAt(above, kind: PointerDeviceKind.mouse);

    expect(opened, [_day.addDays(-1)]);
  });
}
