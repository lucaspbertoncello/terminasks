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
  'deleteQuestion',
];

const List<String> _buttons = ['todayButton', 'newTaskButton'];

/// What is under the view switcher in today's smallest window: here the line of
/// the filters ends before it.
const List<String> _underSwitcher = ['filter:status', 'search', 'clearFilters'];

/// How wide the buttons of the window are: today's app does not have them.
const double _windowButtons = 138;

/// How much wider the cap of the two arrows is here. Today's app takes them
/// from another font, and what comes after them starts earlier.
const double _arrows = 1.3;

/// In the light, the name of the tone beside the notes button is one letter
/// shorter than in the dark, where the button was measured.
const double _shorterTone = 7.86;

/// The mark of the notes button, whose point of the light was measured where it
/// stands there: moved as its box, it would be looked for beside it.
const String _markOfNotes = 'notesButton/mark';

/// What has the arrows in it: the hint and their cap.
const List<String> _withArrows = ['hint:2', 'hint:2/key:1'];

final RegExp _afterArrows = RegExp('^hint:(2/name|[3-9])');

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
          covers: (path) =>
              _isHere(path, state) &&
              !(tone == Tone.light && path == _markOfNotes),
          shiftOf: (path) => _shiftOf(path, tone),
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }

  test('only the arrows and some of the smallest window are left out', () {
    final leftOut = {
      for (final state in _states)
        for (final path in TodayLook.read(state).parts.keys)
          if (!_isHere(path, state)) '$state ${path.split('/')[0]}',
    };

    expect(leftOut, {
      'board hint:2',
      for (final part in [..._buttons, ..._underSwitcher])
        'boardSmallest $part',
    });
  });
}

/// Whether this app draws [path] as today's app does in [state]: the arrows are
/// of another font, and in the smallest window the bar at the top has less
/// room and the filters do not go under the view switcher.
bool _isHere(String path, String state) {
  final isLeftOutWhenSmall = [
    ..._buttons,
    ..._underSwitcher,
  ].any(path.startsWith);
  return !_withArrows.contains(path) &&
      !(state == 'boardSmallest' && isLeftOutWhenSmall);
}

Offset _shiftOf(String path, Tone tone) {
  if (tone == Tone.light && path.startsWith('notesButton')) {
    return const Offset(_shorterTone, 0);
  }
  if (_buttons.any(path.startsWith)) {
    return const Offset(-_windowButtons, 0);
  }
  return Offset(_afterArrows.hasMatch(path) ? _arrows : 0, 0);
}
