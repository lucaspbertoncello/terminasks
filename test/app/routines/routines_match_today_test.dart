import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/settings/tone.dart';

import '../../support/look/expect_cursor_of_today.dart';
import '../../support/look/look_differences.dart';
import '../../support/look/routine_form_look.dart';
import '../../support/look/today_look.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_routines.dart';
import '../../support/pump/pump_task_form.dart';

const List<String> _states = [
  'board',
  'boardSmallest',
  'pastDay',
  'formNew',
  'formPick',
  'formPickSmallest',
  'form',
  'formPast',
  'formChanged',
  'formDelete',
  'deleteQuestion',
];

TodayLook _look(String state) {
  return TodayLook.read(state, file: 'routine_look.json');
}

void main() {
  for (final tone in Tone.values) {
    for (final state in _states) {
      testWidgets('the app is the one of today in $state, in ${tone.code}', (
        tester,
      ) async {
        final look = _look(state);
        await pumpRoutines(tester, state, tone: tone);

        final differences = await lookDifferences(
          tester,
          look,
          tone: tone,
          covers: (path) => path != 'cursor' && isFormPartOfToday(state, path),
          shiftOf: (path) => formShiftFromToday(state, path),
          lettersDownOf: (path) => formLettersDown(state, path),
        );

        expect(differences, isEmpty);
        if (look.parts.containsKey('cursor')) {
          await expectCursorOfToday(tester, look, tone: tone);
        }
      }, variant: onWindows);
    }

    testWidgets('a skipped card is the one of today with the mouse on its box, '
        'in ${tone.code}', (tester) async {
      final mouse = await pumpRoutines(tester, 'hover', tone: tone);

      await mouse.moveTo(tester.getCenter(cardPart('gym@2026-12-23', 'box')));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final look = _look('hover');
      expect(look.parts, hasLength(2));
      expect(
        await lookDifferences(tester, look, tone: tone, covers: (_) => true),
        isEmpty,
      );
    }, variant: onWindows);

    for (final (name, state) in [
      ('repeat:every', 'formHover'),
      ('weekday:2', 'formHover'),
      // It has the same colors at rest. In `formDeleteHover` its letters were
      // read on the other of the two rows of a button that starts in the middle
      // of a pixel.
      ('deleteStop', 'formDelete'),
    ]) {
      testWidgets('$name is the one of today under the mouse, in '
          '${tone.code}', (tester) async {
        final mouse = await pumpRoutines(tester, state, tone: tone);

        await mouse.moveTo(tester.getCenter(formPart(name)));
        await tester.pump();
        // The colors are there, and the tooltip is not yet.
        await tester.pump(const Duration(milliseconds: 500));

        expect(
          await lookDifferences(
            tester,
            _look(state),
            tone: tone,
            covers: (path) => path == 'form/$name',
          ),
          isEmpty,
        );
      }, variant: onWindows);
    }
  }

  test('only what the form does in another way is left out', () {
    final leftOut = {
      for (final state in _states)
        for (final path in _look(state).parts.keys)
          if (!isFormPartOfToday(state, path)) '$state $path',
    };

    expect(leftOut, {
      'formPast form/submit',
      'formDelete form/cancel',
      'formDelete form/onlyThisDay',
      'formDelete form/submit',
      'formDelete form/deleteConfirm',
      'formDelete form/deleteQuestion',
    });
  });
}
