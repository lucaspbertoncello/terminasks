import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/agenda/dragged_widths.dart';
import 'package:terminasks/ui/agenda/resize/size_drag.dart';
import 'package:terminasks/ui/agenda/resize/size_grip.dart';
import 'package:terminasks/ui/theme/terminal_theme.dart';
import 'package:terminasks/ui/theme/terminal_theme_data.dart';

/// Draws the grip of the border after the day number [border], between days that
/// have [edges].
typedef DayWidthGripBuilder = Widget Function(int border, List<double> edges);

/// The border between two days, by which one takes from the width of the other.
///
/// It is wider than the line that is there, to be found by the mouse, and
/// lights it up. It takes the size that it is given.
class DayWidthGrip extends StatefulWidget {
  /// Creates the grip of the border after the day number [border].
  const DayWidthGrip({
    required this.border,
    required this.edges,
    required this.onDayWidths,
    required this.onStart,
    required this.onEnd,
    super.key,
  });

  /// How wide it is.
  static const double width = 9;

  /// How much of it is before the line between the days.
  static const double beforeLine = 4;

  /// The number of the day on its left, from 0, Monday.
  final int border;

  /// The edges of the seven days.
  final List<double> edges;

  /// What a drag does, with the pixels of the seven days.
  final ValueChanged<List<double>> onDayWidths;

  /// What the start of a drag does.
  final SizeDragStart onStart;

  /// What the end of a drag does.
  final SizeDragEnd onEnd;

  @override
  State<DayWidthGrip> createState() => _DayWidthGripState();
}

class _DayWidthGripState extends State<DayWidthGrip> {
  static const double _line = 1.5;

  // A hand that trembles does not change the width.
  static const double _leastChange = 1;

  List<double> _before = const [];
  List<double> _now = const [];

  @override
  Widget build(BuildContext context) {
    final TerminalThemeData(:colors, :metrics, :motion) = TerminalTheme.of(
      context,
    );
    return SizeGrip(
      cursor: SystemMouseCursors.resizeColumn,
      takesPen: true,
      onStart: _start,
      onMove: _move,
      onEnd: _end,
      builder: ({required isLit}) => Stack(
        children: [
          Positioned(
            left: metrics.snap(DayWidthGrip.beforeLine),
            top: 0,
            bottom: 0,
            width: metrics.snap(_line),
            child: AnimatedOpacity(
              opacity: isLit ? 1 : 0,
              duration: motion.gripIn,
              curve: motion.soft,
              child: ColoredBox(color: colors.accent),
            ),
          ),
        ],
      ),
    );
  }

  bool _start(MouseCursor cursor) {
    if (!widget.onStart(cursor)) {
      return false;
    }
    final edges = widget.edges;
    _now = _before = [
      for (var day = 0; day < edges.length - 1; day++)
        edges[day + 1] - edges[day],
    ];
    return true;
  }

  void _move(Offset way) {
    _now = draggedWidths(_before, border: widget.border, by: way.dx);
    widget.onDayWidths(_now);
  }

  void _end() {
    // What one of the two days gained the other gave.
    final change = _now[widget.border] - _before[widget.border];
    widget.onEnd(hasChanged: change.abs() > _leastChange);
  }
}
