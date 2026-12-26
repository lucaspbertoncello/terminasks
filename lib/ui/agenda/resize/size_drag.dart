import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/drag/drag_breaker.dart';
import 'package:terminasks/ui/shared/drag/mouse_drag_recognizer.dart';
import 'package:terminasks/ui/shared/motion/before_frame.dart';

/// What the start of a drag of a size does, with the cursor of the mouse for as
/// long as it lasts. Gives whether it may start.
typedef SizeDragStart = bool Function(MouseCursor cursor);

/// What the end of a drag of a size does, whether or not the size changed.
typedef SizeDragEnd = void Function({required bool hasChanged});

/// Follows the mouse that drags a size of the agenda, from the press on its
/// grip, and tells no more than one move in each frame.
///
/// It ends in one way only, with the size as it is: the button that is let go,
/// a mouse that is lost, another window that takes the focus, or the grip that
/// leaves the screen.
class SizeDrag {
  /// Creates it. [onStart] gives whether the drag may start; then come [onMove],
  /// with how far the mouse is from the press, and [onEnd].
  SizeDrag({required this.onStart, required this.onMove, required this.onEnd});

  /// The mouse left the place of the press.
  final ValueGetter<bool> onStart;

  /// The mouse is this far from the press.
  final ValueChanged<Offset> onMove;

  /// The drag is over.
  final VoidCallback onEnd;

  late final MouseDragRecognizer _recognizer = MouseDragRecognizer(
    onStart: _take,
    onMove: _follow,
    onDrop: _end,
    onCancel: _end,
  );
  late final BeforeFrame _beforeFrame = BeforeFrame(_tell);

  // There from the start of the drag to its end.
  DragBreaker? _breaker;
  Offset _press = Offset.zero;
  Offset _way = Offset.zero;

  /// The grip was pressed: what the mouse does next may drag it.
  void press(PointerDownEvent event) => _recognizer.addPointer(event);

  /// The grip leaves the screen.
  void dispose() {
    _recognizer.dispose();
    // Whoever shows the size may be leaving with it.
    scheduleMicrotask(_end);
  }

  void _take(Offset press) {
    if (onStart()) {
      _press = press;
      _breaker = DragBreaker(onBreak: _end, onHide: _end);
    }
  }

  void _follow(Offset pointer) {
    if (_breaker != null) {
      _way = pointer - _press;
      _beforeFrame.ask();
    }
  }

  void _tell() => onMove(_way);

  void _end() {
    final breaker = _breaker;
    if (breaker == null) {
      return;
    }
    _breaker = null;
    breaker.dispose();
    // The frame of the last move may still be to come.
    _beforeFrame.cancel();
    _tell();
    onEnd();
  }
}
