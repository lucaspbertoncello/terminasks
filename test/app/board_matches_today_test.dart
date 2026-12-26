import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/look/expect_cursor_of_today.dart';
import '../support/look/look_differences.dart';
import '../support/look/today_look.dart';
import '../support/pixels/with_shadows.dart';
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
  'cursor',
  'deleteQuestion',
  'calendar',
  'formNew',
  'formEdit',
  'formDelete',
  'formMissingTitle',
  'pickDay',
  'pickStart',
  'pickEnd',
  'pickCategory',
  'pickCategoryNew',
  'help',
  'dragging',
  'toast',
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

/// What has the arrows in it: the hint and their cap.
const List<String> _withArrows = ['hint:2', 'hint:2/key:1'];

final RegExp _afterArrows = RegExp('^hint:(2/name|[3-9])');

/// What is painted in a box as large as the board: its place and its colors are
/// looked at in another way.
const String _cursor = 'cursor';

/// The card in the hand: in its place there is only a frame, which is another
/// part.
const String _inTheHand = 'card:dinner';

/// What starts with a sign that has no foot to stand on a row.
const Map<String, String> _withoutFoot = {
  'help/title': '─',
  'picker/create/plus': '+',
};

void main() {
  for (final tone in Tone.values) {
    for (final state in _states) {
      testWidgets('the app is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        final look = TodayLook.read(state);
        await withShadows(() async {
          await pumpBoard(tester, state, tone: tone);

          final differences = await lookDifferences(
            tester,
            look,
            tone: tone,
            covers: (path) => _isHere(path, state),
            shiftOf: _shiftOf,
            lettersDownOf: (path) => _withoutFoot.containsKey(path) ? null : 0,
          );

          expect(differences, isEmpty);
          if (look.parts.containsKey(_cursor)) {
            await expectCursorOfToday(tester, look, tone: tone);
          }
        });
      }, variant: onWindows);
    }
  }

  test('only the arrows, some of the smallest window and the card in the hand '
      'are left out, and the cursor is looked at in another way', () {
    final leftOut = {
      for (final state in _states)
        for (final path in TodayLook.read(state).parts.keys)
          if (!_isHere(path, state)) '$state ${path.split('/')[0]}',
    };

    expect(leftOut, {
      'board hint:2',
      'cursor $_cursor',
      'dragging $_inTheHand',
      for (final part in [..._buttons, ..._underSwitcher])
        'boardSmallest $part',
    });
  });

  test('only what starts with a dash or a plus has no row to stand on', () {
    final parts = {for (final state in _states) ...TodayLook.read(state).parts};

    for (final MapEntry(key: path, value: sign) in _withoutFoot.entries) {
      expect(parts[path]?.text, startsWith(sign), reason: path);
    }
  });
}

/// Whether this app draws [path] as today's app does in [state]: the arrows are
/// of another font, and in the smallest window the bar at the top has less
/// room and the filters do not go under the view switcher. The cursor and the
/// card in the hand are on the screen, but not as parts of it.
bool _isHere(String path, String state) {
  final isLeftOutWhenSmall = [
    ..._buttons,
    ..._underSwitcher,
  ].any(path.startsWith);
  return !_withArrows.contains(path) &&
      path != _cursor &&
      !(state == 'dragging' && path == _inTheHand) &&
      !(state == 'boardSmallest' && isLeftOutWhenSmall);
}

Offset _shiftOf(String path) {
  if (_buttons.any(path.startsWith)) {
    return const Offset(-_windowButtons, 0);
  }
  return Offset(_afterArrows.hasMatch(path) ? _arrows : 0, 0);
}
