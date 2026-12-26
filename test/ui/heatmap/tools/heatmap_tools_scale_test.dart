import 'package:flutter_test/flutter_test.dart';

import '../../../support/pump/pump_heatmap_tools.dart';

// What the bar paints, or writes in the middle of a height.
const List<String> _boxes = [
  'previousYear',
  'year',
  'nextYear',
  'measureLabel',
  'measure:done',
  'measure:hours',
  'measure:rate',
  'unitLabel',
  'unit:day',
  'unit:week',
  'unit:month',
  'unit:year',
  'categories',
  'level:0',
  'level:1',
  'level:2',
  'level:3',
  'level:4',
];

void main() {
  testWidgets('at 125%, the widths add up as they are, as today, and no '
      'rounding adds up along the bar', (tester) async {
    await pumpHeatmapTools(tester, pixelRatio: 1.25);
    double width(String part) => tester.getSize(toolsPart(part)).width;
    double left(String part) => tester.getTopLeft(toolsPart(part)).dx;

    expect(width('measures'), moreOrLessEquals(216.02, epsilon: 1));
    expect(width('units'), moreOrLessEquals(197.03, epsilon: 1));
    expect(left('categories'), moreOrLessEquals(750.05, epsilon: 1));
    expect(width('legend'), moreOrLessEquals(176.2, epsilon: 1));
    // After `menos` and its 10 px, one square every 18.
    for (var level = 0; level < 5; level++) {
      expect(
        left('level:$level') - left('legend'),
        moreOrLessEquals(49 + 18.0 * level, epsilon: 1),
        reason: 'level $level',
      );
    }
  });

  testWidgets('at 125%, it is still one line where the five groups fit', (
    tester,
  ) async {
    await pumpHeatmapTools(tester, width: 1130, pixelRatio: 1.25);

    expect(tester.getSize(toolsPart('tools')).height, moreOrLessEquals(40));
  });

  for (final ratio in [1.25, 1.5]) {
    testWidgets('at ${ratio}x, every side of what is in the bar is on a whole '
        'physical pixel', (tester) async {
      await pumpHeatmapTools(tester, pixelRatio: ratio);

      for (final part in _boxes) {
        final rect = tester.getRect(toolsPart(part));
        for (final side in [rect.left, rect.top, rect.right, rect.bottom]) {
          expect(
            side * ratio,
            moreOrLessEquals((side * ratio).roundToDouble(), epsilon: 1e-6),
            reason: part,
          );
        }
      }
    });
  }
}
