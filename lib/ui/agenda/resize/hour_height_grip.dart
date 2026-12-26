import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/resize/size_drag.dart';
import 'package:terminasks/ui/agenda/resize/size_grip.dart';

/// The column of the hours, by which they are made taller or shorter: 1 px for
/// each 3 px that the mouse goes down or up. A pen does not drag them.
class HourHeightGrip extends StatefulWidget {
  /// Creates the grip of hours of [hourHeight] pixels.
  const HourHeightGrip({
    required this.hourHeight,
    required this.onHourHeight,
    required this.onStart,
    required this.onEnd,
    required this.builder,
    super.key,
  });

  /// The pixels of each hour.
  final int hourHeight;

  /// What a drag does, with the pixels that each hour should have.
  final ValueChanged<double> onHourHeight;

  /// What the start of a drag does.
  final SizeDragStart onStart;

  /// What the end of a drag does.
  final SizeDragEnd onEnd;

  /// Draws the column, which is lit with the mouse on it and while it is
  /// dragged.
  final Widget Function({required bool isLit}) builder;

  @override
  State<HourHeightGrip> createState() => _HourHeightGripState();
}

class _HourHeightGripState extends State<HourHeightGrip> {
  static const double _mousePixels = 3;

  int _before = 0;
  double _now = 0;

  @override
  Widget build(BuildContext context) {
    return SizeGrip(
      cursor: SystemMouseCursors.resizeUpDown,
      takesPen: false,
      onStart: _start,
      onMove: _move,
      onEnd: _end,
      builder: widget.builder,
    );
  }

  bool _start(MouseCursor cursor) {
    if (!widget.onStart(cursor)) {
      return false;
    }
    _before = widget.hourHeight;
    return true;
  }

  void _move(Offset way) {
    _now = _before + way.dy / _mousePixels;
    widget.onHourHeight(_now);
  }

  void _end() => widget.onEnd(hasChanged: _now.round() != _before);
}
