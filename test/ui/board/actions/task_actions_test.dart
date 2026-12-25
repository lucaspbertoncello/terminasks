import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/actions/task_actions.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);
final Day _saturday = Day(2026, 12, 26);

Task _taskIn(TaskStatus status, {String id = 't1', double position = 0}) {
  return sampleTask(id: id).copyWith(
    status: status,
    position: position,
    doneOnDay: () => status == TaskStatus.done ? _today : null,
  );
}

void main() {
  test('move takes the task to the top of the column, and gives how it was '
      'and how it is', () async {
    final before = _taskIn(TaskStatus.todo);
    final scene = await ActionsScene.of([
      before,
      _taskIn(TaskStatus.doing, id: 't2', position: -4),
      _taskIn(TaskStatus.done, id: 't3', position: -9),
    ]);

    final change = await scene.actions.move('t1', TaskStatus.doing);

    final after = before.copyWith(status: TaskStatus.doing, position: -5);
    expect(change, (before: before, after: after));
    expect(await scene.find('t1'), after);
  });

  test('toggle completes, on top of the ones done on the day it falls '
      'in', () async {
    final before = sampleTask().copyWith(day: _saturday, dueDay: _saturday);
    final scene = await ActionsScene.of([
      before,
      _taskIn(TaskStatus.done, id: 't2', position: 3),
      _taskIn(TaskStatus.done, id: 't3', position: -9).copyWith(day: _saturday),
    ]);

    final change = await scene.actions.toggle('t1');

    final after = before.copyWith(
      day: _today,
      status: TaskStatus.done,
      position: 2,
      doneOnDay: () => _today,
    );
    expect(change, (before: before, after: after));
    expect(await scene.find('t1'), after);
  });

  test('toggle reopens a done one', () async {
    final scene = await ActionsScene.of([_taskIn(TaskStatus.done)]);

    final change = await scene.actions.toggle('t1');

    expect(change?.after.status, TaskStatus.todo);
    expect((await scene.find('t1'))?.doneOnDay, isNull);
  });

  group('gives null, saves nothing and says nothing', () {
    for (final (name, act) in [
      (
        'to complete a task that is gone',
        (TaskActions actions) => actions.toggle('gone'),
      ),
      (
        'to move a task that is gone',
        (TaskActions actions) => actions.move('gone', TaskStatus.doing),
      ),
      (
        'to move to a column that refuses it',
        (TaskActions actions) => actions.move('t1', TaskStatus.late),
      ),
      (
        'to move to its own column',
        (TaskActions actions) => actions.move('t1', TaskStatus.todo),
      ),
    ]) {
      test(name, () async {
        final scene = await ActionsScene.of([_taskIn(TaskStatus.todo)]);

        expect(await act(scene.actions), isNull);

        expect(scene.saved, isEmpty);
        expect(scene.announced, isEmpty);
      });
    }
  });

  group('in the queue of writes,', () {
    for (final from in [TaskStatus.todo, TaskStatus.doing]) {
      test('two toggles in a row take a task from ${from.code} to the top of '
          'todo', () async {
        final scene = await ActionsScene.of([
          _taskIn(from),
          _taskIn(TaskStatus.todo, id: 't2', position: -2),
        ]);
        final actions = scene.actions;

        await Future.wait([actions.toggle('t1'), actions.toggle('t1')]);

        expect(scene.saved.map((task) => task.status), [
          TaskStatus.done,
          TaskStatus.todo,
        ]);
        final after = await scene.find('t1');
        expect(after, _taskIn(TaskStatus.todo, position: -3));
      });
    }

    test('an action starts from what the ones before left, on the day it '
        'is by then', () async {
      final scene = await ActionsScene.of([_taskIn(TaskStatus.todo)]);
      final container = scene.container;
      final ahead = Completer<void>();
      unawaited(container.read(writeQueueProvider).run(() => ahead.future));

      final change = scene.actions.toggle('t1');
      await pumpEventQueue();
      expect(scene.saved, isEmpty);
      final edited = _taskIn(TaskStatus.todo).copyWith(title: 'Podar a rosa');
      await container.read(tasksRepositoryProvider).save(edited);
      container.read(todayProvider.notifier).turnTo(Day(2026, 12, 25));
      ahead.complete();

      final after = (await change)?.after;
      expect(after?.title, 'Podar a rosa');
      expect(after?.day, Day(2026, 12, 25));
    });
  });
}
