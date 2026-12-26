import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/tasks/sample_task.dart';

void main() {
  test('remove deletes only that task, and says nothing', () async {
    final scene = await ActionsScene.of([sampleTask(), sampleTask(id: 't2')]);

    expect(await scene.actions.remove('t1'), isNull);

    expect(await scene.find('t1'), isNull);
    expect(await scene.find('t2'), isNotNull);
    expect(scene.message, isNull);
    expect(scene.toasts, isEmpty);
    expect(scene.announced, isEmpty);
  });

  test('remove gives null when the task is already gone', () async {
    final scene = await ActionsScene.of([]);

    expect(await scene.actions.remove('t1'), isNull);
  });

  for (final (view, selected, left) in [
    (AppView.agenda, 't1', null),
    (AppView.agenda, 't2', 't2'),
    (AppView.heatmap, 't1', null),
    (AppView.board, 't1', 't1'),
  ]) {
    test('in ${view.label}, with $selected selected, removing t1 leaves $left '
        'selected', () async {
      final scene = await ActionsScene.of(
        [sampleTask(), sampleTask(id: 't2')],
        overrides: [initialViewProvider.overrideWithValue(view)],
      );
      final container = scene.container;
      container.read(selectedTaskProvider.notifier).select(selected);

      await scene.actions.remove('t1');

      expect(container.read(selectedTaskProvider), left);
    });
  }

  test('a refused remove leaves the task selected', () async {
    final scene = await ActionsScene.of(
      [sampleTask()],
      overrides: [initialViewProvider.overrideWithValue(AppView.agenda)],
    );
    scene.container.read(selectedTaskProvider.notifier).select('t1');
    await scene.breakReading();

    expect(await scene.actions.remove('t1'), isNotNull);

    expect(scene.container.read(selectedTaskProvider), 't1');
  });

  test('remove waits for the writes before', () async {
    final scene = await ActionsScene.of([sampleTask()]);
    final ahead = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => ahead.future));

    final removed = scene.actions.remove('t1');
    await pumpEventQueue();
    expect(await scene.find('t1'), isNotNull);
    ahead.complete();
    await removed;

    expect(await scene.find('t1'), isNull);
  });
}
