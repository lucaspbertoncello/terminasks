import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_cells.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_drawing.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_motion.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_pointer.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_tip.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';

/// The days of a year, one cell for each, with one focus for all of them.
///
/// It tells about one day at a time: the one that the mouse entered or, when
/// the focus arrives or the open day changes with the focus here, the open one.
/// The last of them decides. The stretch that a click on that day would choose
/// is lit with it.
class HeatmapGrid extends StatefulWidget {
  /// Draws [cells] in the box of the grid of [geometry].
  const HeatmapGrid({
    required this.cells,
    required this.geometry,
    required this.entersInMotion,
    required this.focusNode,
    required this.onOpenDay,
    super.key,
  });

  /// The days.
  final HeatmapCells cells;

  /// Where each one goes in the map.
  final HeatmapGeometry geometry;

  /// Whether the days come in little by little when the grid appears.
  final bool entersInMotion;

  /// The focus of the grid.
  final FocusNode focusNode;

  /// Hears the day that was pressed, also the open one.
  final ValueChanged<Day> onOpenDay;

  @override
  State<HeatmapGrid> createState() => _HeatmapGridState();
}

class _HeatmapGridState extends State<HeatmapGrid>
    with TickerProviderStateMixin {
  late final HeatmapMotion _motion = HeatmapMotion(
    this,
    entersInMotion: widget.entersInMotion,
  );

  // The day that the tip tells about.
  Day? _told;

  // The day under the mouse, as it was heard.
  Day? _pointed;
  bool _hasFocus = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _motion.follow(widget.cells, TerminalTheme.of(context).motion);
  }

  @override
  void didUpdateWidget(HeatmapGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    _motion.follow(widget.cells, TerminalTheme.of(context).motion);
    final (cells, before) = (widget.cells, oldWidget.cells);
    final isSameDay = cells.open.day == before.open.day;
    if (isSameDay && cells.unit == before.unit) {
      return;
    }
    if (cells.year.year != before.year.year) {
      // The mouse is over another day now: it tells about it when it moves.
      _pointed = null;
      _told = null;
    }
    if (!isSameDay && _hasFocus) {
      _told = cells.open.day;
    }
    _motion.glow.show(_toldStretch);
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final HeatmapGrid(:cells, :geometry) = widget;
    final told = switch (_told) {
      final day? => cells.cellOf(day),
      null => null,
    };
    return TapRegion(
      // As in a browser: a click anywhere else takes the focus away.
      onTapOutside: (_) => widget.focusNode.unfocus(),
      child: Focus(
        focusNode: widget.focusNode,
        // The open day is the one that has it, for the screen reader.
        includeSemantics: false,
        onFocusChange: _hearFocus,
        onKeyEvent: _keepSpace,
        child: HeatmapPointer(
          geometry: geometry,
          onPoint: _point,
          onPress: _press,
          child: HeatmapTip(
            content: told == null
                ? null
                : (
                    text: told.text,
                    cell: geometry
                        .cellAt(told.column, told.row)
                        .shift(-geometry.grid.topLeft),
                  ),
            child: HeatmapDrawing(
              cells: cells,
              geometry: geometry,
              motion: _motion,
              hasFocus: _hasFocus,
              onPress: _press,
            ),
          ),
        ),
      ),
    );
  }

  HeatmapStretch? get _toldStretch => switch (_told) {
    final day? => widget.cells.stretchOf(day),
    null => null,
  };

  void _tell(Day? day) {
    setState(() => _told = day);
    _motion.glow.moveTo(_toldStretch, TerminalTheme.of(context).motion);
  }

  void _point(Day? day) {
    if (day != _pointed) {
      _pointed = day;
      _tell(day);
    }
  }

  void _press(Day day) {
    widget.focusNode.requestFocus();
    widget.onOpenDay(day);
  }

  void _hearFocus(bool hasFocus) {
    _hasFocus = hasFocus;
    _tell(hasFocus ? widget.cells.open.day : null);
  }

  /// Takes Space, which would go up to the keys of the app.
  KeyEventResult _keepSpace(FocusNode node, KeyEvent event) {
    return event.logicalKey == LogicalKeyboardKey.space
        ? KeyEventResult.handled
        : KeyEventResult.ignored;
  }
}
