import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';
import 'package:terminasks/ui/views/view_actions_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/board_container.dart';
import '../../../support/database/form_scene.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/tasks/draft_of.dart';
import '../../../support/tasks/sample_draft.dart';
import '../../../support/tasks/sample_task.dart';

final Day _friday = Day(2026, 12, 25);

/// Shows only the late ones, which no test has.
final BoardFilter _hidesAll = BoardFilter.empty.toggled(
  FilterFacet.status,
  'late',
);

/// [view] on screen with [tasks] and the day after today open, with the board,
/// which nobody sees, hiding everything.
Future<ActionsScene> _sceneOn(AppView view, List<Task> tasks) async {
  final scene = await ActionsScene.of(
    tasks,
    categories: [Category(id: 'c2', name: 'Casa', color: CategoryColor.green)],
    filter: _hidesAll,
    overrides: [initialViewProvider.overrideWithValue(view)],
  );
  scene.container.read(openDayProvider.notifier).open(_friday);
  await boardLoaded(scene.container);
  scene.container.read(selectedTaskProvider.notifier).select('t1');
  return scene;
}

void _expectNoNotice(ActionsScene scene) {
  expect(scene.toasts, isEmpty);
  expect(scene.message, isNull);
  expect(scene.container.read(dayPulseProvider), isNull);
  expect(scene.container.read(selectedTaskProvider), 't1');
}

void main() {
  for (final view in [AppView.agenda, AppView.heatmap]) {
    final name = view.name;
    for (final (action, from, act, said) in [
      (
        'completing',
        TaskStatus.todo,
        (ActionsScene scene) => scene.actions.toggle('t1'),
        'Feito',
      ),
      (
        'reopening',
        TaskStatus.done,
        (ActionsScene scene) => scene.actions.toggle('t1'),
        'A fazer',
      ),
      (
        'moving',
        TaskStatus.todo,
        (ActionsScene scene) => scene.actions.move('t1', TaskStatus.doing),
        'Fazendo',
      ),
    ]) {
      test('on the $name, $action saves and announces, with no notice, and the '
          'task is still the selected one', () async {
        final scene = await _sceneOn(view, [
          sampleTask().copyWith(status: from),
        ]);

        final change = await act(scene);

        expect(await scene.find('t1'), change?.after);
        expect(change?.after.status, isNot(from));
        expect(scene.announced, ['Regar as plantas: $said.']);
        _expectNoNotice(scene);
      });
    }

    test('on the $name, a new task on the open day says nothing: the filter is '
        'of the board', () async {
      final scene = await _sceneOn(view, []);

      expect(await scene.actions.create(sampleDraft(day: _friday)), isNull);

      _expectNoNotice(scene);
    });

    test(
      'on the $name, a new task on another day says which, and its tab jumps',
      () async {
        final scene = await _sceneOn(view, []);

        await scene.actions.create(sampleDraft(day: Day(2026, 12, 29)));

        expect(scene.toasts, ['tarefa marcada para ter, 29 de dezembro']);
        expect(scene.container.read(dayPulseProvider)?.day, Day(2026, 12, 29));
      },
    );

    test('on the $name, a task edited to another day says nothing', () async {
      final task = sampleTask().copyWith(day: _friday, dueDay: _friday);
      final scene = await _sceneOn(view, [task]);

      await scene.actions.edit('t1', draftOf(task, day: Day(2026, 12, 29)));

      expect((await scene.find('t1'))?.day, Day(2026, 12, 29));
      _expectNoNotice(scene);
    });

    test('on the $name, a deleted task is told as on the board', () async {
      final scene = await FormScene.of(
        [sampleTask()],
        target: const TaskTarget('t1'),
        overrides: [initialViewProvider.overrideWithValue(view)],
      );

      expect(await scene.form.delete(), isTrue);

      expect(scene.board.toasts, ['tarefa excluída']);
    });

    testWidgets('on the $name, a refused write gives its reason for 7 s', (
      tester,
    ) async {
      final scene = await pumpUntilDone(
        tester,
        () => _sceneOn(view, [sampleTask()]),
      );
      await pumpUntilDone(tester, () => scene.refuseChangesOf('t1'));

      await pumpUntilDone(tester, () => scene.actions.toggle('t1'));

      expect(scene.message?.kind, StatusMessageKind.failure);
      await tester.pump(const Duration(milliseconds: 6999));
      expect(
        scene.message?.text,
        'o banco recusou a gravação; a mudança foi desfeita',
      );
      await tester.pump(const Duration(milliseconds: 1));
      expect(scene.message, isNull);
    });
  }

  for (final (view, toasts) in [
    (AppView.agenda, isEmpty),
    (AppView.heatmap, isEmpty),
    (AppView.board, hasLength(1)),
  ]) {
    test('what counts is the view on screen when the write ends: '
        '${view.label}', () async {
      final scene = await _sceneOn(view, [sampleTask()]);
      final container = scene.container;
      final ahead = Completer<void>();
      unawaited(container.read(writeQueueProvider).run(() => ahead.future));
      container
          .read(viewActionsProvider)
          .show(AppView.values.firstWhere((other) => other != view));

      final change = scene.actions.toggle('t1');
      container.read(viewActionsProvider).show(view);
      ahead.complete();
      await change;

      expect(scene.toasts, toasts);
    });
  }
}
