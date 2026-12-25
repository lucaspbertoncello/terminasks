import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/pump/pump_heatmap_map.dart';

// A Wednesday, with a day of the same month on each side of it.
final Day _day = Day(2026, 5, 13);

MouseCursor? _cursor() {
  return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
}

void main() {
  final heatmap = measuredHeatmap();
  late List<Day> opened;
  setUp(() => opened = []);

  Future<void> pump(WidgetTester tester, {FocusNode? focus}) {
    return pumpHeatmapMap(
      tester,
      heatmap,
      onOpenDay: opened.add,
      gridFocusNode: focus,
    );
  }

  testWidgets('a click on a day tells it, also on the open one', (
    tester,
  ) async {
    await pump(tester);

    for (final day in [_day, measuredToday]) {
      await tester.tapAt(
        cellInWindow(tester, day).center,
        kind: PointerDeviceKind.mouse,
      );
    }

    expect(opened, [_day, measuredToday]);
  });

  testWidgets('the grid gets the focus from a click', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pump(tester, focus: focus);

    await tester.tapAt(
      cellInWindow(tester, _day).center,
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(focus.hasFocus, isTrue);
  });

  testWidgets('a press that ends in another day, or between two, is nothing', (
    tester,
  ) async {
    await pump(tester);
    final cell = cellInWindow(tester, _day);
    final mouse = await addMouse(tester);

    for (final end in [
      cellInWindow(tester, _day.addDays(1)).center,
      cell.centerRight + const Offset(1.5, 0),
    ]) {
      await mouse.moveTo(cell.center);
      await mouse.down(cell.center);
      await mouse.moveTo(end);
      await mouse.up();
    }
    expect(opened, isEmpty);

    await mouse.moveTo(cell.center);
    await mouse.down(cell.center);
    await mouse.up();
    expect(opened, [_day]);
  });

  testWidgets('a press that goes away and comes back counts', (tester) async {
    await pump(tester);
    final cell = cellInWindow(tester, _day);
    final mouse = await addMouse(tester);

    await mouse.moveTo(cell.center);
    await mouse.down(cell.center);
    await mouse.moveTo(cell.center + const Offset(300, 200));
    await mouse.moveTo(cell.topLeft + const Offset(1, 1));
    await mouse.up();

    expect(opened, [_day]);
  });

  testWidgets('a button still down when the map goes away is nothing', (
    tester,
  ) async {
    await pump(tester);
    final place = cellInWindow(tester, _day).center;
    final mouse = await addMouse(tester);
    await mouse.moveTo(place);
    await mouse.down(place);
    await tester.pumpWidget(const SizedBox());

    await mouse.moveTo(place + const Offset(1, 1));
    await mouse.up();

    expect(tester.takeException(), isNull);
    expect(opened, isEmpty);
  });

  testWidgets('nothing is pressed between two days, before the first one nor '
      'with the other button', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pump(tester, focus: focus);
    final cell = cellInWindow(tester, _day);

    for (final (place, buttons) in [
      (cell.centerRight + const Offset(1.5, 0), kPrimaryButton),
      (cell.bottomCenter + const Offset(0, 1.5), kPrimaryButton),
      // The Monday before the 1st of January, a Thursday.
      (tester.getTopLeft(heatmapGrid) + const Offset(10, 10), kPrimaryButton),
      (cell.center, kSecondaryButton),
    ]) {
      await tester.tapAt(
        place,
        kind: PointerDeviceKind.mouse,
        buttons: buttons,
      );
      await tester.pump();
    }

    expect(opened, isEmpty);
    expect(focus.hasFocus, isFalse);

    await tester.tapAt(cell.center, kind: PointerDeviceKind.mouse);
    expect(opened, [_day]);
  });

  testWidgets('the mouse is a hand only over a day', (tester) async {
    await pump(tester);
    final cell = cellInWindow(tester, _day);
    final mouse = await addMouse(tester);

    for (final (place, cursor) in [
      (cell.center, SystemMouseCursors.click),
      (cell.centerRight + const Offset(1.5, 0), SystemMouseCursors.basic),
      (cell.centerRight + const Offset(5, 0), SystemMouseCursors.click),
      (cell.bottomCenter + const Offset(0, 300), SystemMouseCursors.basic),
      (cell.center, SystemMouseCursors.click),
    ]) {
      await mouse.moveTo(place);
      await tester.pump();
      expect(_cursor(), cursor, reason: '$place');
    }
  });
}
