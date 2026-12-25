import 'package:flutter/services.dart';

// The first character that is seen, and the one of Backspace on a Mac, which
// is not.
const int _firstVisible = 0x20;
const int _erase = 0x7F;

/// Whether Ctrl, Alt or Cmd is among the [pressed] keys: what is pressed with
/// them is a shortcut.
bool hasCommandKey(Set<LogicalKeyboardKey> pressed) {
  return LogicalKeyboardKey.collapseSynonyms(pressed).any(
    (key) =>
        key == LogicalKeyboardKey.control ||
        key == LogicalKeyboardKey.alt ||
        key == LogicalKeyboardKey.meta,
  );
}

/// What [event] writes with the [pressed] keys down, or null when it writes
/// nothing.
///
/// Windows says AltGr as Ctrl and Alt together: what is written with both
/// counts, since it is how some keyboards write `/` or `?`.
String? typedCharacter(
  KeyEvent event, {
  required Set<LogicalKeyboardKey> pressed,
}) {
  final keys = LogicalKeyboardKey.collapseSynonyms(pressed);
  final isAltGr =
      keys.contains(LogicalKeyboardKey.control) &&
      keys.contains(LogicalKeyboardKey.alt) &&
      !keys.contains(LogicalKeyboardKey.meta);
  if (hasCommandKey(pressed) && !isAltGr) {
    return null;
  }
  final character = event.character;
  final code = character?.codeUnits.firstOrNull ?? 0;
  return code < _firstVisible || code == _erase ? null : character;
}
