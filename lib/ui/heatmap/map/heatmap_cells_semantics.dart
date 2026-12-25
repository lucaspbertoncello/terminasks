import 'package:flutter/rendering.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';

/// What the screen reader finds in the grid of [geometry]: one button for each
/// day of [cells], and the open one as the chosen one.
List<CustomPainterSemantics> heatmapCellsSemantics(
  HeatmapCells cells,
  HeatmapGeometry geometry,
) {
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
          // Without it, a reader goes row by row: every Monday first.
          sortKey: OrdinalSortKey(index.toDouble()),
        ),
      ),
  ];
}
