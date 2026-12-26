import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/dragged_widths.dart';

const List<double> _week = [100, 100, 100, 200, 100, 100, 100];

void main() {
  test('the day on the left of the border takes what the other gives, and the '
      'rest stays', () {
    expect(draggedWidths(_week, border: 3, by: 30), [
      100,
      100,
      100,
      230,
      70,
      100,
      100,
    ]);
    expect(draggedWidths(_week, border: 0, by: -20), [
      80,
      120,
      100,
      200,
      100,
      100,
      100,
    ]);
  });

  for (final (by, left, right) in [(-500.0, 64, 236), (500.0, 236, 64)]) {
    test('dragged by $by, neither of the two gets below 64 px', () {
      final widths = draggedWidths(_week, border: 3, by: by);

      expect(widths.sublist(3, 5), [left, right]);
    });
  }

  test('a day that is already under 64 px may only grow', () {
    for (final (pair, narrowest, widest) in [
      ([50.0, 70.0], [50.0, 70.0], [56.0, 64.0]),
      ([70.0, 50.0], [64.0, 56.0], [70.0, 50.0]),
      ([50.1, 90.3], [50.1, 90.3], [76.4, 64.0]),
      // The sum of the two less one is not the other, to the last digit.
      ([50.1, 60.3], [50.1, 60.3], [50.1, 60.3]),
    ]) {
      for (final (by, dragged) in [(-30.0, narrowest), (30.0, widest)]) {
        final widths = draggedWidths(
          [...pair, 100, 100, 100, 100, 100],
          border: 0,
          by: by,
        );

        expect(widths[0], closeTo(dragged[0], 0.0001), reason: '$pair, $by');
        expect(widths[1], closeTo(dragged[1], 0.0001), reason: '$pair, $by');
      }
    }
  });
}
