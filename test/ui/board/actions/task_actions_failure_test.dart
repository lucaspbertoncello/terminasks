import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/tasks/sample_task.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';
const String _unread = 'não deu para ler as tarefas agora.';

/// More turns than any of these actions takes.
const int _manyTurns = 1000;

/// Waits for what [act] gives, with the clock of the test standing still.
Future<T> _finish<T>(WidgetTester tester, Future<T> Function() act) async {
  final results = <T>[];
  unawaited(act().then(results.add));
  for (var turn = 0; turn < _manyTurns && results.isEmpty; turn++) {
    await tester.pump(Duration.zero);
  }
  return results.single;
}

void main() {
  for (final (name, spoil, text) in [
    (
      'a refused write',
      (ActionsScene scene) => scene.refuseChangesOf('t1'),
      _refused,
    ),
    ('a failed reading', (ActionsScene scene) => scene.breakReading(), _unread),
  ]) {
    test('$name gives null, changes nothing and only the status bar says '
        'so', () async {
      final scene = await ActionsScene.of([sampleTask()]);
      final container = scene.container;
      container.read(selectedTaskProvider.notifier).select('t2');
      await spoil(scene);

      expect(await scene.actions.toggle('t1'), isNull);

      final message = container.read(statusMessageProvider);
      expect(message?.text, text);
      expect(message?.kind, StatusMessageKind.failure);
      expect(container.read(toastProvider), isEmpty);
      expect(container.read(selectedTaskProvider), 't2');
      expect(scene.announced, [text]);
    });

    testWidgets('$name is told for 7 s', (tester) async {
      final scene = await _finish(
        tester,
        () => ActionsScene.of([sampleTask()]),
      );
      final container = scene.container;
      await _finish(tester, () => spoil(scene));

      await _finish(tester, () => scene.actions.toggle('t1'));

      await tester.pump(const Duration(milliseconds: 6999));
      expect(container.read(statusMessageProvider)?.text, text);
      await tester.pump(const Duration(milliseconds: 1));
      expect(container.read(statusMessageProvider), isNull);
    });
  }

  testWidgets('a task out of the filter is told for 2,6 s', (tester) async {
    final scene = await _finish(
      tester,
      () => ActionsScene.of([
        sampleTask(),
      ], filter: BoardFilter.empty.toggled(FilterFacet.status, 'todo')),
    );
    final container = scene.container;

    await _finish(tester, () => scene.actions.toggle('t1'));

    await tester.pump(const Duration(milliseconds: 2599));
    expect(container.read(statusMessageProvider), isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(container.read(statusMessageProvider), isNull);
  });

  test('a refused task stays as it was, and the next action is done', () async {
    final scene = await ActionsScene.of([sampleTask(), sampleTask(id: 't2')]);
    await scene.refuseChangesOf('t1');
    final actions = scene.actions;

    final changes = await Future.wait([
      actions.toggle('t1'),
      actions.move('t2', TaskStatus.doing),
    ]);

    expect(changes.first, isNull);
    expect(await scene.find('t1'), sampleTask());
    expect(changes.last?.after.status, TaskStatus.doing);
  });

  test('an action that ends after the app is gone says nothing', () async {
    final scene = await ActionsScene.of([sampleTask()]);
    final ahead = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => ahead.future));
    final change = scene.actions.toggle('t1');

    scene.container.dispose();
    ahead.complete();

    expect(await change, isNull);
    expect(scene.announced, isEmpty);
  });
}
