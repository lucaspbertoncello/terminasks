import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells_painter.dart';

/// The sides of a cell in pixels of the screen: the first one inside it, and
/// the first one past it.
typedef PhysicalCell = ({int left, int top, int right, int bottom});

/// The cells of the days on the screen.
final Finder heatmapGrid = find.byKey(const ValueKey('grid'));

/// What tells about a day, over its cell.
final Finder heatmapTip = find.byKey(const ValueKey('tip'));

/// The name of the month with this [code], as `2026-05`.
Finder heatmapMonth(String code) => find.byKey(ValueKey('month:$code'));

/// The drawing of the cells, without the mark of today over them.
final Finder heatmapCells = find.descendant(
  of: heatmapGrid,
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is HeatmapCellsPainter,
  ),
);

/// What paints the cells on the screen.
HeatmapCellsPainter shownCells(WidgetTester tester) {
  final paint = tester.widget<CustomPaint>(heatmapCells);
  return switch (paint.painter) {
    final HeatmapCellsPainter painter => painter,
    final other => throw StateError('$other does not paint the cells'),
  };
}

/// Where the cell of [day] is on a screen of [pixelRatio].
PhysicalCell physicalCellOf(
  WidgetTester tester,
  Day day, {
  double pixelRatio = 1,
}) {
  final cell = shownCells(tester).geometry.cellOf(day);
  return (
    left: (cell.left * pixelRatio).round(),
    top: (cell.top * pixelRatio).round(),
    right: (cell.right * pixelRatio).round(),
    bottom: (cell.bottom * pixelRatio).round(),
  );
}

/// Where the cell of [day] is in the window.
Rect cellInWindow(WidgetTester tester, Day day) {
  final geometry = shownCells(tester).geometry;
  return geometry
      .cellOf(day)
      .shift(tester.getTopLeft(heatmapGrid) - geometry.grid.topLeft);
}

/// What the tip says, or null while there is none.
String? textOfTip(WidgetTester tester) {
  final text = find.descendant(of: heatmapTip, matching: find.byType(Text));
  return tester.widgetList<Text>(text).singleOrNull?.data;
}
