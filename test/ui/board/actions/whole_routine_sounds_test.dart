import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/whole_routine_scene.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/sound/recorded_sounds.dart';

final TaskDraft _extreme = TaskDraft(
  title: 'Regar as plantas',
  description: '',
  day: wholeToday,
  times: TaskTimes.anyTime,
  priority: TaskPriority.extreme,
  categoryId: null,
  note: null,
);

Future<(ActionsScene, RecordedSounds)> _scene({
  TaskPriority dayPriority = TaskPriority.high,
}) async {
  final sounds = RecordedSounds();
  final scene = await wholeRoutineScene(
    parts: [samplePart()],
    tasks: [routineTaskOn(wholeToday).copyWith(priority: dayPriority)],
    overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
  );
  return (scene, sounds);
}

void main() {
  test('the routine lights up by its part, whatever the priority of the task '
      'of the day', () async {
    final (scene, sounds) = await _scene(dayPriority: TaskPriority.extreme);

    await scene.routineActions.saveWhole('r1', _extreme, Weekdays.everyDay);

    expect(sounds.asked, [AppSound.save, AppSound.ignite]);
  });

  test('a routine that is gone says nothing', () async {
    final (scene, sounds) = await _scene();

    await scene.routineActions.saveWhole('other', _extreme, Weekdays.everyDay);
    await scene.routineActions.stopWhole('other');
    await scene.routineActions.stopFromList('other');

    expect(sounds.asked, isEmpty);
  });

  test('stopped from the list, it is heard as deleted', () async {
    final (scene, sounds) = await _scene();

    await scene.routineActions.stopFromList('r1');

    expect(sounds.asked, [AppSound.delete]);
  });
}
