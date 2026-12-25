import 'package:flutter/services.dart';

/// Whether [event] is of Enter, also the one of the numeric keypad.
bool isEnter(KeyEvent event) {
  return event.logicalKey == LogicalKeyboardKey.enter ||
      event.logicalKey == LogicalKeyboardKey.numpadEnter;
}
