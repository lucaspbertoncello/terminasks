import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/popover/popover_placement.dart';

// 150 px stay below it, less the gap of 6 and the 8 of the edge, and 380 above.
const Rect _low = Rect.fromLTWH(100, 394, 120, 36);

void main() {
  test('with the room it needs below, it opens there, however high it is', () {
    final place = _place(height: 200, roomNeeded: 156);

    expect((place.top, place.bottom), (436, 592));
  });

  test('without the room it needs below, it opens above, however low it is, '
      'and stands on the gap', () {
    final place = _place(height: 40, roomNeeded: 157);

    expect((place.top, place.bottom), (348, 388));
  });

  test('without the room it needs, it stays below when there is no more of it '
      'above', () {
    final place = popoverRect(
      anchor: const Rect.fromLTWH(100, 200, 120, 36),
      content: const Size(230, 40),
      window: const Size(1000, 600),
      gap: 6,
      minWidth: 0,
      mayOpenUpwards: true,
      roomNeeded: 900,
    );

    expect((place.top, place.bottom), (242, 282));
  });

  test('one that may not open upwards ignores the room it needs', () {
    final place = _place(height: 40, roomNeeded: 900, mayOpenUpwards: false);

    expect((place.top, place.bottom), (436, 476));
  });

  test('it keeps the side that it already took', () {
    expect(_place(height: 40, roomNeeded: 0, isAbove: true).bottom, 388);
    expect(_place(height: 40, roomNeeded: 900, isAbove: false).top, 436);
  });

  test('it starts the indent inside its owner', () {
    expect(_place(height: 40, indent: 4).left, 104);
  });

  test('the indent does not take it nearer to the side of the window', () {
    final place = popoverRect(
      anchor: const Rect.fromLTWH(760, 200, 60, 36),
      content: const Size(230, 40),
      window: const Size(1000, 600),
      gap: 6,
      indent: 4,
      minWidth: 0,
      mayOpenUpwards: false,
    );

    expect(place.right, 992);
  });
}

Rect _place({
  required double height,
  double? roomNeeded,
  double indent = 0,
  bool mayOpenUpwards = true,
  bool? isAbove,
}) {
  return popoverRect(
    anchor: _low,
    content: Size(230, height),
    window: const Size(1000, 600),
    gap: 6,
    minWidth: 0,
    mayOpenUpwards: mayOpenUpwards,
    roomNeeded: roomNeeded,
    indent: indent,
    isAbove: isAbove,
  );
}
