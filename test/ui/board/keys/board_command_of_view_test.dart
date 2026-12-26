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

/// The keys of the size of the hours, which only the agenda has.
const List<String> _ofAgenda = ['+', '=', '-', '_', '0'];

/// The views besides the board.
const List<AppView> _others = [AppView.agenda, AppView.heatmap];

void main() {
  test('v asks for the next view and V for the one before, on all', () {
    for (final view in AppView.values) {
      expect(_asked('v', view), _switches(isForward: true));
      expect(_asked('V', view), _switches(isForward: false));
    }
  });

  for (final view in _others) {
    test('/, f and F ask for nothing with the ${view.name} on screen', () {
      for (final character in _ofFilters) {
        expect(_asked(character, AppView.board), isNotNull, reason: character);
        expect(_asked(character, view), isNull, reason: character);
      }
    });
  }

  test('+ and = ask for taller hours, - and _ for shorter ones, for as long as '
      'they are held, and only with the agenda on screen', () {
    for (final (character, steps) in [
      ('+', 1),
      ('=', 1),
      ('-', -1),
      ('_', -1),
    ]) {
      final command = _asked(character, AppView.agenda);
      expect(command, isA<SizeHours>(), reason: character);
      expect((command! as SizeHours).steps, steps, reason: character);
      expect(command.mayRepeat, isTrue, reason: character);
      for (final view in [AppView.board, AppView.heatmap]) {
        expect(_asked(character, view), isNull, reason: character);
      }
    }
  });

  test('0 asks once for the standard size, and only with the agenda on '
      'screen', () {
    final command = _asked('0', AppView.agenda);

    expect(command, isA<RestoreAgenda>());
    expect(command?.mayRepeat, isFalse);
    expect(_asked('0', AppView.board), isNull);
    expect(_asked('0', AppView.heatmap), isNull);
  });

  for (final view in _others) {
    test('every other key asks for the same on the ${view.name} and on the '
        'board', () {
      for (var code = 0x21; code < 0x7F; code++) {
        final character = String.fromCharCode(code);
        if (!_ofFilters.contains(character) && !_ofAgenda.contains(character)) {
          expect(
            _asked(character, view)?.runtimeType,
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
        final asked = _askedByKey(key, view);
        expect(asked, isNotNull);
        expect(asked, _askedByKey(key, AppView.board));
      }
    });
  }
}
