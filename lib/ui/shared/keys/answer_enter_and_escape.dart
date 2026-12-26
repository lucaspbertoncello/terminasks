import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';

/// Answers [event] in a field of one line: Enter calls [onEnter] and Escape
/// calls [onEscape], as they are pressed. Any other key goes on.
KeyEventResult answerEnterAndEscape(
  KeyEvent event, {
  required VoidCallback onEnter,
  required VoidCallback onEscape,
}) {
  final isEscape = event.logicalKey == LogicalKeyboardKey.escape;
  if ((!isEnter(event) && !isEscape) || event is KeyUpEvent) {
    return KeyEventResult.ignored;
  }
  // A held key is used and does nothing.
  if (event is KeyDownEvent) {
    isEscape ? onEscape() : onEnter();
  }
  return KeyEventResult.handled;
}
