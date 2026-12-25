import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/shared/keys/typed_character.dart';

import '../../../support/input/key_press.dart';

const LogicalKeyboardKey _key = LogicalKeyboardKey.keyQ;

String? _typed(String? character, Set<LogicalKeyboardKey> pressed) {
  return typedCharacter(
    keyPress(_key, character: character),
    pressed: {...pressed, _key},
  );
}

void main() {
  test('it is what the key writes, also with Shift', () {
    expect(_typed('q', const {}), 'q');
    expect(_typed('Q', {LogicalKeyboardKey.shiftLeft}), 'Q');
  });

  test('a key that writes nothing on the screen has none', () {
    expect(_typed(null, const {}), isNull);
    expect(_typed('', const {}), isNull);
    for (final control in ['\b', '\t', '\x1B', '\x7F']) {
      expect(_typed(control, const {}), isNull);
    }
  });

  for (final modifier in [
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.altRight,
    LogicalKeyboardKey.metaLeft,
    LogicalKeyboardKey.metaRight,
  ]) {
    test('with ${modifier.keyLabel} it is a shortcut, not a character', () {
      expect(_typed('q', {modifier}), isNull);
      expect(hasCommandKey({modifier, _key}), isTrue);
    });
  }

  test('Ctrl and Alt together are the AltGr, and what it writes counts', () {
    final altGr = {LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.altRight};

    expect(_typed('/', altGr), '/');
    expect(_typed('\x11', altGr), isNull);
    expect(_typed('/', {...altGr, LogicalKeyboardKey.metaLeft}), isNull);
  });

  test('Shift alone is no command key', () {
    expect(hasCommandKey({LogicalKeyboardKey.shiftLeft, _key}), isFalse);
  });
}
