import 'package:flutter/services.dart';
import 'package:terminasks/ui/shared/keys/is_writing.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';

final Set<LogicalKeyboardKey> _ends = {
  LogicalKeyboardKey.home,
  LogicalKeyboardKey.end,
};

final Set<LogicalKeyboardKey> _scrolling = {
  LogicalKeyboardKey.arrowUp,
  LogicalKeyboardKey.arrowDown,
  LogicalKeyboardKey.arrowLeft,
  LogicalKeyboardKey.arrowRight,
  LogicalKeyboardKey.pageUp,
  LogicalKeyboardKey.pageDown,
  ..._ends,
};

/// Whether [event] is of a key that belongs to who scrolls: the arrows, Page Up
/// and Page Down, Home and End, the last two also with Ctrl. In a text field
/// they are of the text, and with Ctrl, Alt or the key of Windows, shortcuts.
bool isScrollKey(KeyEvent event) {
  if (!_scrolling.contains(event.logicalKey) || isWriting()) {
    return false;
  }
  final keyboard = HardwareKeyboard.instance;
  final isToAnEnd =
      _ends.contains(event.logicalKey) &&
      !keyboard.isAltPressed &&
      !keyboard.isMetaPressed;
  return isToAnEnd || !hasCommandKey(keyboard.logicalKeysPressed);
}
