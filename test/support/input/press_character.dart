import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// The signs that need Shift, by the key they are on.
const Map<String, LogicalKeyboardKey> _shifted = {
  '{': LogicalKeyboardKey.bracketLeft,
  '}': LogicalKeyboardKey.bracketRight,
  '?': LogicalKeyboardKey.slash,
};

/// The key that writes [character], as `j`, `G` or `?`.
LogicalKeyboardKey keyOf(String character) {
  // The keys that write are numbered by what they write without Shift.
  return _shifted[character] ??
      LogicalKeyboardKey(character.toLowerCase().codeUnitAt(0));
}

/// Presses and releases the key that writes [character]. Returns whether the
/// app took it: a field writes what the app does not take.
Future<bool> pressCharacter(WidgetTester tester, String character) {
  return tester.sendKeyEvent(keyOf(character), character: character);
}

/// Presses and releases [key] with Shift held down.
Future<void> pressWithShift(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
}
