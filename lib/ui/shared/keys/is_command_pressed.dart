import 'package:flutter/services.dart';

/// Whether Ctrl or the command key is down, on any system.
bool isCommandPressed() {
  final keyboard = HardwareKeyboard.instance;
  return keyboard.isControlPressed || keyboard.isMetaPressed;
}
