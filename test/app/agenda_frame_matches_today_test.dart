import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../support/input/press_character.dart';
import '../support/look/frame_exceptions.dart';
import '../support/look/look_differences.dart';
import '../support/look/today_look.dart';
import '../support/platform/on_windows.dart';
import '../support/pump/pump_agenda_day.dart';
import '../support/pump/pump_board.dart';

const List<String> _states = ['board', 'boardNotebook', 'boardSmallest'];

/// What is only of the board: what scrolls in it, its columns, its cards and
/// the line of its filters.
const List<String> _ofTheBoard = [
  'board/',
  'column:',
  'card:',
  'filter',
  'search',
  'clearFilters',
];

/// Of the switch of the views, which has another one chosen here. The one of
/// `agenda_look.json` is compared with the agenda.
const String _views = 'views/';

/// Whether [path] is around the agenda as it is around the board in [state].
bool _isAround(String path, String state) {
  return isFrameOfToday(path, state) &&
      !path.startsWith(_views) &&
      !_ofTheBoard.any(path.startsWith);
}

void main() {
  for (final tone in Tone.values) {
    for (final state in _states) {
      testWidgets('with the agenda, what is around it is the one of today in '
          '$state, in ${tone.code}', (tester) async {
        await pumpBoard(tester, state, tone: tone);
        await pressCharacter(tester, 'v');
        await tester.pump();
        // The sentence that tells the new view goes away.
        await tester.pump(const Duration(seconds: 3));
        await tester.pump(const Duration(seconds: 1));
        expect(agendaPane, findsOneWidget);

        final differences = await lookDifferences(
          tester,
          TodayLook.read(state),
          tone: tone,
          covers: (path) =>
              _isAround(path, state) && !isNotesMarkOfLight(path, tone),
          shiftOf: (path) => frameShiftOf(path, tone),
        );

        expect(differences, isEmpty);
      }, variant: onWindows);
    }
  }

  test('around the agenda, only the buttons, the arrows, the switch and what '
      'is of the board are left out', () {
    final leftOut = {
      for (final state in _states)
        for (final path in TodayLook.read(state).parts.keys)
          if (!_isAround(path, state)) path.split(RegExp('[:/]')).first,
    };

    expect(leftOut, {
      ...['board', 'column', 'card'],
      ...['filterLabel', 'filter', 'search', 'clearFilters'],
      ...['views', 'hint', 'todayButton', 'newTaskButton'],
    });
  });
}
