import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_choice.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/domain/heatmap/heat_unit.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pump/pump_heatmap_detail.dart';

// Too low for the summary, which then scrolls.
const Size _low = Size(946, 116);

void main() {
  testWidgets('a click on the button asks for the board', (tester) async {
    var asked = 0;
    await pumpHeatmapDetail(
      tester,
      measuredHeatmap(),
      onOpenBoard: () => asked++,
    );

    await tester.tap(detailPart('openBoard'), kind: PointerDeviceKind.mouse);
    await tester.pump();

    expect(asked, 1);
  });

  for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
    testWidgets('${key.keyLabel.trim()} on the button asks for the board', (
      tester,
    ) async {
      var asked = 0;
      await pumpHeatmapDetail(
        tester,
        measuredHeatmap(),
        onOpenBoard: () => asked++,
      );

      await pressTab(tester);
      await tester.sendKeyEvent(key);
      await tester.pump();

      expect(asked, 1);
    });
  }

  for (final (what, changed) in <(String, Heatmap Function())>[
    ('day', () => measuredHeatmap(openDay: Day(2026, 12, 23))),
    (
      'measure',
      () =>
          measuredHeatmap(choice: const HeatChoice(measure: HeatMeasure.hours)),
    ),
    (
      'stretch',
      () => measuredHeatmap(choice: const HeatChoice(unit: HeatUnit.week)),
    ),
    (
      'category',
      () => measuredHeatmap(
        choice: HeatChoice(
          filter: BoardFilter.empty.toggled(FilterFacet.category, 'none'),
        ),
      ),
    ),
  ]) {
    testWidgets('another $what goes back to the top', (tester) async {
      await pumpHeatmapDetail(
        tester,
        measuredHeatmap(),
        size: _low,
        isNarrow: true,
      );
      detailScroll(tester).jumpTo(100);
      await tester.pump();

      await pumpHeatmapDetail(tester, changed(), size: _low, isNarrow: true);

      expect(detailScroll(tester).pixels, 0);
      expect(tester.getTopLeft(detailPart('title')).dy, 14);
    });
  }

  testWidgets('another size of the window does not move it', (tester) async {
    final heatmap = measuredHeatmap();
    await pumpHeatmapDetail(tester, heatmap, size: _low, isNarrow: true);
    detailScroll(tester).jumpTo(100);
    await tester.pump();

    await pumpHeatmapDetail(
      tester,
      heatmap,
      size: const Size(960, 130),
      isNarrow: true,
    );

    expect(detailScroll(tester).pixels, 100);
  });

  testWidgets('the same day and choice, counted again, do not move it', (
    tester,
  ) async {
    await pumpHeatmapDetail(
      tester,
      measuredHeatmap(),
      size: _low,
      isNarrow: true,
    );
    detailScroll(tester).jumpTo(100);
    await tester.pump();

    await pumpHeatmapDetail(
      tester,
      measuredHeatmap(),
      size: _low,
      isNarrow: true,
    );

    expect(detailScroll(tester).pixels, 100);
  });

  testWidgets('with room to spare, the whole of it is in the middle, on a '
      'whole pixel', (tester) async {
    await pumpHeatmapDetail(
      tester,
      measuredHeatmap(),
      size: const Size(1886, 545),
    );

    final button = tester.getRect(detailPart('openBoard'));
    final lastRow = tester.getRect(detailPart('weekdayRow:6'));
    final above = button.top - 12;
    final below = 545 - 14 - lastRow.bottom;
    expect(button.top, button.top.roundToDouble());
    expect(above, moreOrLessEquals(below, epsilon: 1));
    expect(above, greaterThan(100));
  });
}
