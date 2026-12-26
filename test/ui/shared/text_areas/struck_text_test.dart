import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/pixels/capture_pixels.dart';
import '../../../support/pump/pump_text_areas.dart';

const Color _red = Color(0xFFFF0000);
const TextStyle _struck = TextStyle(
  decoration: TextDecoration.lineThrough,
  decorationColor: _red,
);

/// The rows of the column [x] with the line across the letters. Nothing else may
/// be there: it is in a space.
Future<List<int>> _crossedRows(WidgetTester tester, int x) async {
  final column = (await capturePixels(tester)).column(x);
  expect({areasGround, _red}.containsAll(column), isTrue);
  return [
    for (final (row, color) in column.indexed)
      if (color == _red) row,
  ];
}

void main() {
  testWidgets('a struck stretch has the line across it of a title, on each '
      'line it takes, and the others have none', (tester) async {
    await pumpTextAreas(tester, const [
      TextSpan(text: 'a a '),
      TextSpan(text: 'b b c c d d', style: _struck),
    ]);

    // `a a b b c ` and `c d d`.
    expect(await _crossedRows(tester, 13), [35]);
    expect(await _crossedRows(tester, 31), [35]);
    expect(await _crossedRows(tester, 49), [11]);
    expect(await _crossedRows(tester, 67), [11]);
  });

  testWidgets(
    'without a color of its own, the line has the one of the letters',
    (tester) async {
      await pumpTextAreas(tester, const [
        TextSpan(
          text: 'H H',
          style: TextStyle(color: _red, decoration: TextDecoration.lineThrough),
        ),
      ]);

      expect(await _crossedRows(tester, 13), [11]);
    },
  );

  testWidgets('at 150% the line fills whole rows', (tester) async {
    await pumpTextAreas(tester, const [
      TextSpan(text: 'H H', style: _struck),
    ], pixelRatio: 1.5);

    expect(await _crossedRows(tester, 20), hasLength(2));
  });
}
