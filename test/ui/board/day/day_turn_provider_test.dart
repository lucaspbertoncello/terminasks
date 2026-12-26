import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/database/day_turn_scene.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

final Day _thursday = Day(2026, 12, 24);
final Day _friday = Day(2026, 12, 25);
final DateTime _midnight = DateTime(2026, 12, 25);

void main() {
  test('at 23:59 it is still the same day, and at 00:00 it turns: what is open '
      'goes to the late ones, and the new today opens', () async {
    final scene = await DayTurnScene.of([sampleTask()]);

    await scene.reach(DateTime(2026, 12, 24, 23, 59));
    expect((scene.today, scene.openDay), (_thursday, _thursday));
    expect((await scene.board.find('t1'))?.day, _thursday);

    await scene.reach(_midnight);
    expect((scene.today, scene.openDay), (_friday, _friday));
    final task = await scene.board.find('t1');
    expect((task?.day, task?.status), (_friday, TaskStatus.late));
    expect(scene.isTurning, isFalse);
  });

  test('a midnight that passed while the app opened turns the day at '
      'once', () async {
    final scene = await DayTurnScene.of([sampleTask()], start: _midnight);

    await scene.settle();

    expect((scene.today, scene.openDay), (_friday, _friday));
    expect((await scene.board.find('t1'))?.day, _friday);
    expect(scene.board.toasts, hasLength(1));
  });

  for (final (count, text) in [
    (0, null),
    (1, 'virou o dia: 1 tarefa foi para atrasado'),
    (3, 'virou o dia: 3 tarefas foram para atrasado'),
  ]) {
    test('with $count open tasks, a toast says ${text ?? 'nothing'}', () async {
      final scene = await DayTurnScene.of([
        ...tasksInARow(TaskStatus.todo, count),
        ...tasksInARow(TaskStatus.done, 1, name: 'done'),
      ]);

      await scene.reach(_midnight);

      expect(scene.board.toasts, [?text]);
      expect(scene.board.announced, [?text]);
      expect(scene.board.message, isNull);
    });
  }

  test('a jump of three days is a single turn, to the day of the '
      'clock', () async {
    final scene = await DayTurnScene.of([sampleTask()]);

    await scene.reach(DateTime(2026, 12, 27, 9, 30));

    final sunday = Day(2026, 12, 27);
    expect((scene.today, scene.openDay), (sunday, sunday));
    expect((await scene.board.find('t1'))?.day, sunday);
    expect(scene.board.toasts, hasLength(1));
  });

  test('a clock put back to yesterday changes today and opens it, moves no '
      'task and says nothing', () async {
    final scene = await DayTurnScene.of([sampleTask()]);

    await scene.reach(DateTime(2026, 12, 23, 23, 50));

    final wednesday = Day(2026, 12, 23);
    expect((scene.today, scene.openDay), (wednesday, wednesday));
    expect(await scene.board.find('t1'), sampleTask());
    expect(scene.board.toasts, isEmpty);
  });

  test('two days that turn one right after the other end in the last '
      'one', () async {
    final scene = await DayTurnScene.of([sampleTask()]);

    scene
      ..go(_midnight)
      ..go(DateTime(2026, 12, 26));
    await scene.settle();

    final saturday = Day(2026, 12, 26);
    expect((scene.today, scene.openDay), (saturday, saturday));
    expect((await scene.board.find('t1'))?.day, saturday);
  });

  for (final (name, moment) in [
    ('that turns', _midnight),
    ('put back', DateTime(2026, 12, 23, 12)),
  ]) {
    test('a day $name leaves another day that is open as it is', () async {
      final scene = await DayTurnScene.of([sampleTask()]);
      final monday = Day(2026, 12, 28);
      scene.container.read(openDayProvider.notifier).open(monday);

      await scene.reach(moment);

      expect(scene.today, Day.of(moment));
      expect(scene.openDay, monday);
    });

    test('a day $name opens nothing under the form', () async {
      final scene = await DayTurnScene.of([sampleTask()]);
      const form = TaskFormLayer(NewTaskTarget());
      scene.container.read(openLayerProvider.notifier).open(form);

      await scene.reach(moment);

      expect(scene.today, Day.of(moment));
      expect(scene.openDay, _thursday);
      expect(scene.container.read(openLayerProvider), form);
    });
  }
}
