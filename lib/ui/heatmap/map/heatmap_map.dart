import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/calendar_names.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/heatmap/heatmap.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_grid.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_month.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// The year of the heatmap: a cell for each day, in columns of weeks, with the
/// months above and the days of the week on the left.
///
/// It takes the whole width that it is given, and has its own height.
class HeatmapMap extends StatefulWidget {
  /// Draws the year of [heatmap].
  const HeatmapMap({
    required this.heatmap,
    required this.entersInMotion,
    required this.gridFocusNode,
    required this.onChooseMonth,
    required this.onOpenDay,
    super.key,
  });

  /// What is drawn.
  final Heatmap heatmap;

  /// Whether the days come in little by little when the map appears. Only then
  /// does it count: changed later, it neither starts nor stops anything.
  final bool entersInMotion;

  /// The focus of the days, which are one stop of the keyboard.
  final FocusNode gridFocusNode;

  /// Hears the first day of the month whose name was pressed, also of the one
  /// that is open.
  final ValueChanged<Day> onChooseMonth;

  /// Hears the day that was pressed, also the one that is open.
  final ValueChanged<Day> onOpenDay;

  @override
  State<HeatmapMap> createState() => _HeatmapMapState();
}

class _HeatmapMapState extends State<HeatmapMap> {
  // Kept from one drawing to the next: the year is read only when it changes.
  late HeatmapCells _cells = HeatmapCells.of(widget.heatmap);

  @override
  void didUpdateWidget(HeatmapMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(widget.heatmap, oldWidget.heatmap)) {
      _cells = HeatmapCells.of(widget.heatmap);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics) = TerminalTheme.of(context);
    return LayoutBuilder(
      builder: (_, constraints) {
        final geometry = HeatmapGeometry.of(
          _cells.year,
          width: constraints.maxWidth,
          metrics: metrics,
        );
        return Container(
          key: const ValueKey('map'),
          height: geometry.height,
          foregroundDecoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: colors.line, width: metrics.hairline),
            ),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (:first, :column, :isOpen) in _cells.months)
                Positioned(
                  key: ValueKey('month:${first.code.substring(0, 7)}'),
                  left:
                      geometry.columnLeft(column) -
                      metrics.snap(HeatmapMonth.sideRoom),
                  top: geometry.monthsTop,
                  child: HeatmapMonth(
                    first: first,
                    isOpen: isOpen,
                    onChoose: widget.onChooseMonth,
                  ),
                ),
              for (final (index, row) in _Weekday.rows.indexed)
                Positioned.fromRect(
                  key: ValueKey('weekday:$index'),
                  rect: geometry.weekdayAt(row),
                  child: _Weekday(
                    row,
                    lineTop:
                        geometry.weekdayLineTop(row) - geometry.rowTop(row),
                  ),
                ),
              Positioned.fromRect(
                key: const ValueKey('grid'),
                rect: geometry.grid,
                child: HeatmapGrid(
                  cells: _cells,
                  geometry: geometry,
                  entersInMotion: widget.entersInMotion,
                  focusNode: widget.gridFocusNode,
                  onOpenDay: widget.onOpenDay,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The name of a weekday beside its row. Each day already says it to the screen
/// reader.
class _Weekday extends StatelessWidget {
  const _Weekday(this.row, {required this.lineTop});

  /// The rows that have a name.
  static const List<int> rows = [0, 2, 4, 6];

  // From 0, Monday.
  final int row;

  // Where its line starts, from the top of the row: above it in a small cell.
  final double lineTop;

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :typography) = TerminalTheme.of(context);
    return ExcludeSemantics(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: lineTop,
            child: Text(
              weekdayShort(DateTime.monday + row),
              softWrap: false,
              style: typography.small.copyWith(color: colors.fg3),
            ),
          ),
        ],
      ),
    );
  }
}
