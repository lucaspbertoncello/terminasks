import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/data/shared/new_id/new_id_provider.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/board_container.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';
import '../../../support/tasks/sample_draft.dart';
import '../../../support/tasks/sample_task.dart';

const String _todayId = 'r1@2026-12-24';

/// The board of a routine that repeats every day, or that has [parts]. Each new
/// thing takes the next number: `new1`, `new2`.
Future<ActionsScene> _sceneOf({
  List<RoutinePart>? parts,
  BoardFilter filter = BoardFilter.empty,
  AppView view = AppView.board,
}) {
  var count = 0;
  return ActionsScene.of(
    [sampleTask()],
    parts: parts ?? [samplePart()],
    categories: [waterCategory],
    filter: filter,
    overrides: [
      newIdProvider.overrideWithValue(() => 'new${++count}'),
      initialViewProvider.overrideWithValue(view),
    ],
  );
}

void main() {
  final today = Day(2026, 12, 24);
  final draft = sampleDraft(categoryId: 'c1');

  testWidgets('saveAll is told for 1,8 s', (tester) async {
    final scene = await pumpUntilDone(tester, _sceneOf);

    await pumpUntilDone(
      tester,
      () => scene.routineActions.saveAll(_todayId, draft, Weekdays.workdays),
    );

    expect(scene.message?.text, 'salvo em todos');
    await tester.pump(const Duration(milliseconds: 1799));
    expect(scene.message, isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.message, isNull);
  });

  testWidgets('saveOnlyThisDay is told for 1,6 s', (tester) async {
    final scene = await pumpUntilDone(tester, _sceneOf);

    await pumpUntilDone(
      tester,
      () => scene.routineActions.saveOnlyThisDay(_todayId, draft),
    );

    expect(scene.message?.text, 'salvo só neste dia');
    await tester.pump(const Duration(milliseconds: 1599));
    expect(scene.message, isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.message, isNull);
  });

  test('the ordinary task that the day keeps, when the filter leaves it out, '
      'is told on the status bar too', () async {
    final scene = await _sceneOf(filter: BoardFilter.empty.withText('plantas'));
    await boardLoaded(scene.container);

    await scene.routineActions.saveAll(_todayId, draft, null);

    expect(scene.message?.text, 'criada, mas fora do filtro de agora');
    expect(scene.toasts, [
      'a repetição parou; este dia ficou como tarefa normal',
    ]);
  });

  for (final view in [AppView.agenda, AppView.heatmap]) {
    test('on the ${view.name}, which has no filter of the board, only the '
        'repetition that stopped is told', () async {
      final scene = await _sceneOf(
        filter: BoardFilter.empty.withText('plantas'),
        view: view,
      );
      await boardLoaded(scene.container);

      await scene.routineActions.saveAll(_todayId, draft, null);

      expect(scene.message, isNull);
      expect(scene.toasts, [
        'a repetição parou; este dia ficou como tarefa normal',
      ]);
    });
  }

  test('two saveAll in a row: the second finds the part that the first '
      'made', () async {
    final scene = await _sceneOf();
    final actions = scene.routineActions;

    await Future.wait([
      actions.saveAll(
        _todayId,
        sampleDraft(title: 'Podar', categoryId: 'c1'),
        Weekdays.everyDay,
      ),
      actions.saveAll(
        _todayId,
        sampleDraft(title: 'Adubar', categoryId: 'c1'),
        Weekdays.everyDay,
      ),
    ]);

    final parts = await readParts(scene.database);
    expect(parts.map((part) => part.id), ['p1', 'new1']);
    expect(parts.last.content.title, 'Adubar');
  });

  test('toggle and saveAll in a row leave the day done, with the new '
      'title', () async {
    final scene = await _sceneOf();

    await Future.wait([
      scene.actions.toggle(_todayId),
      scene.routineActions.saveAll(_todayId, draft, Weekdays.everyDay),
    ]);

    final task = await scene.find(_todayId);
    expect(task?.status, TaskStatus.done);
    expect(task?.title, 'Regar tudo');
  });

  test('the day it is counts when the change is saved, not when it is '
      'asked', () async {
    final scene = await _sceneOf();
    final container = scene.container;
    final ahead = Completer<void>();
    unawaited(container.read(writeQueueProvider).run(() => ahead.future));

    final saved = scene.routineActions.saveAll(
      _todayId,
      draft,
      Weekdays.everyDay,
    );
    await pumpEventQueue();
    container.read(todayProvider.notifier).turnTo(Day(2026, 12, 25));
    ahead.complete();
    await saved;

    final [before, after] = await readParts(scene.database);
    expect(before.untilDay, today);
    expect(after.sinceDay, Day(2026, 12, 25));
    expect(scene.message?.text, 'salvo em todos, de hoje em diante');
  });

  test('create gives the routine and its part an id each', () async {
    final scene = await _sceneOf(parts: []);

    await scene.routineActions.create(draft, Weekdays.everyDay);

    final part = (await readParts(scene.database)).single;
    expect({part.routineId, part.id}, {'new1', 'new2'});
  });
}
