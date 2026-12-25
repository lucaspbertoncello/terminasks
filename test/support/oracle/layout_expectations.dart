import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import 'oracle.dart';

/// Expects what is keyed with each name of [pieces] to be at most 1 px from
/// where today's app draws it in [tone], and at most 1 px larger or smaller.
void expectWhereItIsToday(WidgetTester tester, Tone tone, List<String> pieces) {
  final today = oracleLayout(tone);
  for (final name in pieces) {
    final box = tester.getRect(find.byKey(ValueKey(name)));
    final boxToday = today[name] ?? Rect.zero;
    expect(box, rectMoreOrLessEquals(boxToday, epsilon: 1), reason: name);
    // With each side 1 px away, it could still be 2 px larger.
    expect(
      box.width,
      moreOrLessEquals(boxToday.width, epsilon: 1),
      reason: 'width of $name',
    );
    expect(
      box.height,
      moreOrLessEquals(boxToday.height, epsilon: 1),
      reason: 'height of $name',
    );
  }
}

/// Expects every side of [boxes] to fall on a whole physical pixel of a screen
/// with [pixelRatio] of them in each logical one.
///
/// A box with the width of its letters is not the same in every system: each
/// letter may be 0.0002 px wider or narrower.
void expectWholePixels(List<Rect> boxes, double pixelRatio) {
  for (final box in boxes) {
    for (final side in [box.left, box.top, box.right, box.bottom]) {
      final physical = side * pixelRatio;
      expect(
        physical,
        moreOrLessEquals(physical.roundToDouble(), epsilon: 0.02),
        reason: '$box',
      );
    }
  }
}
