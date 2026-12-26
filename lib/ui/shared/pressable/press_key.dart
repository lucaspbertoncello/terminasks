import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:terminasks/ui/shared/keys/is_enter.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';

/// Answers [event] on a control that Enter and Space press, or only Enter when
/// it [isLink].
///
/// It takes the repeats of a held key that presses. One that is only ignored
/// goes up to the shortcuts of the WidgetsApp, which press again. They would
/// also press a link with Space: its Enter is heard here, and does [onPressed].
KeyEventResult hearPressKey(
  KeyEvent event, {
  required bool isLink,
  required VoidCallback? onPressed,
}) {
  final isSpace = event.logicalKey == LogicalKeyboardKey.space;
  if (!isEnter(event) && (isLink || !isSpace)) {
    return KeyEventResult.ignored;
  }
  final presses =
      isLink &&
      event is KeyDownEvent &&
      !hasCommandKey(HardwareKeyboard.instance.logicalKeysPressed);
  if (presses) {
    onPressed?.call();
  }
  return presses || event is KeyRepeatEvent
      ? KeyEventResult.handled
      : KeyEventResult.ignored;
}
