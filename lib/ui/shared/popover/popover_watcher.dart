import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/popover/popover_close.dart';

/// Watches, while a popover is open, what closes it wherever the focus and the
/// mouse are: Esc and another size of the window.
class PopoverWatcher with WidgetsBindingObserver {
  /// Creates the watcher, which tells [onClose].
  PopoverWatcher(this.onClose);

  /// Asks to close the popover.
  final ValueChanged<PopoverClose> onClose;

  Size? _windowAtStart;

  /// Starts to watch.
  void start() {
    _windowAtStart = _windowSize;
    WidgetsBinding.instance.addObserver(this);
    FocusManager.instance.addEarlyKeyEventHandler(_hearEsc);
  }

  /// Stops watching, if it was.
  void stop() {
    WidgetsBinding.instance.removeObserver(this);
    FocusManager.instance.removeEarlyKeyEventHandler(_hearEsc);
  }

  @override
  void didChangeMetrics() {
    // It also comes with no change in the size.
    if (_windowSize != _windowAtStart) {
      onClose(PopoverClose.resize);
    }
  }

  // The app has only one window.
  Size? get _windowSize {
    return WidgetsBinding
        .instance
        .platformDispatcher
        .implicitView
        ?.physicalSize;
  }

  /// Runs before whatever has the focus hears the key.
  KeyEventResult _hearEsc(KeyEvent event) {
    if (event.logicalKey != LogicalKeyboardKey.escape) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) {
      onClose(PopoverClose.escape);
    }
    return KeyEventResult.handled;
  }
}
