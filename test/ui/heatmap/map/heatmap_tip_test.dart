import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/pump/pump_heatmap_map.dart';

final Day _may = Day(2026, 5, 13);
final Day _june = Day(2026, 6, 10);

void main() {
  final heatmap = measuredHeatmap();
  late FocusNode focus;
  setUp(() => focus = FocusNode());
  tearDown(() => focus.dispose());

  Future<TestGesture> pumpWithMouseAt(WidgetTester tester, Day day) async {
    await pumpHeatmapMap(tester, heatmap, gridFocusNode: focus);
    final mouse = await addMouse(tester);
    await mouse.moveTo(cellInWindow(tester, day).center);
    await tester.pump();
    return mouse;
  }

  testWidgets('it goes with the mouse from day to day, at once', (
    tester,
  ) async {
    final mouse = await pumpWithMouseAt(tester, _may);
    expect(textOfTip(tester), heatmap.textOf(_may));

    await mouse.moveTo(cellInWindow(tester, _june).center);
    await tester.pump();
    expect(textOfTip(tester), heatmap.textOf(_june));
  });

  testWidgets('it goes away between two days and outside the grid', (
    tester,
  ) async {
    final mouse = await pumpWithMouseAt(tester, _may);
    final cell = cellInWindow(tester, _may);

    for (final away in [const Offset(11.5, 0), const Offset(0, 300)]) {
      await mouse.moveTo(cell.center + away);
      await tester.pump();
      expect(heatmapTip, findsNothing, reason: '$away');
      await mouse.moveTo(cell.center);
      await tester.pump();
      expect(heatmapTip, findsOne);
    }
  });

  testWidgets('it goes with the mouse also while its button is down', (
    tester,
  ) async {
    final mouse = await pumpWithMouseAt(tester, _may);
    await mouse.down(cellInWindow(tester, _may).center);

    await mouse.moveTo(cellInWindow(tester, _june).center);
    await tester.pump();
    expect(textOfTip(tester), heatmap.textOf(_june));

    await mouse.up();
  });

  testWidgets('it is on the open day while the grid has the focus', (
    tester,
  ) async {
    await pumpHeatmapMap(tester, heatmap, gridFocusNode: focus);
    expect(heatmapTip, findsNothing);

    focus.requestFocus();
    await tester.pump();
    expect(textOfTip(tester), heatmap.textOf(measuredToday));

    // As the arrows of the keyboard do.
    final next = measuredHeatmap(openDay: _june);
    await pumpHeatmapMap(tester, next, gridFocusNode: focus);
    expect(textOfTip(tester), heatmap.textOf(_june));

    focus.unfocus();
    await tester.pump();
    expect(heatmapTip, findsNothing);
  });

  testWidgets('another open day does not take it from the mouse while the '
      'focus is elsewhere', (tester) async {
    await pumpWithMouseAt(tester, _may);

    final next = measuredHeatmap(openDay: _june);
    await pumpHeatmapMap(tester, next, gridFocusNode: focus);

    expect(textOfTip(tester), heatmap.textOf(_may));
  });

  testWidgets('between the mouse and the focus, the last one decides', (
    tester,
  ) async {
    final mouse = await pumpWithMouseAt(tester, _may);

    focus.requestFocus();
    await tester.pump();
    expect(textOfTip(tester), heatmap.textOf(measuredToday));
    // Still in the same day: the mouse entered nothing.
    await mouse.moveBy(const Offset(2, 2));
    await tester.pump();
    expect(textOfTip(tester), heatmap.textOf(measuredToday));

    await mouse.moveTo(cellInWindow(tester, _june).center);
    await tester.pump();
    expect(textOfTip(tester), heatmap.textOf(_june));
    await mouse.moveTo(Offset.zero);
    await tester.pump();
    expect(heatmapTip, findsNothing);

    final next = measuredHeatmap(openDay: _may);
    await pumpHeatmapMap(tester, next, gridFocusNode: focus);
    expect(textOfTip(tester), heatmap.textOf(_may));
    await mouse.moveTo(cellInWindow(tester, _june).center);
    focus.unfocus();
    await tester.pump();
    expect(heatmapTip, findsNothing);
  });

  testWidgets('after a click on another day, it is on that day', (
    tester,
  ) async {
    await pumpHeatmapMap(tester, heatmap, gridFocusNode: focus);
    await tester.tapAt(
      cellInWindow(tester, _may).center,
      kind: PointerDeviceKind.mouse,
    );

    final next = measuredHeatmap(openDay: _may);
    await pumpHeatmapMap(tester, next, gridFocusNode: focus);
    expect(textOfTip(tester), heatmap.textOf(_may));
  });

  testWidgets('it goes away with the year under a mouse that stays, and comes '
      'back when it moves', (tester) async {
    final mouse = await pumpWithMouseAt(tester, _may);

    final next = measuredHeatmap(openDay: Day(2027, 5, 13));
    await pumpHeatmapMap(tester, next, gridFocusNode: focus);
    expect(heatmapTip, findsNothing);
    await tester.pump();
    expect(heatmapTip, findsNothing);

    await pumpHeatmapMap(tester, heatmap, gridFocusNode: focus);
    expect(heatmapTip, findsNothing);
    await mouse.moveBy(const Offset(1, 0));
    await tester.pump();
    expect(textOfTip(tester), heatmap.textOf(_may));
  });

  testWidgets('with the focus in the grid, another year takes it to the open '
      'day', (tester) async {
    await pumpWithMouseAt(tester, _may);
    focus.requestFocus();
    await tester.pump();

    final day = Day(2025, 12, 28);
    final before = measuredHeatmap(openDay: day);
    await pumpHeatmapMap(tester, before, gridFocusNode: focus);

    expect(textOfTip(tester), before.textOf(day));
  });
}
