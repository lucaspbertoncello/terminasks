import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/database/refused_writes.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_categories_panel.dart';
import '../../support/pump/pump_layers.dart';
import '../../support/pump/pump_routine_list.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/pump/pump_until_done.dart';
import '../../support/sound/moment_acts.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/sound_moments.dart';
import '../../support/sound/steps/category_steps.dart';
import '../../support/sound/steps/routine_list_steps.dart';
import '../../support/sound/test_moments.dart';

/// What the form that [edit] opens plays when [leave] is done in it.
Future<List<AppSound>> _heard(
  WidgetTester tester,
  String routine,
  List<MomentAct> leave,
) async {
  final sounds = RecordedSounds();
  await pumpRoutineListLayer(tester, playSound: sounds.play);
  await clickPart(tester, routinePart(routine, 'edit'));
  await waitUntilStill(tester);
  for (final (index, act) in leave.indexed) {
    if (index == leave.length - 1) {
      sounds.clear();
    }
    await act(tester);
    await waitUntilStill(tester);
  }
  return sounds.asked;
}

void main() {
  testMoments('panels', routineListSteps);

  test('every moment of the panels that was measured is compared', () {
    expect([
      ...categoryStepsInARow.keys,
      ...routineListSteps.keys,
    ], unorderedEquals(soundMoments('panels').keys));
  });

  // What was not measured.
  for (final (name, routine, leave, heard)
      in <(String, String, List<MomentAct>, List<AppSound>)>[
        (
          'that becomes extreme is saved and lights up',
          'plants',
          [click(formPart('priority:3')), click(formPart('submit'))],
          [AppSound.save, AppSound.ignite],
        ),
        (
          'that was extreme already is saved',
          'trash',
          [click(formPart('submit'))],
          [AppSound.save],
        ),
        (
          'that repeats no more is saved',
          'plants',
          [click(formPart('repeat:none')), click(formPart('submit'))],
          [AppSound.save],
        ),
        (
          'stopped in its form is deleted',
          'plants',
          [click(formPart('delete')), click(formPart('deleteStop'))],
          [AppSound.delete],
        ),
      ]) {
    testWidgets('a fixed task $name', (tester) async {
      expect(await _heard(tester, routine, leave), heard);
    }, variant: onWindows);
  }

  testWidgets('a stop that is refused sounds only as a failure', (
    tester,
  ) async {
    final sounds = RecordedSounds();
    final container = await pumpRoutineListLayer(
      tester,
      playSound: sounds.play,
    );
    final database = container.read(appDatabaseProvider);
    await pumpUntilDone(tester, () async {
      await refuseWrites(database, 'routine_versions');
      return true;
    });
    await clickPart(tester, routinePart('gym', 'stop'));
    await settleLayer(tester);
    sounds.clear();

    await clickPart(tester, routinePart('gym', 'confirm'));
    await settleLayer(tester);

    expect(sounds.asked, [AppSound.error]);
  }, variant: onWindows);

  testWidgets('Esc with the question of a fixed task says nothing', (
    tester,
  ) async {
    final sounds = RecordedSounds();
    await pumpRoutineListLayer(tester, playSound: sounds.play);
    await clickPart(tester, routinePart('gym', 'stop'));
    await settleLayer(tester);
    sounds.clear();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleLayer(tester);

    expect(sounds.asked, isEmpty);
  }, variant: onWindows);
}
