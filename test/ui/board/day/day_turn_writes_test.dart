import 'dart:async';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/drag/card_drag_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/day_turn_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/tasks/sample_task.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

final Day _thursday = Day(2026, 12, 24);
final Day _friday = Day(2026, 12, 25);
final DateTime _midnight = DateTime(2026, 12, 25);

void main() {
  test('the turn waits for the writes asked before it', () async {
    final scene = await DayTurnScene.of([sampleTask()]);
    final gate = Completer<void>();
    final before = scene.container
        .read(writeQueueProvider)
        .run(() => gate.future);

    scene.go(_midnight);
    await pumpEventQueue();
    expect(scene.today, _thursday);
    expect((await scene.board.find('t1'))?.day, _thursday);

    gate.complete();
    await before;
    await scene.settle();
    expect(scene.today, _friday);
    expect((await scene.board.find('t1'))?.day, _friday);
  });

  test('a form opened while the turn waits for the writes keeps the day under '
      'it', () async {
    final scene = await DayTurnScene.of([sampleTask()]);
    final gate = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => gate.future));
    scene.go(_midnight);
    await pumpEventQueue();

    scene.container
        .read(openLayerProvider.notifier)
        .open(const TaskFormLayer(NewTaskTarget()));
    gate.complete();
    await scene.settle();

    expect((scene.today, scene.openDay), (_friday, _thursday));
    expect((await scene.board.find('t1'))?.day, _friday);
    expect(scene.board.toasts, hasLength(1));
  });

  test('a turn that the database refuses still changes today, moves no task '
      'and says why on the bar', () async {
    final scene = await DayTurnScene.of([sampleTask()]);
    await refuseWrites(scene.board.database, 'tasks');

    await scene.reach(_midnight);

    expect((scene.today, scene.openDay), (_friday, _friday));
    expect(await scene.board.find('t1'), sampleTask());
    final message = scene.board.message;
    expect(
      (message?.text, message?.kind),
      (_refused, StatusMessageKind.failure),
    );
    expect(scene.board.toasts, isEmpty);
    expect(scene.isTurning, isFalse);
  });

  test('the next turn takes what the refused one left', () async {
    final scene = await DayTurnScene.of([sampleTask()]);
    await refuseWrites(scene.board.database, 'tasks');
    await scene.reach(_midnight);
    await acceptWrites(scene.board.database);

    await scene.reach(DateTime(2026, 12, 26));

    final task = await scene.board.find('t1');
    expect((task?.day, task?.status), (Day(2026, 12, 26), TaskStatus.late));
  });

  test('with a card in the hand the whole turn waits, until it is '
      'back', () async {
    final scene = await DayTurnScene.of([sampleTask()]);
    final drag = scene.container.read(cardDragProvider.notifier)
      ..start(
        sampleTask(),
        from: Rect.zero,
        pointer: Offset.zero,
        isNarrow: false,
        place: 0,
      );

    await scene.reach(_midnight);
    expect((scene.today, scene.openDay), (_thursday, _thursday));
    expect((await scene.board.find('t1'))?.day, _thursday);
    expect(scene.board.toasts, isEmpty);

    drag
      ..cancel()
      ..end();
    await scene.settle();
    expect((scene.today, scene.openDay), (_friday, _friday));
    expect((await scene.board.find('t1'))?.day, _friday);
    expect(scene.board.toasts, hasLength(1));
  });
}
