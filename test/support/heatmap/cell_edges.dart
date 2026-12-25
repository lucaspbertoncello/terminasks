import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';

import '../pixels/capture_pixels.dart';
import '../pixels/compare_colors.dart';
import 'shown_heatmap.dart';

/// The two pixels at each side of [cell], in its middle: the outer one and the
/// one inside it.
List<(Color, Color)> edgesOf(ScreenPixels photo, PhysicalCell cell) {
  final (:left, :top, :right, :bottom) = cell;
  final (x, y) = ((left + right) ~/ 2, (top + bottom) ~/ 2);
  return [
    (photo.at(left, y), photo.at(left + 1, y)),
    (photo.at(right - 1, y), photo.at(right - 2, y)),
    (photo.at(x, top), photo.at(x, top + 1)),
    (photo.at(x, bottom - 1), photo.at(x, bottom - 2)),
  ];
}

/// Expects the cell of [day] to have [line] at its four sides and [ground]
/// inside.
Future<void> expectCell(
  WidgetTester tester,
  Day day, {
  required Color line,
  required Color ground,
}) async {
  final photo = await capturePixels(tester);
  for (final (outer, inner) in edgesOf(photo, physicalCellOf(tester, day))) {
    expect(isCloseColor(outer, line, 1), isTrue, reason: '$day: $outer');
    expect(isCloseColor(inner, ground, 1), isTrue, reason: '$day: $inner');
  }
}
