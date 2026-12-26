import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_task.dart';

/// The trips of [scene] each time they change, beside how many tasks had been
/// saved by then.
List<({Map<String, TaskTrip> trips, int savedCount})> _follow(
  ActionsScene scene,
) {
  final changes = <({Map<String, TaskTrip> trips, int savedCount})>[];
  scene.container.listen(
    taskTripsProvider,
    (_, trips) => changes.add((trips: trips, savedCount: scene.saved.length)),
  );
  return changes;
}

void main() {
  for (final (name, act) in [
    ('toggle', (ActionsScene scene) => scene.actions.toggle('t1')),
    (
      'move',
      (ActionsScene scene) => scene.actions.move('t1', TaskStatus.doing),
    ),
  ]) {
    test('$name begins the trip of the task, as it will be, before saving '
        'it', () async {
      final scene = await ActionsScene.of([sampleTask()]);
      final changes = _follow(scene);

      final after = (await act(scene))!.after;

      final (:trips, :savedCount) = changes.single;
      expect(trips['t1']?.before, sampleTask());
      expect(trips['t1']?.after, after);
      expect(savedCount, 0);
      expect(scene.saved, [after]);
    });

    test('$name ends the trip when the write is refused', () async {
      final scene = await ActionsScene.of([sampleTask()]);
      await scene.refuseChangesOf('t1');
      final changes = _follow(scene);

      expect(await act(scene), isNull);

      expect(changes, hasLength(2));
      expect(changes.last.trips, isEmpty);
    });
  }

  test('a column that refuses the task, the one it is in and an edit begin no '
      'trip', () async {
    final scene = await ActionsScene.of([sampleTask()]);
    final changes = _follow(scene);

    await scene.actions.move('t1', TaskStatus.late);
    await scene.actions.move('t1', TaskStatus.todo);
    await scene.actions.edit('t1', draftOf(sampleTask(), title: 'Podar'));

    expect(scene.saved, hasLength(1));
    expect(changes, isEmpty);
  });

  for (final view in [AppView.agenda, AppView.heatmap]) {
    test('with the ${view.name} on screen, which has no card to fly, nothing '
        'begins a trip', () async {
      final scene = await ActionsScene.of(
        [sampleTask()],
        overrides: [initialViewProvider.overrideWithValue(view)],
      );
      final changes = _follow(scene);

      await scene.actions.move('t1', TaskStatus.doing);
      await scene.actions.toggle('t1');

      expect(scene.saved, hasLength(2));
      expect(changes, isEmpty);
    });
  }
}
