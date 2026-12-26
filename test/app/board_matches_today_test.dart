import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/look/frame_exceptions.dart';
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

/// In the light, the name of the tone beside the notes button is one letter
/// shorter than in the dark, where the button was measured.
const double _shorterTone = 7.86;

/// The mark of the notes button, whose point of the light was measured where it
/// stands there: moved as its box, it would be looked for beside it.
const String _markOfNotes = 'notesButton/mark';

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
              isFrameOfToday(path, state) &&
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
          if (!isFrameOfToday(path, state)) '$state ${path.split('/')[0]}',
    };

    expect(leftOut, {
      'board hint:2',
      'boardSmallest todayButton',
      'boardSmallest newTaskButton',
      'boardSmallest filter:status',
      'boardSmallest search',
      'boardSmallest clearFilters',
    });
  });
}

Offset _shiftOf(String path, Tone tone) {
  return tone == Tone.light && path.startsWith('notesButton')
      ? const Offset(_shorterTone, 0)
      : frameShiftOf(path);
}
