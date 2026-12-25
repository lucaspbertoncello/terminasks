import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';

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
