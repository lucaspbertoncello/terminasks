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

import '../../../support/database/actions_scene.dart';
import '../../../support/database/board_container.dart';
import '../../../support/look/today_scene.dart';
import '../../../support/tasks/sample_task.dart';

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
    ('and leaves the filter', _onlyToDo),
  ]) {
    test('a task that stays in the day $name is only announced: what is seen '
        'of it is for the board', () async {
      final scene = await ActionsScene.of(
        [task, sampleTask(id: 't2')],
        categories: [category],
        filter: filter,
      );
      await boardLoaded(scene.container);
      scene.select('t2');

      await scene.actions.move('t1', TaskStatus.doing);

      expect(scene.selected, 't2');
      expect(scene.message, isNull);
      expect(scene.toasts, isEmpty);
      expect(scene.announced, ['Regar as plantas: Fazendo.']);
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
