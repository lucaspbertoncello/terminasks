import 'package:flutter/rendering.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';

/// What the screen reader finds in the grid of [geometry]: one button for each
/// day of [cells], and the open one as the chosen one and the one of the focus,
/// which is there when [hasFocus]. Acting on a day calls [onPress].
List<CustomPainterSemantics> heatmapCellsSemantics(
  HeatmapCells cells,
  HeatmapGeometry geometry, {
  required bool hasFocus,
  required ValueChanged<Day> onPress,
}) {
  final corner = geometry.grid.topLeft;
  return [
    for (final (index, cell) in cells.all.indexed)
      CustomPainterSemantics(
        rect: geometry.cellAt(cell.column, cell.row).shift(-corner),
        properties: SemanticsProperties(
          label: cell.text,
          textDirection: TextDirection.ltr,
          button: true,
          selected: cell.isOpen,
          focused: cell.isOpen ? hasFocus : null,
          onTap: () => onPress(cell.day),
          // Without it, a reader goes row by row: every Monday first.
          sortKey: OrdinalSortKey(index.toDouble()),
        ),
      ),
  ];
}
