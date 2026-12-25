import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/board/board_filter.dart';
import 'package:terminasks/domain/board/filter_facet.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/selection/selected_card_provider.dart';
import 'package:terminasks/ui/board/selection/selected_task_provider.dart';
import 'package:terminasks/ui/notice/toast_provider.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/status_bar/status_message_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/board_container.dart';
import '../../../support/look/today_scene.dart';
import '../../../support/tasks/sample_task.dart';

const String _outOfSight = 'fora do filtro: a tarefa saiu da vista';

final Day _saturday = Day(2026, 12, 26);
final Task _onSaturday = sampleTask().copyWith(
  day: _saturday,
  dueDay: _saturday,
);

final BoardFilter _onlyToDo = BoardFilter.empty.toggled(
  FilterFacet.status,
  'todo',
);

extension on ActionsScene {
  String? get selected => container.read(selectedTaskProvider);

  StatusMessage? get message => container.read(statusMessageProvider);

  List<String> get toasts => [
    for (final toast in container.read(toastProvider)) toast.text,
  ];

  void select(String id) {
    container.read(selectedTaskProvider.notifier).select(id);
  }

  void open(Day day) => container.read(openDayProvider.notifier).open(day);
}

void main() {
  final category = todayScene().categories.first;
  final task = sampleTask().copyWith(categoryId: () => category.id);

  for (final (name, filter) in [
    ('with no filter', BoardFilter.empty),
    (
      'and in the filter',
      _onlyToDo
          .toggled(FilterFacet.status, 'doing')
          .toggled(FilterFacet.category, category.id),
    ),
  ]) {
    test('a task that stays in the day $name becomes the selected '
        'one', () async {
      final scene = await ActionsScene.of(
        [task, sampleTask(id: 't2')],
        categories: [category],
        filter: filter,
      );
      await boardLoaded(scene.container);
      scene.select('t2');

      await scene.actions.move('t1', TaskStatus.doing);

      expect(scene.selected, 't1');
      expect(scene.message, isNull);
      expect(scene.toasts, isEmpty);
      expect(scene.announced, ['Regar as plantas: Fazendo.']);
    });
  }

  for (final (selected, left) in [('t1', null), ('t2', 't2')]) {
    test('a task that leaves the filter, with $selected selected, leaves '
        '$left', () async {
      final scene = await ActionsScene.of([
        sampleTask(),
        sampleTask(id: 't2'),
      ], filter: _onlyToDo);
      await boardLoaded(scene.container);
      scene.select(selected);

      await scene.actions.toggle('t1');

      expect(scene.selected, left);
      expect(scene.message?.text, _outOfSight);
      expect(scene.message?.kind, StatusMessageKind.info);
      expect(scene.toasts, isEmpty);
      expect(scene.announced, ['Regar as plantas: Feito.', _outOfSight]);
    });
  }

  test('a task that falls in another day is told in a toast, and is still '
      'the selected one there', () async {
    final scene = await ActionsScene.of([_onSaturday]);
    scene.open(_saturday);
    await boardLoaded(scene.container);
    scene.select('t1');

    await scene.actions.toggle('t1');
    await pumpEventQueue();

    const notice = 'concluída: está no feito de hoje';
    expect(scene.toasts, [notice]);
    expect(scene.message, isNull);
    expect(scene.announced, ['Regar as plantas: Feito.', notice]);
    expect(scene.container.read(selectedCardProvider), isNull);

    scene.open(Day(2026, 12, 24));
    expect(scene.container.read(selectedCardProvider)?.id, 't1');
  });

  test('a task that falls in another day does not take the selection, nor '
      'is it out of the filter', () async {
    final scene = await ActionsScene.of([_onSaturday], filter: _onlyToDo);
    scene.open(_saturday);
    await boardLoaded(scene.container);
    scene.select('t2');

    await scene.actions.toggle('t1');

    expect(scene.selected, 't2');
    expect(scene.message, isNull);
    expect(scene.toasts, hasLength(1));
  });

  for (final (name, filter) in [
    ('did not go anywhere', BoardFilter.empty),
    ('is not told to have left the filter', _onlyToDo),
  ]) {
    test('a task moved in its day $name, and takes no selection, when another '
        'day was opened before it was saved', () async {
      final scene = await ActionsScene.of([sampleTask()], filter: filter);
      await boardLoaded(scene.container);
      final ahead = Completer<void>();
      unawaited(
        scene.container.read(writeQueueProvider).run(() => ahead.future),
      );

      final change = scene.actions.move('t1', TaskStatus.doing);
      scene
        ..open(_saturday)
        ..select('t2');
      ahead.complete();
      await change;

      expect(scene.selected, 't2');
      expect(scene.toasts, isEmpty);
      expect(scene.announced, ['Regar as plantas: Fazendo.']);
    });
  }
}
