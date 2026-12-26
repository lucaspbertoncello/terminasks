import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Tells when something other than the mouse ends a drag: Esc, or another
/// window that takes the focus.
class DragBreaker {
  /// Creates it. It calls [onBreak] when what is dragged should go back, and
  /// [onHide] when nobody sees it go, because the window is hidden.
  DragBreaker({required this.onBreak, required VoidCallback onHide}) {
    _window = AppLifecycleListener(onInactive: onBreak, onHide: onHide);
  }

  /// What is dragged should go back.
  final VoidCallback onBreak;

  late final AppLifecycleListener _window;
  bool _isHearing = false;

  /// A drag began: Esc is for it before being for anybody else, wherever the
  /// focus is.
  void hearKeys() {
    if (!_isHearing) {
      _isHearing = true;
      FocusManager.instance.addEarlyKeyEventHandler(_hear);
    }
  }

  /// The drag is over: Esc is for the others again.
  void leaveKeys() {
    if (_isHearing) {
      _isHearing = false;
      FocusManager.instance.removeEarlyKeyEventHandler(_hear);
    }
  }

  /// Lets the keyboard and the window go.
  void dispose() {
    leaveKeys();
    _window.dispose();
  }

  KeyEventResult _hear(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.escape || event is KeyUpEvent) {
      return KeyEventResult.ignored;
    }
    onBreak();
    return KeyEventResult.handled;
  }
}
