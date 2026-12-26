import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/database/app_database_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/sound/app_sound.dart';

import '../../support/database/refused_writes.dart';
import '../../support/drag/card_in_hand.dart';
import '../../support/fakes/held_tasks_repository.dart';
import '../../support/motion/flying_cards.dart';
import '../../support/motion/moving_card.dart';
import '../../support/motion/reduce_motion.dart';
import '../../support/motion/trip_scene.dart';
import '../../support/platform/on_windows.dart';
import '../../support/pump/pump_day.dart';
import '../../support/pump/pump_week.dart';
import '../../support/sound/recorded_sounds.dart';
import '../../support/sound/steps/drag_steps.dart';
import '../../support/sound/test_moments.dart';
import '../../support/tasks/tasks_in_a_row.dart';

const AppSound _pickUp = AppSound.pickUp;
const AppSound _drop = AppSound.drop;

/// Has the database answer what waits for it, and refuse the change of `task0`
/// unless it [accepts].
Future<void> _answer(
  WidgetTester tester,
  ProviderContainer container, {
  required bool accepts,
}) async {
  if (!accepts) {
    final database = container.read(appDatabaseProvider);
    await tester.runAsync(() => refuseChanges(database, 'task0'));
  }
  final tasks = container.read(tasksRepositoryProvider) as HeldTasksRepository;
  tasks.answer();
  await settleDrop(tester);
}

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  Future<ProviderContainer> pumpHeld(WidgetTester tester) {
    return pumpDay(
      tester,
      tasks: tasksInARow(TaskStatus.todo, 3),
      playSound: sounds.play,
      overrides: [heldTasksRepository],
    );
  }

  for (final (accepts, heard) in [
    (true, [_pickUp, AppSound.complete]),
    (false, [_pickUp, AppSound.error]),
  ]) {
    testWidgets('a card dropped in another column waits for the database to be '
        'heard, and only the failure is when it refuses: '
        '${accepts ? 'accepted' : 'refused'}', (tester) async {
      final container = await pumpHeld(tester);

      await dragCard('task0', TaskStatus.done)(tester);
      await tester.pump(wholeFall);
      await tester.pump(wholeFlight);
      expect(sounds.asked, [_pickUp]);

      await _answer(tester, container, accepts: accepts);
      expect(sounds.asked, heard);
      expectAllLanded(tester, container);
    });
  }

  for (final (accepts, heard) in [
    (true, [_pickUp, _drop]),
    (false, [_pickUp, _drop, AppSound.error]),
  ]) {
    testWidgets('one dropped in its own column is heard as it lands, before '
        'the database answers: ${accepts ? 'accepted' : 'refused'}', (
      tester,
    ) async {
      final container = await pumpHeld(tester);

      final hand = await CardInHand.take(tester, 'task0');
      final last = slotOf(tester, 'task2');
      await hand.bringTo(last.center + const Offset(0, 60));
      expect(cardsIn(tester, TaskStatus.todo).last, 'task0');
      await hand.drop();
      expect(sounds.asked, [_pickUp]);
      await tester.pump(wholeFall);
      expect(sounds.asked, [_pickUp, _drop]);

      await _answer(tester, container, accepts: accepts);
      expect(sounds.asked, heard);
    });
  }

  testWidgets('dropped as done on another day it is heard once, and the '
      'flight to the tab of today is mute', (tester) async {
    await openToday(tester, sounds);
    await openDayTab(tester, saturday);
    sounds.clear();

    await dragCard('bike', TaskStatus.done)(tester);
    await tester.pump(wholeFall);
    await waitForDatabase(tester);
    expect(flyingCopy('bike'), findsOneWidget);
    expect(sounds.asked, [_pickUp, AppSound.complete]);

    await waitUntilStill(tester);
    expect(flyingCopy('bike'), findsNothing);
    expect(sounds.asked, [_pickUp, AppSound.complete]);
  }, variant: onWindows);

  for (final (id, day, where) in [
    ('budget', today, 'today'),
    ('bike', saturday, 'another day'),
  ]) {
    testWidgets('with motion reduced a card of $where dropped as done is heard '
        'once', (tester) async {
      reduceMotion(tester);
      await openToday(tester, sounds);
      await openDayTab(tester, day);
      sounds.clear();

      await dragCard(id, TaskStatus.done)(tester);
      await waitUntilStill(tester);

      expect(sounds.asked, [_pickUp, AppSound.complete]);
    }, variant: onWindows);
  }
}
