import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heat_measure.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells_painter.dart';

import '../support/heatmap/cell_edges.dart';
import '../support/heatmap/heatmap_keys.dart';
import '../support/heatmap/midnight_heatmap.dart';
import '../support/heatmap/shown_heatmap.dart';
import '../support/motion/last_minute.dart';
import '../support/pixels/capture_pixels.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_heatmap.dart';

final Day _before = Day(2026, 12, 23);
final Day _last = Day(2026, 12, 24);
final Day _next = Day(2026, 12, 25);

/// What the map says of [day].
String? _saidOf(WidgetTester tester, Day day) {
  return heatmapOnScreen(tester)?.textOf(day);
}

void main() {
  testWidgets('at midnight the map goes on to the new day, which comes out of '
      'the future, and the day that is over keeps only what is done', (
    tester,
  ) async {
    // By this measure: what is done does not change that color.
    final (container, clock) = await pumpBeforeMidnight(
      tester,
      measure: HeatMeasure.rate,
    );
    final days = [_before, _last, _next];
    final HeatmapCellsPainter(:levels, :outline, :window) = shownCells(tester);
    expect(_saidOf(tester, _last), startsWith('qui 24 dez · 4 feitas de 17'));
    await expectCell(tester, _last, line: levels[1], ground: levels[1]);
    await expectCell(tester, _next, line: outline, ground: window);
    await expectOpenAndToday(tester, days, open: _last, marked: _last);

    await turnTo(tester, clock, midnight);

    expect(container.openCode, _next.code);
    expect(_saidOf(tester, _last), startsWith('qui 24 dez · 4 feitas de 8'));
    await expectCell(tester, _last, line: levels[2], ground: levels[2]);
    await expectCell(tester, _next, line: levels[0], ground: levels[0]);
    await expectOpenAndToday(tester, days, open: _next, marked: _next);
    await letNoticesLeave(tester);
  }, variant: onWindows);

  testWidgets('another day that is open at midnight stays open, with the focus '
      'and the tip on it, and only today goes on', (tester) async {
    final (container, clock) = await pumpBeforeMidnight(tester);
    await pressInApp(tester, presses(LogicalKeyboardKey.arrowUp));
    final days = [_before, _last, _next];
    final text = _saidOf(tester, _before);
    expect(textOfTip(tester), text);
    await expectOpenAndToday(tester, days, open: _before, marked: _last);
    expect(titleOfDetail(tester), 'dezembro de 2026');
    expect(statOfDetail(tester, 0), 'feitas 42 de 88');
    expect(statOfDetail(tester, 1), 'conclusão 48%');

    await turnTo(tester, clock, midnight);

    expect(container.openCode, _before.code);
    expect(isOnMap(tester), isTrue);
    expect(textOfTip(tester), text);
    await expectOpenAndToday(tester, days, open: _before, marked: _next);
    // Its sides are lit by the focus, as the ones of the whole month.
    final cell = physicalCellOf(tester, _next);
    for (final (_, inner) in edgesOf(await capturePixels(tester), cell)) {
      expect(inner, shownCells(tester).levels.first);
    }
    expect(titleOfDetail(tester), 'dezembro de 2026');
    expect(statOfDetail(tester, 0), 'feitas 42 de 93');
    expect(statOfDetail(tester, 1), 'conclusão 45%');
    await letNoticesLeave(tester);
  }, variant: onWindows);
}
