import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/keys/deletion_answer.dart';

import '../../../support/input/key_press.dart';

DeletionAnswer? _answer(
  LogicalKeyboardKey key, {
  String? character,
  Set<LogicalKeyboardKey> pressed = const {},
}) {
  return deletionAnswerOf(
    keyPress(key, character: character),
    pressed: {...pressed, key},
  );
}

void main() {
  test('s, y and both Enter confirm', () {
    for (final (key, character) in [
      (LogicalKeyboardKey.keyS, 's'),
      (LogicalKeyboardKey.keyY, 'y'),
      (LogicalKeyboardKey.enter, null),
      (LogicalKeyboardKey.numpadEnter, null),
    ]) {
      expect(_answer(key, character: character), DeletionAnswer.confirm);
    }
  });

  test('any other key cancels', () {
    for (final (key, character) in [
      (LogicalKeyboardKey.keyN, 'n'),
      (LogicalKeyboardKey.keyS, 'S'),
      (LogicalKeyboardKey.keyD, 'd'),
      (LogicalKeyboardKey.space, ' '),
      (LogicalKeyboardKey.escape, null),
      (LogicalKeyboardKey.tab, null),
      (LogicalKeyboardKey.arrowDown, null),
      (LogicalKeyboardKey.f5, null),
    ]) {
      expect(_answer(key, character: character), DeletionAnswer.cancel);
    }
  });

  test('a shortcut does not confirm', () {
    for (final modifier in [
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      final pressed = {modifier};
      expect(
        _answer(LogicalKeyboardKey.keyS, character: 's', pressed: pressed),
        DeletionAnswer.cancel,
      );
      expect(
        _answer(LogicalKeyboardKey.enter, pressed: pressed),
        DeletionAnswer.cancel,
      );
    }
  });

  test('a key that only helps the others is no answer', () {
    for (final key in [
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.shiftRight,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.controlRight,
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.altRight,
      LogicalKeyboardKey.altGraph,
      LogicalKeyboardKey.metaLeft,
      LogicalKeyboardKey.metaRight,
      LogicalKeyboardKey.capsLock,
      LogicalKeyboardKey.numLock,
      LogicalKeyboardKey.scrollLock,
      LogicalKeyboardKey.fn,
    ]) {
      expect(_answer(key), isNull, reason: key.debugName);
    }
  });
}
