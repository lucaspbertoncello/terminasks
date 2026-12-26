import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/ui/board/filters/board_filter_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/database/refused_writes.dart';
import '../../support/input/click_on.dart';
import '../../support/motion/flying_cards.dart';
import '../../support/motion/reduce_motion.dart';
import '../../support/motion/trip_scene.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_task_form.dart';
import '../../support/pump/pump_until_done.dart';
import '../../support/pump/pump_week.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';
import '../../support/sound/moment_acts.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/steps/agenda_task_steps.dart';
import '../../support/sound/steps/drag_steps.dart';
import '../../support/sound/steps/task_steps.dart';
import '../../support/sound/test_moments.dart';

const AppSound _fly = AppSound.fly;
const AppSound _complete = AppSound.complete;

void main() {
  testMomentsInARow('board', taskStepsInARow);
  testMomentsInARow('board', awayTaskStepsInARow);
  testMomentsInARow('drag', dragStepsInARow);
  testMomentsInARow('agenda', agendaTaskStepsInARow);

  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  // What today's app does and was not measured.
  testWidgets('a task is heard as it takes off, and what came of it only when '
      'it lands', (tester) async {
    final container = await pumpTwoTasks(tester, playSound: sounds.play);
    sounds.clear();

    await takeOff(tester, container);
    expect(sounds.asked, [_fly]);

    await landCopy(tester, 't1');
    await tester.pump(wholeFlight);
    expect(sounds.asked, [_fly, _complete]);
  });

  testWidgets('one that the database refuses is heard only as a failure, and '
      'the next one as it flies', (tester) async {
    final container = await pumpTwoTasks(tester, playSound: sounds.play);
    final database = container.read(appDatabaseProvider);
    await tester.runAsync(() => refuseChanges(database, 't1'));
    sounds.clear();

    await clickOn(tester, cardPart('t1', 'box'));
    await waitUntilStill(tester);
    expect(sounds.asked, [AppSound.error]);
    sounds.clear();

    await clickOn(tester, cardPart('t2', 'box'));
    await waitUntilStill(tester);
    expect(sounds.asked, [_fly, _complete]);
  });

  testWidgets('one that is reopened in the air lands only as reopened', (
    tester,
  ) async {
    final container = await pumpTwoTasks(tester, playSound: sounds.play);
    sounds.clear();

    await takeOff(tester, container);
    await pumpUntilDone(tester, () => container.toggle('t1'));
    await waitForDatabase(tester);
    expect(sounds.asked, [_fly, _fly]);

    await tester.pump(wholeFlight);
    expectLanded(tester, container);
    expect(sounds.asked, [_fly, _fly, AppSound.reopen]);
  });

  testWidgets('one whose day is left in the middle of the flight never '
      'lands', (tester) async {
    final container = await pumpTwoTasks(tester, playSound: sounds.play);
    sounds.clear();

    await takeOff(tester, container);
    container.open(saturday);
    await waitForDatabase(tester);
    await tester.pump(wholeFlight);

    expect(sounds.asked, [_fly, AppSound.navigate]);
  });

  testWidgets('one that the filter hides in the middle of the flight never '
      'lands, and does not take off again', (tester) async {
    final container = await pumpTwoTasks(tester, playSound: sounds.play);
    sounds.clear();

    await takeOff(tester, container);
    expect(sounds.asked, [_fly]);
    container.read(boardFilterProvider.notifier).search('nenhuma assim');
    await waitUntilStill(tester);

    expect(sounds.asked, [_fly]);
    expect(cardPart('t1'), findsNothing);
  });

  testWidgets('two that are completed in a row are heard one by one', (
    tester,
  ) async {
    final container = await pumpTwoTasks(tester, playSound: sounds.play);
    sounds.clear();

    await pumpUntilDone(tester, () => container.toggle('t1'));
    await pumpUntilDone(tester, () => container.toggle('t2'));
    await waitForDatabase(tester);
    await tester.pump(wholeFlight);

    expectAllLanded(tester, container);
    expect(sounds.asked, [_fly, _fly, _complete, _complete]);
  });

  testWidgets('with motion reduced nothing flies: what flies and what lands '
      'are heard at once', (tester) async {
    reduceMotion(tester);
    await openToday(tester, sounds);
    await goToTask('budget')(tester);
    sounds.clear();

    await press('x')(tester);
    await waitForDatabase(tester);

    expect(sounds.asked, [_fly, _complete]);
    await waitUntilStill(tester);
    expect(sounds.asked, [_fly, _complete]);
  }, variant: onWindows);

  testWidgets('with motion reduced a task that goes to another day does not '
      'fly', (tester) async {
    reduceMotion(tester);
    await openToday(tester, sounds);
    await openDayTab(tester, today.addDays(1));
    await goToTask('lunch')(tester);
    sounds.clear();

    await press('x')(tester);
    await waitUntilStill(tester);

    expect(sounds.asked, [_complete]);
  }, variant: onWindows);

  testWidgets('a fixed task that repeats no more is only saved', (
    tester,
  ) async {
    await pumpDay(
      tester,
      parts: [samplePart()],
      categories: [waterCategory],
      playSound: sounds.play,
    );

    await inOrder([press('j'), press('e'), click(formPart('repeat:none'))])(
      tester,
    );
    sounds.clear();
    await click(formPart('submit'))(tester);
    await waitUntilStill(tester);

    expect(sounds.asked, [AppSound.save]);
  }, variant: onWindows);
}
