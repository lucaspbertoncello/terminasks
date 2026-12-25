import 'package:flutter_test/flutter_test.dart';

import 'press_character.dart';

/// Presses and releases `c`. Returns whether the app took the key.
Future<bool> pressToneKey(WidgetTester tester) {
  return pressCharacter(tester, 'c');
}
