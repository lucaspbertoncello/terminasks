import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/heatmap/map/heatmap_geometry.dart';

/// Tells which day of the grid of [geometry] the mouse is over and which one is
/// pressed. The box of [child] is the one of the grid.
class HeatmapPointer extends StatefulWidget {
  /// Follows the mouse over [child].
  const HeatmapPointer({
    required this.geometry,
    required this.onPoint,
    required this.onPress,
    required this.child,
    super.key,
  });

  /// Where each day is.
  final HeatmapGeometry geometry;

  /// Hears the day under the mouse at each of its moves, or null when there is
  /// none.
  final ValueChanged<Day?> onPoint;

  /// Hears the day on which the button went down and came up.
  final ValueChanged<Day> onPress;

  /// What is drawn.
  final Widget child;

  @override
  State<HeatmapPointer> createState() => _HeatmapPointerState();
}

class _HeatmapPointerState extends State<HeatmapPointer> {
  bool _isOverDay = false;

  // Where the button went down.
  Day? _pressed;

  @override
  Widget build(BuildContext context) {
    return Listener(
      // With a button down, a MouseRegion hears no move. It goes on being heard
      // here after the grid is gone.
      onPointerMove: (event) {
        if (mounted && event.kind == PointerDeviceKind.mouse) {
          _point(_dayAt(event.position));
        }
      },
      child: MouseRegion(
        cursor: _isOverDay ? SystemMouseCursors.click : MouseCursor.defer,
        onEnter: (event) => _point(_dayAt(event.position)),
        onHover: (event) => _point(_dayAt(event.position)),
        onExit: (_) => _point(null),
        child: RawGestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          gestures: {TapGestureRecognizer: _click},
          child: widget.child,
        ),
      ),
    );
  }

  /// A tap that no distance cancels: only where it ends counts.
  GestureRecognizerFactory get _click =>
      GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
        () => TapGestureRecognizer(
          preAcceptSlopTolerance: null,
          postAcceptSlopTolerance: null,
        ),
        (tap) => tap
          ..onTapDown = ((details) => _pressed = _dayAt(details.globalPosition))
          ..onTapUp = ((details) => _release(_dayAt(details.globalPosition))),
      );

  void _point(Day? day) {
    if (_isOverDay != (day != null)) {
      setState(() => _isOverDay = day != null);
    }
    widget.onPoint(day);
  }

  void _release(Day? day) {
    if (day != null && day == _pressed) {
      widget.onPress(day);
    }
  }

  /// The day that is now at [inWindow].
  Day? _dayAt(Offset inWindow) {
    final box = context.findRenderObject();
    if (box is! RenderBox) {
      return null;
    }
    final geometry = widget.geometry;
    return geometry.dayAt(box.globalToLocal(inWindow) + geometry.grid.topLeft);
  }
}
