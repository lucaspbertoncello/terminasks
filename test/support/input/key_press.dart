import 'package:flutter/services.dart';

/// The press of [key], which writes [character], with no app to hear it.
KeyDownEvent keyPress(LogicalKeyboardKey key, {String? character}) {
  return KeyDownEvent(
    // Nothing in the app reads where a key is.
    physicalKey: PhysicalKeyboardKey.keyA,
    logicalKey: key,
    character: character,
    timeStamp: Duration.zero,
  );
}
