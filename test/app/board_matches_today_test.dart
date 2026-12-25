import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/look/look_differences.dart';
import '../support/look/today_look.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_board.dart';

const List<String> _states = [
  'board',
  'boardNotebook',
  'boardFull',
  'emptyDay',
  'filters',
  'noMatch',
  'boardSmallest',
];

const List<String> _buttons = ['todayButton', 'newTaskButton'];

/// How wide the buttons of the window are: today's app does not have them.
const double _windowButtons = 138;

void main() {
  for (final tone in Tone.values) {
    for (final state in _states) {
      testWidgets('the app is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        await pumpBoard(tester, state, tone: tone);

        final differences = await lookDifferences(
          tester,
          TodayLook.read(state),
          tone: tone,
          covers: (path) => _isHere(path, state),
          shiftOf: _shiftOf,
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }

  test('only the hints and the bar of the smallest window are left out', () {
    final leftOut = {
      for (final state in _states)
        for (final path in TodayLook.read(state).parts.keys)
          if (!_isHere(path, state)) '$state ${path.split(RegExp('[:/]'))[0]}',
    };

    expect(leftOut, {
      'board hint',
      for (final button in _buttons) 'boardSmallest $button',
    });
  });
}

/// Whether this app already draws [path] as today's app does in [state]: not
/// the hints yet, and in the smallest window the bar at the top has less room.
bool _isHere(String path, String state) {
  return !path.startsWith('hint:') &&
      !(state == 'boardSmallest' && _buttons.any(path.startsWith));
}

Offset _shiftOf(String path) {
  return _buttons.any(path.startsWith)
      ? const Offset(-_windowButtons, 0)
      : Offset.zero;
}
