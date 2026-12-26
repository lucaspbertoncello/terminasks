import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/whole_routine_form.dart';
import '../../../support/database/whole_routine_scene.dart';
import '../../../support/routines/sample_part.dart';

const String _old = 'Regar as plantas';

extension on FormScene {
  /// Saves with another title, and with no repetition when it [ends].
  Future<void> saveAsPodar({bool ends = false}) async {
    form.setTitle('Podar');
    if (ends) {
      form.chooseRepetition(RepetitionKind.none);
    }
    expect(await form.save(), TaskFormOutcome.saved);
  }
}

void main() {
  final today = routineTaskOn(wholeToday);

  test('with its day of today deleted, it changes all the same, and today '
      'stays without it', () async {
    final scene = await wholeRoutineForm(tasks: [today], removed: {today.id});

    await scene.saveAsPodar();

    expect(await scene.board.tasksOn(wholeToday), isEmpty);
    expect(await scene.board.titlesOn(wholeTomorrow), ['Podar']);
    expect(scene.board.message?.text, 'salvo em todos');
  });

  test('one that does not fall on today changes', () async {
    final scene = await wholeRoutineForm(
      parts: [
        samplePart(weekdays: Weekdays([1])),
      ],
    );

    await scene.saveAsPodar();

    expect(await scene.board.titlesOn(wholeMonday), ['Podar']);
    expect(await scene.board.titlesOn(Day(2026, 12, 21)), [_old]);
  });

  test('one that starts on 28/12 changes from 28/12 on', () async {
    final scene = await wholeRoutineForm(
      parts: [samplePart(sinceDay: wholeMonday)],
    );

    await scene.saveAsPodar();

    final [part] = await readParts(scene.board.database);
    expect((part.sinceDay, part.content.title), (wholeMonday, 'Podar'));
  });

  test('with the day of today done, it gets the new title and stays '
      'done', () async {
    final scene = await wholeRoutineForm(
      tasks: [routineTaskOn(wholeToday, isDone: true)],
    );

    await scene.saveAsPodar();

    final [task] = await scene.board.tasksOn(wholeToday);
    expect((task.title, task.status), ('Podar', TaskStatus.done));
  });

  test('with the day of today done and no repetition, today has that one '
      'alone', () async {
    final done = routineTaskOn(wholeToday, isDone: true);
    final scene = await wholeRoutineForm(tasks: [done]);

    await scene.saveAsPodar(ends: true);

    expect(await scene.board.tasksOn(wholeToday), [done]);
    expect(await scene.board.tasksOn(wholeTomorrow), isEmpty);
    expect(scene.board.toasts, ['a tarefa fixa parou de repetir']);
  });

  test('one born today of an ordinary task changes its card too', () async {
    final scene = await wholeRoutineForm(
      parts: [samplePart(sinceDay: wholeToday)],
      tasks: [routineTaskOn(wholeToday, id: 't1')],
    );

    await scene.saveAsPodar();

    final [task] = await scene.board.tasksOn(wholeToday);
    expect((task.id, task.title), ('t1', 'Podar'));
  });

  test('when the day turns under the form, it changes from the new today '
      'on', () async {
    final scene = await wholeRoutineForm();
    scene.board.container.read(todayProvider.notifier).turnTo(wholeTomorrow);

    await scene.saveAsPodar();

    expect(await scene.board.titlesOn(wholeToday), [_old]);
    expect(await scene.board.titlesOn(wholeTomorrow), ['Podar']);
    expect(scene.board.message?.text, 'salvo em todos');
  });

  test('when the day turns and it stops repeating, the ordinary task is of '
      'the new today, to do and not late', () async {
    final scene = await wholeRoutineForm();
    scene.board.container.read(todayProvider.notifier).turnTo(wholeTomorrow);

    await scene.saveAsPodar(ends: true);

    expect(await scene.board.titlesOn(wholeToday), [_old]);
    final [task] = await scene.board.tasksOn(wholeTomorrow);
    expect((task.title, task.isRoutine), ('Podar', false));
    expect((task.dueDay, task.status), (wholeTomorrow, TaskStatus.todo));
    expect(task.lateFromDay, isNull);
  });

  test('stopRepeating stops the routine and says so', () async {
    final scene = await wholeRoutineForm();

    expect(await scene.form.stopRepeating(), isTrue);

    expect(await scene.board.tasksOn(wholeToday), isEmpty);
    expect(await scene.board.titlesOn(wholeYesterday), [_old]);
    expect(scene.board.toasts, ['a tarefa fixa parou de repetir']);
  });
}
