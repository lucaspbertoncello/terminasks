import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/board_container.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_task.dart';

final Day _yesterday = Day(2026, 12, 23);
final Day _today = Day(2026, 12, 24);
final Day _friday = Day(2026, 12, 25);

extension on ActionsScene {
  /// Turns the day to Friday, as the app does at midnight.
  Future<void> turnDay() async {
    await container.read(tasksRepositoryProvider).rollOverTo(_friday);
    container.read(todayProvider.notifier).turnTo(_friday);
  }
}

void main() {
  test('edit saves what the form says, in the same place of the column, and '
      'says nothing', () async {
    final before = sampleTask().copyWith(position: 4);
    final scene = await ActionsScene.of([before, sampleTask(id: 't2')]);
    await boardLoaded(scene.container);
    scene.container.read(selectedTaskProvider.notifier).select('t2');

    final failure = await scene.actions.edit(
      't1',
      draftOf(before, title: 'Podar a roseira'),
    );

    expect(failure, isNull);
    expect(await scene.find('t1'), before.copyWith(title: 'Podar a roseira'));
    expect(scene.container.read(selectedTaskProvider), 't2');
    expect(scene.announced, isEmpty);
    expect(scene.container.read(dayPulseProvider), isNull);
  });

  test('edit to another day tells the date in a toast and makes the day '
      'jump', () async {
    final before = sampleTask().copyWith(position: 4);
    final scene = await ActionsScene.of([before]);

    await scene.actions.edit('t1', draftOf(before, day: _friday));

    const notice = 'tarefa movida para sex, 25 de dezembro';
    expect(
      await scene.find('t1'),
      before.copyWith(day: _friday, dueDay: _friday),
    );
    expect(scene.toasts, [notice]);
    expect(scene.message, isNull);
    expect(scene.announced, [notice]);
    expect(scene.container.read(dayPulseProvider), (count: 1, day: _friday));
  });

  for (final (name, filter) in [
    ('to another column', BoardFilter.empty),
    (
      'out of the filter',
      BoardFilter.empty.toggled(FilterFacet.status, 'todo'),
    ),
  ]) {
    test('edit that takes the task $name says nothing', () async {
      final scene = await ActionsScene.of([sampleTask()], filter: filter);
      await boardLoaded(scene.container);

      await scene.actions.edit('t1', draftOf(sampleTask(), day: _yesterday));

      expect((await scene.find('t1'))?.status, TaskStatus.late);
      expect(scene.announced, isEmpty);
      expect(scene.container.read(dayPulseProvider), isNull);
    });
  }

  test('edit of a task that the turn of the day took keeps it late, and tells '
      'its new day', () async {
    final scene = await ActionsScene.of([sampleTask()]);
    await scene.turnDay();

    await scene.actions.edit(
      't1',
      draftOf(sampleTask(), title: 'Podar a roseira'),
    );

    final after = await scene.find('t1');
    expect(after?.title, 'Podar a roseira');
    expect(after?.day, _friday);
    expect(after?.status, TaskStatus.late);
    expect(after?.lateFromDay, _today);
    expect(scene.toasts, ['tarefa movida para sex, 25 de dezembro']);
    expect(scene.container.read(dayPulseProvider), (count: 1, day: _friday));
  });

  test('edit waits for the writes before, and starts from the task and the '
      'day that they left', () async {
    final scene = await ActionsScene.of([sampleTask()]);
    unawaited(
      scene.container.read(writeQueueProvider).run(() async {
        await pumpEventQueue();
        await scene.turnDay();
      }),
    );

    await scene.actions.edit(
      't1',
      draftOf(sampleTask(), times: TaskTimes(null, ClockTime(11, 0))),
    );

    final after = await scene.find('t1');
    expect(after?.day, _friday);
    expect(after?.status, TaskStatus.late);
    expect(after?.endTime, ClockTime(11, 0));
  });

  test('edit of a task that is gone gives null, saves nothing and says '
      'nothing', () async {
    final scene = await ActionsScene.of([]);

    expect(
      await scene.actions.edit('t1', draftOf(sampleTask(), day: _friday)),
      isNull,
    );

    expect(scene.saved, isEmpty);
    expect(await scene.find('t1'), isNull);
    expect(scene.announced, isEmpty);
    expect(scene.container.read(dayPulseProvider), isNull);
  });

  test('edit with no title is a mistake in the code', () async {
    final scene = await ActionsScene.of([sampleTask()]);

    await expectLater(
      scene.actions.edit('t1', draftOf(sampleTask(), title: '')),
      throwsArgumentError,
    );
  });
}
