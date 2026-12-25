import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/board_container.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';

void main() {
  final today = Day(2026, 12, 24);
  final yesterday = Day(2026, 12, 23);
  late ActionsScene scene;

  setUp(() async {
    scene = await ActionsScene.of(
      const [],
      parts: [samplePart()],
      categories: [waterCategory],
    );
  });

  test('toggle completes a day that nobody touched and reopens it, the same '
      'selected card on the same day', () async {
    final container = scene.container;
    final before = occurrenceOf(samplePart(), today);
    container.listen(selectedCardProvider, (_, _) {});
    await boardLoaded(container);
    container.read(selectedTaskProvider.notifier).select(before.id);
    expect(container.read(selectedCardProvider), before);

    final completed = await scene.actions.toggle(before.id);
    await pumpEventQueue();

    final done = before.copyWith(
      status: TaskStatus.done,
      doneOnDay: () => today,
      position: completed?.after.position,
    );
    expect(completed, (before: before, after: done));
    expect(container.read(selectedCardProvider), done);

    final reopened = await scene.actions.toggle(before.id);
    await pumpEventQueue();

    expect(reopened?.after.status, TaskStatus.todo);
    expect(reopened?.after.day, today);
    expect(container.read(selectedCardProvider), reopened?.after);
  });

  test('two toggles in a row leave a day that nobody touched to do', () async {
    final id = occurrenceId((routineId: 'r1', day: today));

    await Future.wait([scene.actions.toggle(id), scene.actions.toggle(id)]);

    expect(scene.saved.map((task) => task.status), [
      TaskStatus.done,
      TaskStatus.todo,
    ]);
    expect((await scene.find(id))?.status, TaskStatus.todo);
  });

  test(
    'toggle completes the skipped one of yesterday on its own day',
    () async {
      final id = occurrenceId((routineId: 'r1', day: yesterday));

      await scene.actions.toggle(id);

      final after = await scene.find(id);
      expect(after?.status, TaskStatus.done);
      expect(after?.day, yesterday);
      expect(after?.doneOnDay, today);
    },
  );

  test('move takes a day that nobody touched to doing', () async {
    final id = occurrenceId((routineId: 'r1', day: today));

    final change = await scene.actions.move(id, TaskStatus.doing);

    expect(change?.after.status, TaskStatus.doing);
    expect(await scene.find(id), change?.after);
  });
}
