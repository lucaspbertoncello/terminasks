import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/keys/board_command.dart';
import 'package:terminasks/ui/board/keys/board_command_of.dart';

import '../../../support/input/key_press.dart';
import '../../../support/input/press_character.dart';

final Set<LogicalKeyboardKey> _shift = {LogicalKeyboardKey.shiftLeft};

/// What a [command] asks for, in words.
String? _wordsOf(BoardCommand? command) {
  return switch (command) {
    null => null,
    MoveCursor(:final move) => 'cursor ${move.name}',
    GoDays(:final count) => 'days $count',
    GoToWeekday(:final weekday) => 'weekday $weekday',
    MoveTask(:final isForward) => isForward ? 'task on' : 'task back',
    ToggleTask() => 'toggle',
    EditTask() => 'edit',
    NewTask() => 'new',
    AskToDelete() => 'delete',
    GoToToday() => 'today',
    Search() => 'search',
    FilterByCategory() => 'category',
    ClearFilters() => 'clear',
    ToggleNotes() => 'notes',
    SwitchTone() => 'tone',
    SwitchSound() => 'sound',
    ShowHelp() => 'help',
    LetGo() => 'let go',
    SwitchView(:final isForward) => isForward ? 'view on' : 'view back',
  };
}

String? _askedByKey(
  LogicalKeyboardKey key, {
  String? character,
  Set<LogicalKeyboardKey> pressed = const {},
}) {
  return _wordsOf(
    boardCommandOf(
      keyPress(key, character: character),
      pressed: {...pressed, key},
      view: AppView.board,
    ),
  );
}

String? _askedBy(
  String character, {
  Set<LogicalKeyboardKey> pressed = const {},
}) {
  return _askedByKey(keyOf(character), character: character, pressed: pressed);
}

void main() {
  const byCharacter = {
    'j': 'cursor down',
    'k': 'cursor up',
    'h': 'cursor left',
    'l': 'cursor right',
    'g': 'cursor first',
    'G': 'cursor last',
    'H': 'task back',
    'L': 'task on',
    'x': 'toggle',
    'e': 'edit',
    'n': 'new',
    'a': 'new',
    'd': 'delete',
    '[': 'days -1',
    ']': 'days 1',
    '{': 'days -7',
    '}': 'days 7',
    '1': 'weekday 1',
    '2': 'weekday 2',
    '3': 'weekday 3',
    '4': 'weekday 4',
    '5': 'weekday 5',
    '6': 'weekday 6',
    '7': 'weekday 7',
    't': 'today',
    '/': 'search',
    'f': 'category',
    'F': 'clear',
    'b': 'notes',
    'c': 'tone',
    'm': 'sound',
    '?': 'help',
    'v': 'view on',
    'V': 'view back',
  };
  for (final MapEntry(key: character, value: words) in byCharacter.entries) {
    test('$character asks for $words', () {
      expect(_askedBy(character), words);
    });
  }

  for (final (key, words) in [
    (LogicalKeyboardKey.arrowDown, 'cursor down'),
    (LogicalKeyboardKey.arrowUp, 'cursor up'),
    (LogicalKeyboardKey.arrowLeft, 'cursor left'),
    (LogicalKeyboardKey.arrowRight, 'cursor right'),
    (LogicalKeyboardKey.enter, 'edit'),
    (LogicalKeyboardKey.numpadEnter, 'edit'),
    (LogicalKeyboardKey.space, 'toggle'),
    (LogicalKeyboardKey.delete, 'delete'),
    (LogicalKeyboardKey.escape, 'let go'),
  ]) {
    test('${key.debugName} asks for $words', () {
      expect(_askedByKey(key), words);
    });
  }

  test('Shift turns the arrows to the sides into moves of the task', () {
    String? withShift(LogicalKeyboardKey key) {
      return _askedByKey(key, pressed: _shift);
    }

    expect(withShift(LogicalKeyboardKey.arrowLeft), 'task back');
    expect(withShift(LogicalKeyboardKey.arrowRight), 'task on');
    expect(withShift(LogicalKeyboardKey.arrowUp), 'cursor up');
    expect(withShift(LogicalKeyboardKey.arrowDown), 'cursor down');
  });

  test('every other character asks for nothing', () {
    for (var code = 0x21; code < 0x7F; code++) {
      final character = String.fromCharCode(code);
      if (!byCharacter.containsKey(character)) {
        // The key does not matter for what is written.
        final words = _askedByKey(
          LogicalKeyboardKey.keyZ,
          character: character,
        );
        expect(words, isNull, reason: character);
      }
    }
  });

  for (final modifier in [
    LogicalKeyboardKey.controlRight,
    LogicalKeyboardKey.altLeft,
    LogicalKeyboardKey.metaLeft,
  ]) {
    test('with ${modifier.keyLabel} no key asks for anything', () {
      final pressed = {modifier};
      for (final character in byCharacter.keys) {
        expect(_askedBy(character, pressed: pressed), isNull);
      }
      for (final key in [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.enter,
        LogicalKeyboardKey.space,
        LogicalKeyboardKey.delete,
        LogicalKeyboardKey.escape,
      ]) {
        expect(_askedByKey(key, pressed: pressed), isNull);
      }
    });
  }

  test('with AltGr what is written counts, and the other keys do not', () {
    final altGr = {LogicalKeyboardKey.controlLeft, LogicalKeyboardKey.altRight};

    expect(
      _askedByKey(LogicalKeyboardKey.keyQ, character: '/', pressed: altGr),
      'search',
    );
    expect(_askedByKey(LogicalKeyboardKey.keyQ, pressed: altGr), isNull);
    expect(_askedByKey(LogicalKeyboardKey.arrowDown, pressed: altGr), isNull);
    expect(_askedByKey(LogicalKeyboardKey.enter, pressed: altGr), isNull);
  });

  test('the numbers of the keypad count as the others', () {
    expect(
      _askedByKey(LogicalKeyboardKey.numpad3, character: '3'),
      'weekday 3',
    );
    // Without its lock, the same key is an arrow.
    expect(_askedByKey(LogicalKeyboardKey.arrowDown), 'cursor down');
  });

  test('only walking repeats while the key is held', () {
    for (final MapEntry(key: character, value: words) in byCharacter.entries) {
      final command = boardCommandOf(
        keyPress(keyOf(character), character: character),
        pressed: {keyOf(character)},
        view: AppView.board,
      );
      expect(
        command?.mayRepeat,
        words.startsWith(RegExp('cursor|days')),
        reason: character,
      );
    }
  });
}
