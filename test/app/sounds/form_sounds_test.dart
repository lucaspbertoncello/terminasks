import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_actions_provider.dart';

import '../../support/database/refused_writes.dart';
import '../../support/input/has_focus.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/sound/moment_acts.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/sound_moments.dart';
import '../../support/sound/steps/form_steps.dart';
import '../../support/sound/test_moments.dart';

// The form has no line for the note yet: these come with it, in another change.
const Set<String> _notYetHeard = {
  'formNoteOpen',
  'formNoteChoose',
  'formNoteCreate',
};

final MomentAct _tab = pressKey(LogicalKeyboardKey.tab);
final MomentAct _enter = pressKey(LogicalKeyboardKey.enter);
final MomentAct _escape = pressKey(LogicalKeyboardKey.escape);

void main() {
  testMomentsInARow('form', newFormStepsInARow);
  testMomentsInARow('form', taskFormStepsInARow);
  testMoments('form', fixedFormSteps);

  test('every moment of the form that was measured is compared', () {
    final compared = [
      ...newFormStepsInARow.keys,
      ...taskFormStepsInARow.keys,
      ...fixedFormSteps.keys,
      ..._notYetHeard,
    ];

    expect(compared, unorderedEquals(soundMoments('form').keys));
  });

  // What was not measured.
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  /// What is heard when [act] is done, after [before].
  Future<List<AppSound>> heard(
    WidgetTester tester,
    MomentAct act, {
    required List<MomentAct> before,
  }) async {
    await inOrder(before)(tester);
    await waitUntilStill(tester);
    sounds.clear();
    await act(tester);
    await waitUntilStill(tester);
    return sounds.asked;
  }

  testWidgets('a start that is erased is an error, and one that was always '
      'empty says nothing when Tab goes by', (tester) async {
    await openToday(tester, sounds);

    expect(
      await heard(
        tester,
        _tab,
        before: [openFormOf('budget'), clearHour('startField')],
      ),
      [AppSound.error],
    );
    expect(writtenInForm(tester, 'startField'), '13:00');

    expect(
      await heard(
        tester,
        inOrder([_tab, _tab]),
        // From the title to the day. The first Esc closes the list of hours.
        before: [_escape, _escape, openFormOf('bill'), _tab, _tab, _tab],
      ),
      isEmpty,
    );
    expect(writtenInForm(tester, 'startField'), isEmpty);
    expect(hasFocus(tester, formPart('endField')), isTrue);
  }, variant: onWindows);

  testWidgets('a wrong hour that is given up with the form is an error after '
      'the form closes', (tester) async {
    await openToday(tester, sounds);

    expect(
      await heard(
        tester,
        _escape,
        before: [openFormOf('budget'), clearHour('startField'), _escape],
      ),
      [AppSound.close, AppSound.error],
    );
  }, variant: onWindows);

  testWidgets('a wrong hour that Enter takes is heard before the save', (
    tester,
  ) async {
    await openToday(tester, sounds);

    expect(
      await heard(
        tester,
        _enter,
        before: [openFormOf('budget'), clearHour('startField'), _escape],
      ),
      [AppSound.error, AppSound.save],
    );
  }, variant: onWindows);

  for (final (name, ask, before) in <(String, MomentAct, List<MomentAct>)>[
    ('save', _enter, []),
    ('deletion', click(formPart('deleteConfirm')), [click(formPart('delete'))]),
  ]) {
    testWidgets('a $name that the database refuses is a single error, each '
        'time', (tester) async {
      await openToday(tester, sounds);
      final database = tester.container().read(appDatabaseProvider);
      await tester.runAsync(() => refuseWrites(database, 'tasks'));

      expect(
        await heard(tester, ask, before: [openFormOf('budget'), ...before]),
        [AppSound.error],
      );
      expect(formBox, findsOneWidget);
      expect(await heard(tester, ask, before: []), [AppSound.error]);
    }, variant: onWindows);
  }

  testWidgets('with the sound off, an hour by the arrow is silent', (
    tester,
  ) async {
    await openToday(tester, sounds);
    final arrow = pressKey(LogicalKeyboardKey.arrowDown);

    expect(
      await heard(
        tester,
        arrow,
        before: [openFormOf('budget'), click(formEditable('startField'))],
      ),
      [AppSound.tick],
    );
    expect(writtenInForm(tester, 'startField'), '13:15');

    expect(await heard(tester, arrow, before: [_turnSoundOff]), isEmpty);
    expect(writtenInForm(tester, 'startField'), '13:30');
  }, variant: onWindows);
}

/// The key is of the board, and the form is open over it.
Future<void> _turnSoundOff(WidgetTester tester) {
  return tester.container().read(soundActionsProvider).turn(isOn: false);
}
