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
              isFrameOfToday(path, state) && !isNotesMarkOfLight(path, tone),
          shiftOf: (path) => frameShiftOf(path, tone),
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
