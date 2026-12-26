import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/actions/task_actions.dart';
import 'package:terminasks/ui/sound/app_sound.dart';
import 'package:terminasks/ui/sound/sound_player_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_task.dart';

typedef _Act = Future<Object?> Function(TaskActions actions);

final TaskDraft _plain = draftOf(sampleTask());
final TaskDraft _extreme = draftOf(
  sampleTask().copyWith(priority: TaskPriority.extreme),
);

/// `t1` to do, `lit` extreme and to do, and `done` finished today.
final _tasks = [
  sampleTask(),
  sampleTask(id: 'lit').copyWith(priority: TaskPriority.extreme),
  sampleTask(id: 'done')
      .copyWith(status: TaskStatus.done, doneOnDay: () => Day(2026, 12, 24)),
];

Future<(ActionsScene, RecordedSounds)> _sceneIn(AppView view) async {
  final sounds = RecordedSounds();
  final scene = await ActionsScene.of(
    _tasks,
    overrides: [
      initialViewProvider.overrideWithValue(view),
      soundPlayerProvider.overrideWithValue(sounds.play),
    ],
  );
  return (scene, sounds);
}

Future<Object?> _toNoon(TaskActions actions) {
  return actions.reschedule(
    't1',
    day: Day(2026, 12, 25),
    times: TaskTimes(ClockTime(12, 0), ClockTime(13, 0)),
  );
}

final List<(String, _Act, List<AppSound>)> _anywhere = [
  ('created', (a) => a.create(_plain), [AppSound.create]),
  (
    'created as extreme',
    (a) => a.create(_extreme),
    [AppSound.create, AppSound.ignite],
  ),
  ('edited', (a) => a.edit('t1', _plain), [AppSound.save]),
  (
    'raised to extreme',
    (a) => a.edit('t1', _extreme),
    [AppSound.save, AppSound.ignite],
  ),
  (
    'extreme already and edited',
    (a) => a.edit('lit', _extreme),
    [AppSound.save],
  ),
  ('deleted', (a) => a.remove('t1'), [AppSound.delete]),
];

final List<(String, _Act, List<AppSound>)> _inAgenda = [
  ('completed', (a) => a.toggle('t1'), [AppSound.complete]),
  (
    'completed, being extreme,',
    (a) => a.toggle('lit'),
    [AppSound.complete, AppSound.blowOut],
  ),
  ('reopened', (a) => a.toggle('done'), [AppSound.reopen]),
  ('moved on', (a) => a.move('t1', TaskStatus.doing), [AppSound.fly]),
];

void main() {
  for (final view in AppView.values) {
    for (final (name, act, heard) in _anywhere) {
      test('in ${view.code}, a task $name is heard once it is saved', () async {
        final (scene, sounds) = await _sceneIn(view);

        await act(scene.actions);

        expect(sounds.asked, heard);
      });
    }
  }

  for (final (name, act, heard) in _inAgenda) {
    test('in the agenda a task $name is heard once it is saved', () async {
      final (scene, sounds) = await _sceneIn(AppView.agenda);

      await act(scene.actions);

      expect(sounds.asked, heard);
    });

    test('on the board a task $name is left for the stage to play', () async {
      final (scene, sounds) = await _sceneIn(AppView.board);

      expect(await act(scene.actions), isNotNull);

      expect(sounds.asked, isEmpty);
    });
  }

  test('a block that is dropped was heard by who dragged it', () async {
    final (scene, sounds) = await _sceneIn(AppView.agenda);

    expect(await _toNoon(scene.actions), isNotNull);
    expect(sounds.asked, isEmpty);

    await scene.actions.toggle('t1');
    expect(sounds.asked, [AppSound.complete]);
  });

  for (final (name, act, heard) in [..._anywhere, ..._inAgenda]) {
    test('a task $name is not heard when it is refused, and is once it is '
        'saved', () async {
      final (scene, sounds) = await _sceneIn(AppView.agenda);
      await refuseWrites(scene.database, 'tasks');

      await act(scene.actions);
      expect(sounds.asked, isEmpty);

      await acceptWrites(scene.database);
      await act(scene.actions);
      expect(sounds.asked, heard);
    });
  }

  test('an edit of a task that is gone says nothing', () async {
    final (scene, sounds) = await _sceneIn(AppView.board);

    await scene.actions.edit('gone', _extreme);
    expect(sounds.asked, isEmpty);

    await scene.actions.edit('t1', _extreme);
    expect(sounds.asked, [AppSound.save, AppSound.ignite]);
  });
}
