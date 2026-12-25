import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_draft.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/board_container.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_task.dart';

const String _outsideFilter = 'criada, mas fora do filtro de agora';

final Day _today = Day(2026, 12, 24);
final Day _monday = Day(2026, 12, 28);
final TaskDraft _draft = draftOf(sampleTask());

final BoardFilter _onlyDone = BoardFilter.empty.toggled(
  FilterFacet.status,
  'done',
);

/// The board with [tasks], where the new task is called `new`.
Future<ActionsScene> _sceneOf(
  List<Task> tasks, {
  BoardFilter filter = BoardFilter.empty,
}) async {
  final scene = await ActionsScene.of(
    tasks,
    filter: filter,
    overrides: [newIdProvider.overrideWithValue(() => 'new')],
  );
  await boardLoaded(scene.container);
  return scene;
}

void main() {
  test('create puts the task on top of the ones to do, says nothing and keeps '
      'the selection', () async {
    final scene = await _sceneOf([
      sampleTask().copyWith(position: -4),
      sampleTask(id: 't2').copyWith(status: TaskStatus.doing, position: -9),
    ]);
    scene.container.read(selectedTaskProvider.notifier).select('t2');

    expect(await scene.actions.create(_draft), isNull);

    expect(
      await scene.find('new'),
      sampleTask(id: 'new').copyWith(position: -5),
    );
    expect(scene.container.read(selectedTaskProvider), 't2');
    expect(scene.message, isNull);
    expect(scene.toasts, isEmpty);
    expect(scene.announced, isEmpty);
    expect(scene.container.read(dayPulseProvider), isNull);
  });

  test('create for a day that is gone puts the task on top of the late ones '
      'of today', () async {
    final yesterday = Day(2026, 12, 23);
    final late = sampleTask().copyWith(status: TaskStatus.late);
    final scene = await _sceneOf([
      late.copyWith(position: 3),
      sampleTask(id: 't2').copyWith(position: -9),
      sampleTask(id: 't3').copyWith(day: yesterday, position: -20),
    ]);

    await scene.actions.create(draftOf(sampleTask(), day: yesterday));

    expect(
      await scene.find('new'),
      sampleTask(id: 'new').copyWith(
        status: TaskStatus.late,
        dueDay: yesterday,
        lateFromDay: () => yesterday,
        position: 2,
      ),
    );
    expect(scene.toasts, isEmpty);
  });

  testWidgets('create of a task that the filter leaves out is told on the '
      'status bar for 3,2 s', (tester) async {
    final scene = await pumpUntilDone(
      tester,
      () => _sceneOf([], filter: _onlyDone),
    );

    await pumpUntilDone(tester, () => scene.actions.create(_draft));

    expect(scene.message?.text, _outsideFilter);
    expect(scene.message?.kind, StatusMessageKind.info);
    expect(scene.toasts, isEmpty);
    expect(scene.announced, [_outsideFilter]);
    await tester.pump(const Duration(milliseconds: 3199));
    expect(scene.message, isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.message, isNull);
  });

  test('create in another day tells the date in a toast and makes the day '
      'jump, whatever the filter', () async {
    final scene = await _sceneOf([], filter: _onlyDone);

    await scene.actions.create(draftOf(sampleTask(), day: _monday));

    const notice = 'tarefa marcada para seg, 28 de dezembro';
    expect(scene.toasts, [notice]);
    expect(scene.message, isNull);
    expect(scene.announced, [notice]);
    expect(scene.container.read(dayPulseProvider), (count: 1, day: _monday));
    expect((await scene.find('new'))?.day, _monday);
  });

  test('create in today, with another day open, tells the date too', () async {
    final scene = await _sceneOf([]);
    scene.container.read(openDayProvider.notifier).open(_monday);

    await scene.actions.create(_draft);

    expect(scene.toasts, ['tarefa marcada para qui, 24 de dezembro']);
    expect(scene.container.read(dayPulseProvider), (count: 1, day: _today));
  });

  test('create waits for the writes before, and uses the day it is by '
      'then', () async {
    final scene = await _sceneOf([]);
    final container = scene.container;
    final ahead = Completer<void>();
    unawaited(container.read(writeQueueProvider).run(() => ahead.future));

    final created = scene.actions.create(_draft);
    await pumpEventQueue();
    expect(await scene.find('new'), isNull);
    container.read(todayProvider.notifier).turnTo(Day(2026, 12, 25));
    ahead.complete();
    await created;

    final task = await scene.find('new');
    expect(task?.day, Day(2026, 12, 25));
    expect(task?.lateFromDay, _today);
  });

  test('create says nothing when another day was opened before the task was '
      'saved in its day', () async {
    final scene = await _sceneOf([], filter: _onlyDone);
    final created = scene.actions.create(_draft);

    scene.container.read(openDayProvider.notifier).open(_monday);
    await created;

    expect(scene.message, isNull);
    expect(scene.toasts, isEmpty);
  });

  test('create with no title is a mistake in the code', () async {
    final scene = await _sceneOf([]);

    await expectLater(
      scene.actions.create(draftOf(sampleTask(), title: ' ')),
      throwsArgumentError,
    );
  });
}
