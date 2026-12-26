import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/agenda/resize/size_drag.dart';

/// Something by which a size of the agenda is dragged: it takes the mouse from
/// what is below, has its cursor, and is lit with the mouse on it and while it
/// is dragged.
class SizeGrip extends StatefulWidget {
  /// Creates a grip that [builder] draws.
  const SizeGrip({
    required this.cursor,
    required this.takesPen,
    required this.onStart,
    required this.onMove,
    required this.onEnd,
    required this.builder,
    super.key,
  });

  /// The cursor of the mouse on it and, while it is dragged, everywhere.
  final MouseCursor cursor;

  /// Whether a pen drags it too, and not only the mouse.
  final bool takesPen;

  /// What the start of a drag does.
  final SizeDragStart onStart;

  /// What a drag does, with how far the mouse is from the press.
  final ValueChanged<Offset> onMove;

  /// What the end of a drag does.
  final VoidCallback onEnd;

  /// Draws it.
  final Widget Function({required bool isLit}) builder;

  @override
  State<SizeGrip> createState() => _SizeGripState();
}

class _SizeGripState extends State<SizeGrip> {
  late final SizeDrag _drag;
  bool _isHovered = false;
  bool _isHeld = false;

  @override
  void initState() {
    super.initState();
    _drag = SizeDrag(
      onStart: _start,
      onMove: (way) => widget.onMove(way),
      onEnd: _end,
    );
  }

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.cursor,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _press,
        child: widget.builder(isLit: _isHovered || _isHeld),
      ),
    );
  }

  void _press(PointerDownEvent event) {
    if (widget.takesPen || event.kind == PointerDeviceKind.mouse) {
      _drag.press(event);
    }
  }

  bool _start() {
    if (!widget.onStart(widget.cursor)) {
      return false;
    }
    setState(() => _isHeld = true);
    return true;
  }

  void _end() {
    // The grip may have left the screen, which also ends the drag.
    if (mounted) {
      setState(() => _isHeld = false);
    }
    widget.onEnd();
  }
}
