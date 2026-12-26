import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/look/expect_cursor_of_today.dart';
import '../support/look/frame_exceptions.dart';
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
            covers: (path) =>
                _isHere(path, state) && !isNotesMarkOfLight(path, tone),
            shiftOf: (path) => frameShiftOf(path, tone),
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
          if (!isFrameOfToday(path, state)) '$state ${path.split('/')[0]}',
    };

    expect(leftOut, {
      'board hint:2',
      'cursor $_cursor',
      'dragging $_inTheHand',
      'boardSmallest todayButton',
      'boardSmallest newTaskButton',
      'boardSmallest filter:status',
      'boardSmallest search',
      'boardSmallest clearFilters',
    });
  });

  test('only what starts with a dash or a plus has no row to stand on', () {
    final parts = {for (final state in _states) ...TodayLook.read(state).parts};

    for (final MapEntry(key: path, value: sign) in _withoutFoot.entries) {
      expect(parts[path]?.text, startsWith(sign), reason: path);
    }
  });
}

/// Whether this app draws [path] as today's app does in [state]. The cursor and
/// the card in the hand are on the screen, but not as parts of it.
bool _isHere(String path, String state) {
  return isFrameOfToday(path, state) &&
      path != _cursor &&
      !(state == 'dragging' && path == _inTheHand);
}
