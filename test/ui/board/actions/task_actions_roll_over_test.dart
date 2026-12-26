import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_task.dart';

final Day _friday = Day(2026, 12, 25);

void main() {
  test('the turn of the day takes what is open to the late ones of the new '
      'day, gives it, and turns today', () async {
    final scene = await ActionsScene.of([
      sampleTask(),
      sampleTask(id: 't2').copyWith(status: TaskStatus.done),
    ]);

    final (:moved, :failure) = await scene.actions.rollOver(_friday);

    expect(failure, isNull);
    expect([for (final task in moved) task.id], ['t1']);
    final task = await scene.find('t1');
    expect((task?.day, task?.status), (_friday, TaskStatus.late));
    expect((await scene.find('t2'))?.day, sampleTask().day);
    expect(scene.container.read(todayProvider), _friday);
  });

  test('it waits for the writes asked before it, and the ones asked after it '
      'are already of the new day', () async {
    final scene = await ActionsScene.of([sampleTask()]);
    final container = scene.container;
    final days = <Day>[];
    Future<void> tellDay() async => days.add(container.read(todayProvider));

    final before = container.read(writeQueueProvider).run(tellDay);
    final turn = scene.actions.rollOver(_friday);
    final after = container.read(writeQueueProvider).run(tellDay);
    // Late for the new day, though it was asked before the turn ended.
    final creation = scene.actions.create(draftOf(sampleTask()));
    await Future.wait<Object?>([before, turn, after, creation]);

    expect(days, [Day(2026, 12, 24), _friday]);
    final tasks = container.read(tasksRepositoryProvider);
    expect(
      [for (final task in await tasks.ofDay(_friday)) task.status],
      [TaskStatus.late, TaskStatus.late],
    );
  });

  test('refused, it moves nothing and gives why, and today turns all the '
      'same', () async {
    final scene = await ActionsScene.of([sampleTask()]);
    await refuseWrites(scene.database, 'tasks');

    final (:moved, :failure) = await scene.actions.rollOver(_friday);

    expect(moved, isEmpty);
    expect(failure, isWriteFailure(isDiskFull: false));
    expect(await scene.find('t1'), sampleTask());
    expect(scene.container.read(todayProvider), _friday);
  });
}
