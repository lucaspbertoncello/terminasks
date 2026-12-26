import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Keeps from everybody the repeats of the keys that are down as something
/// closes: held a little longer, the one that closed it would write in the
/// field that has the focus again.
final class HeldKeys {
  final Set<PhysicalKeyboardKey> _kept = {};

  /// Starts to keep them, each one until it is let go.
  void keep() {
    if (_kept.isEmpty) {
      FocusManager.instance.addEarlyKeyEventHandler(_hear);
    }
    _kept.addAll(HardwareKeyboard.instance.physicalKeysPressed);
    _stopIfDone();
  }

  /// Lets go of all of them.
  void dispose() {
    _kept.clear();
    _stopIfDone();
  }

  KeyEventResult _hear(KeyEvent event) {
    if (event is KeyRepeatEvent && _kept.contains(event.physicalKey)) {
      return KeyEventResult.handled;
    }
    _kept.remove(event.physicalKey);
    _stopIfDone();
    return KeyEventResult.ignored;
  }

  void _stopIfDone() {
    if (_kept.isEmpty) {
      FocusManager.instance.removeEarlyKeyEventHandler(_hear);
    }
  }
}
