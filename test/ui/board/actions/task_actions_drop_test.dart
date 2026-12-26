import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/motion/task_trips_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);
final Day _wednesday = Day(2026, 12, 23);

Task _taskIn(TaskStatus status, {String id = 't1', double position = 0}) {
  return sampleTask(id: id).copyWith(
    status: status,
    position: position,
    doneOnDay: () => status == TaskStatus.done ? _today : null,
  );
}

void main() {
  test(
    'in the same column only the place is new, and nothing is said',
    () async {
      final before = _taskIn(TaskStatus.doing);
      final scene = await ActionsScene.of([
        before,
        _taskIn(TaskStatus.doing, id: 't2', position: -4),
      ]);

      final change = await scene.actions.drop(
        't1',
        to: TaskStatus.doing,
        position: -5.5,
      );

      final after = before.copyWith(position: -5.5);
      expect(change, (before: before, after: after));
      expect(await scene.find('t1'), after);
      expect(scene.announced, isEmpty);
      expect(scene.toasts, isEmpty);
    },
  );

  test('in another column of the day it takes the place it was dropped in, '
      'and the column is announced', () async {
    final before = _taskIn(TaskStatus.todo);
    final scene = await ActionsScene.of([
      before,
      _taskIn(TaskStatus.doing, id: 't2', position: -1),
      _taskIn(TaskStatus.doing, id: 't3', position: 1),
    ]);

    // Halfway between the two is the position it already had.
    await scene.actions.drop('t1', to: TaskStatus.doing, position: 0);

    expect(await scene.find('t1'), before.copyWith(status: TaskStatus.doing));
    expect(scene.announced, ['Regar as plantas: Fazendo.']);
    expect(scene.toasts, isEmpty);
  });

  test('one that goes to another day is on top of the column there, and a '
      'toast tells the day', () async {
    final before = sampleTask().copyWith(day: _wednesday, dueDay: _wednesday);
    final scene = await ActionsScene.of([
      before,
      _taskIn(TaskStatus.done, id: 't2', position: 3),
    ]);
    scene.container.read(openDayProvider.notifier).open(_wednesday);

    await scene.actions.drop('t1', to: TaskStatus.done, position: 9);

    final after = await scene.find('t1');
    expect(after?.day, _today);
    expect(after?.position, 2);
    expect(scene.toasts, ['concluída: está no feito de hoje']);
    expect(scene.announced.first, 'Regar as plantas: Feito.');
  });

  test('it begins the trip of the task, also in the same column', () async {
    final scene = await ActionsScene.of([_taskIn(TaskStatus.doing)]);
    final trips = <Map<String, TaskTrip>>[];
    scene.container.listen(taskTripsProvider, (_, now) => trips.add(now));

    final change = await scene.actions.drop(
      't1',
      to: TaskStatus.doing,
      position: 7,
    );

    expect(trips.single['t1']?.after, change?.after);
  });

  test(
    'the place counts for the day that was open when it was let go',
    () async {
      final scene = await ActionsScene.of([_taskIn(TaskStatus.todo)]);
      final ahead = Completer<void>();
      unawaited(
        scene.container.read(writeQueueProvider).run(() => ahead.future),
      );

      final change = scene.actions.drop(
        't1',
        to: TaskStatus.doing,
        position: 7,
      );
      scene.container.read(openDayProvider.notifier).open(_wednesday);
      ahead.complete();

      expect((await change)?.after.position, 7);
    },
  );

  for (final (name, to, position) in [
    ('a column that refuses it', TaskStatus.late, 4.0),
    ('the very place it had', TaskStatus.todo, 0.0),
  ]) {
    test('$name saves nothing, and gives null', () async {
      final scene = await ActionsScene.of([_taskIn(TaskStatus.todo)]);

      expect(
        await scene.actions.drop('t1', to: to, position: position),
        isNull,
      );

      expect(scene.saved, isEmpty);
      expect(scene.announced, isEmpty);
    });
  }

  test('a refused write is told in the status bar', () async {
    final scene = await ActionsScene.of([_taskIn(TaskStatus.todo)]);
    await scene.refuseChangesOf('t1');

    final change = await scene.actions.drop(
      't1',
      to: TaskStatus.doing,
      position: 4,
    );

    expect(change, isNull);
    expect(
      scene.message?.text,
      'o banco recusou a gravação; a mudança foi desfeita',
    );
    expect(scene.container.read(taskTripsProvider), isEmpty);
  });
}
