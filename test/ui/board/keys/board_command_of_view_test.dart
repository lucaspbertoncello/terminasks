import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/keys/board_command.dart';
import 'package:terminasks/ui/board/keys/board_command_of.dart';

import '../../../support/input/key_press.dart';
import '../../../support/input/press_character.dart';

BoardCommand? _asked(String character, AppView view) {
  final key = keyOf(character);
  return boardCommandOf(
    keyPress(key, character: character),
    pressed: {key},
    view: view,
  );
}

Type? _askedByKey(LogicalKeyboardKey key, AppView view) {
  return boardCommandOf(keyPress(key), pressed: {key}, view: view)?.runtimeType;
}

Matcher _switches({required bool isForward}) {
  return isA<SwitchView>().having(
    (command) => command.isForward,
    'isForward',
    isForward,
  );
}

/// The keys of the filters, which only the board has.
const List<String> _ofFilters = ['/', 'f', 'F'];

void main() {
  test('v asks for the next view and V for the one before, on both', () {
    for (final view in AppView.values) {
      expect(_asked('v', view), _switches(isForward: true));
      expect(_asked('V', view), _switches(isForward: false));
    }
  });

  test('/, f and F ask for nothing with the agenda on screen', () {
    for (final character in _ofFilters) {
      expect(_asked(character, AppView.board), isNotNull, reason: character);
      expect(_asked(character, AppView.agenda), isNull, reason: character);
    }
  });

  test('every other key asks for the same on both views', () {
    for (var code = 0x21; code < 0x7F; code++) {
      final character = String.fromCharCode(code);
      if (!_ofFilters.contains(character)) {
        expect(
          _asked(character, AppView.agenda)?.runtimeType,
          _asked(character, AppView.board)?.runtimeType,
          reason: character,
        );
      }
    }
    for (final key in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.enter,
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.delete,
      LogicalKeyboardKey.escape,
    ]) {
      final onAgenda = _askedByKey(key, AppView.agenda);
      expect(onAgenda, isNotNull);
      expect(onAgenda, _askedByKey(key, AppView.board));
    }
  });
}
