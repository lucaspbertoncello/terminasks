import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../../../support/heatmap/measured_heatmap.dart';
import '../../../support/heatmap/shown_heatmap.dart';
import '../../../support/input/add_mouse.dart';
import '../../../support/input/focus_ring.dart';
import '../../../support/input/press_tab.dart';
import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_heatmap_map.dart';

void main() {
  // Today blinks: in a year without it, two photos differ only by the focus.
  final heatmap = measuredHeatmap(today: Day(2027, 1, 4));
  late FocusNode focus;
  setUp(() => focus = FocusNode());
  tearDown(() => focus.dispose());

  Future<void> pump(WidgetTester tester) {
    return pumpHeatmapMap(tester, heatmap, gridFocusNode: focus);
  }

  testWidgets('the grid is one stop of the Tab key, after the twelve months, '
      'with no ring', (tester) async {
    await pump(tester);
    for (var month = 1; month <= 12; month++) {
      await pressTab(tester);
      expect(focus.hasFocus, isFalse, reason: 'month $month');
    }

    await pressTab(tester);
    expect(focus.hasFocus, isTrue);
    expect(focusRing, findsNothing);

    await pressTab(tester);
    expect(focus.hasFocus, isFalse);
  });

  for (final (name, place) in [
    (
      'the ground',
      (WidgetTester tester) =>
          tester.getBottomLeft(heatmapGrid) + const Offset(0, 200),
    ),
    (
      'the name of a month',
      (WidgetTester tester) => tester.getCenter(heatmapMonth('2026-05')),
    ),
  ]) {
    testWidgets('a click on $name takes the focus away, with the tip and the '
        'light', (tester) async {
      await pump(tester);
      final before = await capturePng(tester);
      final mouse = await addMouse(tester);
      Future<void> clickAt(Offset place) async {
        await mouse.moveTo(place);
        await mouse.down(place);
        await mouse.up();
        await tester.pumpAndSettle();
      }

      await clickAt(cellInWindow(tester, measuredToday).center);
      expect(focus.hasFocus, isTrue);
      expect(heatmapTip, findsOne);
      expect(listEquals(await capturePng(tester), before), isFalse);

      await clickAt(place(tester));
      expect(focus.hasFocus, isFalse);
      expect(heatmapTip, findsNothing);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(listEquals(await capturePng(tester), before), isTrue);
    });
  }

  testWidgets('a click between two days keeps the focus', (tester) async {
    await pump(tester);
    focus.requestFocus();
    await tester.pump();

    final cell = cellInWindow(tester, Day(2026, 5, 13));
    await tester.tapAt(
      cell.centerRight + const Offset(1.5, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(focus.hasFocus, isTrue);
  });

  testWidgets('Space does nothing in the grid and stays there; the other keys '
      'go up', (tester) async {
    final opened = <Day>[];
    await pumpHeatmapMap(
      tester,
      heatmap,
      gridFocusNode: focus,
      onOpenDay: opened.add,
    );
    focus.requestFocus();
    await tester.pump();
    final heard = <LogicalKeyboardKey>[];
    focus.enclosingScope?.onKeyEvent = (_, event) {
      if (event is! KeyUpEvent) {
        heard.add(event.logicalKey);
      }
      return KeyEventResult.handled;
    };

    await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.space);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
    expect(heard, isEmpty);

    const others = [
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.escape,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
    ];
    for (final key in others) {
      await tester.sendKeyEvent(key);
    }
    expect(heard, others);
    expect(opened, isEmpty);
    expect(focus.hasFocus, isTrue);
  });
}
