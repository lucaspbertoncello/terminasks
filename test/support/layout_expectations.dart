import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import 'oracle.dart';

/// Expects what is keyed with each name of [pieces] to be at most 1 px from
/// where today's app draws it in [tone].
void expectWhereItIsToday(WidgetTester tester, Tone tone, List<String> pieces) {
  final today = oracleLayout(tone);
  for (final name in pieces) {
    expect(
      tester.getRect(find.byKey(ValueKey(name))),
      rectMoreOrLessEquals(today[name] ?? Rect.zero, epsilon: 1),
      reason: name,
    );
  }
}

/// Expects every side of [boxes] to fall on a whole physical pixel of a screen
/// with [pixelRatio] of them in each logical one.
void expectWholePixels(List<Rect> boxes, double pixelRatio) {
  for (final box in boxes) {
    for (final side in [box.left, box.top, box.right, box.bottom]) {
      final physical = side * pixelRatio;
      expect(
        physical,
        moreOrLessEquals(physical.roundToDouble()),
        reason: '$box',
      );
    }
  }
}
