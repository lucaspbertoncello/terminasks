import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/database/day_turn_scene.dart';
import '../../../support/fakes/fake_turn_motion.dart';
import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

final DateTime _midnight = DateTime(2026, 12, 25);

void main() {
  late RecordedSounds sounds;

  setUp(() => sounds = RecordedSounds());

  Future<DayTurnScene> sceneOf(TaskStatus status, {DateTime? start}) {
    return DayTurnScene.of(
      tasksInARow(status, 1),
      start: start,
      overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
    );
  }

  for (final (name, status) in [
    ('with a task to take', TaskStatus.todo),
    ('with none', TaskStatus.done),
  ]) {
    test('with no board on the screen, a day that turns $name is heard once, '
        'and not as a day that opens', () async {
      final scene = await sceneOf(status);

      await scene.reach(_midnight);

      expect(scene.openDay, Day(2026, 12, 25));
      expect(sounds.asked, [AppSound.dayTurn]);
    });
  }

  test('it is heard as the turn begins, before the cards leave', () async {
    final scene = await sceneOf(TaskStatus.todo);
    final motion = FakeTurnMotion(
      onAsked: (_) => sounds.play(AppSound.lateArrival),
    );
    scene.container.read(dayTurningProvider.notifier).attach(motion);

    await scene.reach(_midnight);

    expect(sounds.asked, [AppSound.dayTurn, AppSound.lateArrival]);
    motion.endLeaving();
    await scene.settle();
    motion.endArriving();
    await scene.settle();
    expect(sounds.asked, [
      AppSound.dayTurn,
      AppSound.lateArrival,
      AppSound.lateArrival,
    ]);
  });

  test('an app that opens is not heard, and one that opens as midnight strikes '
      'is: the day turned with it on', () async {
    final opened = await sceneOf(TaskStatus.todo);
    await opened.settle();
    expect(sounds.asked, isEmpty);

    final late = await sceneOf(TaskStatus.todo, start: _midnight);
    await late.settle();
    expect(late.openDay, Day(2026, 12, 25));
    expect(sounds.asked, [AppSound.dayTurn]);
  });

  test('a clock that is put back opens its day in silence, and is heard when '
      'it turns again', () async {
    final scene = await sceneOf(TaskStatus.todo);

    await scene.reach(DateTime(2026, 12, 23, 23, 50));
    expect(scene.openDay, Day(2026, 12, 23));
    expect(sounds.asked, isEmpty);

    await scene.reach(DateTime(2026, 12, 24));
    expect(scene.openDay, sampleTask().day);
    expect(sounds.asked, [AppSound.dayTurn]);
  });
}
