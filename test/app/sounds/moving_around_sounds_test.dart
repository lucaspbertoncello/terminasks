import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/input/press_character.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_agenda_day.dart';
import '../../support/pump/pump_cards.dart';
import '../../support/pump/pump_day.dart';
import '../../support/sound/moment_acts.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/steps/agenda_steps.dart';
import '../../support/sound/steps/board_steps.dart';
import '../../support/sound/steps/filter_steps.dart';
import '../../support/sound/steps/sound_steps.dart';
import '../../support/sound/test_moments.dart';
import '../../support/tasks/agenda_tasks.dart';
import '../../support/tasks/tasks_in_a_row.dart';

String? _selected(WidgetTester tester) {
  return tester.container().read(selectedTaskProvider);
}

void main() {
  testMoments('sound', soundSteps);
  testMoments('filters', filterSteps);
  testMomentsInARow('filters', filterStepsInARow);
  testMoments('board', boardSteps);
  testMomentsInARow('board', boardStepsInARow);
  testMomentsInARow('board', dayStepsInARow);
  testMoments('agenda', agendaSteps);

  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  // What today's app does and was not measured.
  for (final (name, key, tasks, selected) in [
    (
      'j on the last block of the day',
      'j',
      [timedTask('a', start: 15, end: 16)],
      'a',
    ),
    (
      'l with no block in the days to the right',
      'l',
      [timedTask('a', start: 15, end: 16)],
      'a',
    ),
    ('j in a week with no block', 'j', [anyTimeTask('any')], null),
  ]) {
    testWidgets('in the agenda, $name is heard and stays', (tester) async {
      final container = await pumpAgendaDay(
        tester,
        tasks: tasks,
        playSound: sounds.play,
      );
      if (selected != null) {
        container.read(selectedTaskProvider.notifier).select(selected);
      }

      await pressCharacter(tester, key);
      await waitUntilStill(tester);

      expect(sounds.asked, [AppSound.tick]);
      expect(_selected(tester), selected);
    }, variant: onWindows);
  }

  for (final (name, act) in [
    ('x', press('x')),
    ('space', pressKey(LogicalKeyboardKey.space)),
  ]) {
    testWidgets('$name with no card is heard and selects none', (tester) async {
      await openToday(tester, sounds);

      await act(tester);
      await waitUntilStill(tester);

      expect(sounds.asked, [AppSound.tick]);
      expect(_selected(tester), isNull);
    }, variant: onWindows);
  }

  testWidgets('G is heard also on the last card, which is already selected', (
    tester,
  ) async {
    await openToday(tester, sounds);
    tester.container().read(selectedTaskProvider.notifier).select('donate');

    await pressCharacter(tester, 'G');
    await waitUntilStill(tester);

    expect(_selected(tester), 'donate');
    expect(sounds.asked, [AppSound.tick]);
  }, variant: onWindows);

  testWidgets('a card that is pressed and pulled away is not a click', (
    tester,
  ) async {
    await openToday(tester, sounds);

    final mouse = await tester.startGesture(
      tester.getCenter(cardPart('budget', 'title')),
      kind: PointerDeviceKind.mouse,
    );
    await mouse.moveBy(const Offset(0, 40));
    await mouse.up();
    await waitUntilStill(tester);

    expect(sounds.asked, isNot(contains(AppSound.tick)));
  }, variant: onWindows);

  testWidgets('a held j is heard once for each card, and no more at the '
      'end', (tester) async {
    final key = keyOf('j');
    await pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 3),
      playSound: sounds.play,
    );

    await tester.sendKeyDownEvent(key, character: 'j');
    for (var repeat = 0; repeat < 6; repeat++) {
      await tester.sendKeyRepeatEvent(key, character: 'j');
      await tester.pump(const Duration(milliseconds: 30));
    }
    await tester.sendKeyUpEvent(key);
    await waitUntilStill(tester);

    expect(sounds.asked, List.filled(3, AppSound.tick));
  }, variant: onWindows);
}
