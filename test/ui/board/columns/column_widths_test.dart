import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/app_font.dart';
import 'package:terminasks/ui/board/columns/column_widths.dart';
import 'package:terminasks/ui/theme/terminal_metrics.dart';
import 'package:terminasks/ui/theme/terminal_typography.dart';

import '../../../support/oracle/layout_expectations.dart';

void main() {
  for (final (:available, :count, :width) in [
    (available: 1888.0, count: 4, width: 460.0),
    (available: 1888.0, count: 3, width: 618.67),
    // The least and the most.
    (available: 948.0, count: 4, width: 248.0),
    (available: 1888.0, count: 2, width: 640.0),
    (available: 1888.0, count: 1, width: 640.0),
  ]) {
    test('each of $count columns in $available is $width wide', () {
      expect(
        columnWidth(available: available, count: count),
        closeTo(width, 0.005),
      );
    });
  }

  for (final (available, count, isNarrow) in [
    (1472.0, 4, isTrue),
    (1472.1, 4, isFalse),
    (1472.0, 3, isFalse),
  ]) {
    test(
      '$count columns in $available have ${isNarrow == isTrue ? 'only the '
                'arrow' : 'the words'} on the buttons',
      () {
        expect(hasNarrowCards(available: available, count: count), isNarrow);
      },
    );
  }

  for (final pixelRatio in [1.0, 1.25, 1.5]) {
    test('the columns start and end on whole pixels at $pixelRatio', () {
      final available = 1888 / pixelRatio;
      final places = _places(available, 3, pixelRatio);

      expectWholePixels([
        for (final (:left, :right) in places) Rect.fromLTRB(left, 0, right, 0),
      ], pixelRatio);
      expect(places.first.left, 0);
      expect(places.last.right, moreOrLessEquals(available));
    });
  }

  test('columns that do not fit go past the end of the room', () {
    expect(_places(948, 4, 1).last, (left: 792.0, right: 1040.0));
  });

  test('no column has no place', () {
    expect(_places(1888, 0, 1), isEmpty);
  });
}

List<({double left, double right})> _places(
  double available,
  int count,
  double pixelRatio,
) {
  return columnPlaces(
    available: available,
    count: count,
    metrics: TerminalMetrics(
      pixelRatio: pixelRatio,
      typography: TerminalTypography(font: AppFont.geist),
    ),
  );
}
