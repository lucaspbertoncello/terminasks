import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/keys/is_command_pressed.dart';

import '../../../support/platform/on_windows.dart';

void main() {
  // On the three systems, Ctrl and the command key count the same.
  for (final (name, key) in [
    ('the left Ctrl', LogicalKeyboardKey.controlLeft),
    ('the right Ctrl', LogicalKeyboardKey.controlRight),
    ('the left command key', LogicalKeyboardKey.metaLeft),
    ('the right command key', LogicalKeyboardKey.metaRight),
  ]) {
    testWidgets('is so while $name is down', (tester) async {
      expect(isCommandPressed(), isFalse);
      await tester.sendKeyDownEvent(key);
      expect(isCommandPressed(), isTrue);
      await tester.sendKeyUpEvent(key);
      expect(isCommandPressed(), isFalse);
    }, variant: onWindows);
  }

  testWidgets('is not so with Shift or Alt alone', (tester) async {
    for (final key in [
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.altLeft,
    ]) {
      await tester.sendKeyDownEvent(key);
      expect(isCommandPressed(), isFalse);
      await tester.sendKeyUpEvent(key);
    }
  }, variant: onWindows);
}
