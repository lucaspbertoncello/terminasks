import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/board/filter_facet.dart';

import '../../../support/input/scroll_with_two_fingers.dart';
import '../../../support/input/turn_wheel.dart';
import '../../../support/pump/pump_filter_bar.dart';
import '../../../support/pump/pump_narrow_filter_bar.dart';

Rect _rectOf(WidgetTester tester, String name) {
  return tester.getRect(filterPart(name));
}

double _left(WidgetTester tester) => _rectOf(tester, 'filterLabel').left;

void main() {
  testWidgets('the wheel, with no Shift, rolls sideways a line that does not '
      'fit, with no scrollbar', (tester) async {
    await pumpNarrowFilterBar(tester);
    final status = tester.getRect(filterButton(FilterFacet.status));

    await turnWheel(tester, onNarrowBar, const Offset(0, 40));

    expect(
      tester.getRect(filterButton(FilterFacet.status)),
      status.shift(const Offset(-40, 0)),
    );
    expect(find.byType(RawScrollbar), findsNothing);
    expect(filterPart('scrollbar'), findsNothing);
  });

  testWidgets('a wheel that goes sideways, and Shift with the wheel, roll it '
      'too', (tester) async {
    await pumpNarrowFilterBar(tester);

    await turnWheel(tester, onNarrowBar, const Offset(30, 0));
    expect(_left(tester), 16 - 30);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await turnWheel(tester, onNarrowBar, const Offset(0, 20));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    expect(_left(tester), 16 - 50);
  });

  testWidgets('two fingers roll it', (tester) async {
    await pumpNarrowFilterBar(tester);

    await scrollWithTwoFingers(tester, onNarrowBar, pan: const Offset(-90, 0));
    await tester.pumpAndSettle();

    expect(_left(tester), lessThan(16));
  });

  testWidgets('it rolls up to its ends, where there is room for the ring, and '
      'not at all when it fits', (tester) async {
    await pumpNarrowFilterBar(tester);

    await turnWheel(tester, onNarrowBar, const Offset(0, 2000));
    expect(_rectOf(tester, 'filterCount').right, narrowRoomEnd - 4);
    await turnWheel(tester, onNarrowBar, const Offset(0, -2000));
    expect(_left(tester), 16);

    await pumpFilterBar(tester);
    await turnWheel(tester, onNarrowBar, const Offset(0, 40));

    expect(_left(tester), 16);
  });

  testWidgets('the wheel stops it on a whole pixel', (tester) async {
    const ratio = 1.75;
    await pumpNarrowFilterBar(tester, pixelRatio: ratio);
    final from = _left(tester);

    await turnWheel(tester, onNarrowBar, const Offset(0, 10));

    final moved = (from - _left(tester)) * ratio;
    expect(moved, moreOrLessEquals(18, epsilon: 0.01));
  });

  // These two go through the scroll of Flutter, and not through the wheel that
  // the line hears.
  testWidgets('a wheel that goes sideways stops it on a whole pixel too', (
    tester,
  ) async {
    const ratio = 1.75;
    await pumpNarrowFilterBar(tester, pixelRatio: ratio);
    final from = _left(tester);

    await turnWheel(tester, onNarrowBar, const Offset(10, 0));
    await tester.pumpAndSettle();

    final moved = (from - _left(tester)) * ratio;
    expect(moved, moreOrLessEquals(18, epsilon: 0.01));
  });

  testWidgets('two fingers stop it on a whole pixel', (tester) async {
    const ratio = 1.75;
    await pumpNarrowFilterBar(tester, pixelRatio: ratio);
    final from = _left(tester);

    await scrollWithTwoFingers(tester, onNarrowBar, pan: const Offset(-50, 0));
    await tester.pumpAndSettle();

    final moved = (from - _left(tester)) * ratio;
    expect(moved, greaterThan(0));
    expect(moved, moreOrLessEquals(moved.roundToDouble(), epsilon: 0.01));
  });
}
