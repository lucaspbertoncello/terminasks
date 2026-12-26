import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/actions/routine_actions.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';
import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_draft.dart';
import '../../../support/tasks/sample_task.dart';

typedef _Act = Future<WriteFailure?> Function(
  RoutineActions actions,
  TaskDraft draft,
);

/// The one of today of the routine of the scene, which is not extreme.
const String _todayId = 'r1@2026-12-24';

final TaskDraft _plain = sampleDraft(categoryId: 'c1');
final TaskDraft _extreme = draftOf(
  sampleTask().copyWith(priority: TaskPriority.extreme),
);

const String _onlyThisDay = 'a change of only this day';

const List<AppSound> _saved = [AppSound.save];
const List<AppSound> _savedLit = [AppSound.save, AppSound.ignite];
const List<AppSound> _deleted = [AppSound.delete];

final List<(String, _Act, List<AppSound>, List<AppSound>)> _acts = [
  (
    'a routine that is created',
    (actions, draft) => actions.create(draft, Weekdays.everyDay),
    [AppSound.create],
    [AppSound.create, AppSound.ignite],
  ),
  (
    'an ordinary task that begins to repeat',
    (actions, draft) => actions.repeat('t1', draft, Weekdays.everyDay),
    _saved,
    _savedLit,
  ),
  (
    'a change of every day',
    (actions, draft) => actions.saveAll(_todayId, draft, Weekdays.workdays),
    _saved,
    _savedLit,
  ),
  (
    'a routine that repeats no more, which leaves an ordinary task,',
    (actions, draft) => actions.saveAll(_todayId, draft, null),
    _saved,
    _savedLit,
  ),
  (
    _onlyThisDay,
    (actions, draft) => actions.saveOnlyThisDay(_todayId, draft),
    _saved,
    _savedLit,
  ),
  (
    'a routine that is stopped',
    (actions, _) => actions.stop(_todayId),
    _deleted,
    _deleted,
  ),
];

Future<(ActionsScene, RecordedSounds)> _sceneOf({RoutinePart? part}) async {
  final sounds = RecordedSounds();
  final scene = await ActionsScene.of(
    [sampleTask()],
    parts: [part ?? samplePart()],
    categories: [waterCategory],
    overrides: [soundPlayerProvider.overrideWithValue(sounds.play)],
  );
  return (scene, sounds);
}

void main() {
  for (final (name, act, heard, lit) in _acts) {
    final table = name == _onlyThisDay ? 'tasks' : 'routines';

    test('$name is heard once', () async {
      final (scene, sounds) = await _sceneOf();

      await act(scene.routineActions, _plain);

      expect(sounds.asked, heard);
    });

    test('$name with a draft that is extreme is heard as such', () async {
      final (scene, sounds) = await _sceneOf();

      await act(scene.routineActions, _extreme);

      expect(sounds.asked, lit);
    });

    test('$name is not heard when it is refused, and is once it is '
        'saved', () async {
      final (scene, sounds) = await _sceneOf();
      await refuseWrites(scene.database, table);

      expect(await act(scene.routineActions, _plain), isNotNull);
      expect(sounds.asked, isEmpty);

      await acceptWrites(scene.database);
      expect(await act(scene.routineActions, _plain), isNull);
      expect(sounds.asked, heard);
    });
  }

  test('a day of a routine that was extreme already does not light '
      'up', () async {
    final (scene, sounds) = await _sceneOf();
    final actions = scene.routineActions;
    await actions.saveOnlyThisDay(_todayId, _extreme);
    expect(sounds.asked, _savedLit);
    sounds.clear();

    await actions.saveOnlyThisDay(_todayId, _extreme);

    expect(sounds.asked, _saved);
  });

  test('a day of a routine that is over is saved as only this day', () async {
    final (scene, sounds) = await _sceneOf(
      part: samplePart(untilDay: Day(2026, 12, 22)),
    );

    await scene.routineActions.saveAll(
      'r1@2026-12-22',
      _extreme,
      Weekdays.everyDay,
    );

    expect(sounds.asked, _savedLit);
  });

  test('a task that is gone says nothing', () async {
    final (scene, sounds) = await _sceneOf();
    final actions = scene.routineActions;

    await actions.repeat('gone', _extreme, Weekdays.everyDay);
    await actions.saveAll('gone', _extreme, null);
    await actions.saveOnlyThisDay('gone', _extreme);
    await actions.stop('gone');
    expect(sounds.asked, isEmpty);

    await actions.stop(_todayId);
    expect(sounds.asked, _deleted);
  });
}
