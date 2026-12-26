import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/routines/routine_part.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/routine_form_scene.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_task.dart';

const String _missingDays = 'escolha pelo menos um dia para repetir';

extension on FormScene {
  Future<List<RoutinePart>> parts() => readParts(board.database);

  /// The part of the routine that was not there when the form opened.
  Future<RoutinePart> newPart() async {
    final all = await parts();
    return all.singleWhere((part) => part.routineId != 'r1');
  }

  Future<List<Task>> tasksOf(Day day) =>
      board.container.read(tasksRepositoryProvider).ofDay(day);
}

/// Chooses [kind] and saves with another title.
Future<TaskFormOutcome> _saveAs(FormScene scene, RepetitionKind kind) {
  scene.form
    ..setTitle('Podar')
    ..chooseRepetition(kind);
  return scene.form.save();
}

void main() {
  final today = Day(2026, 12, 24);
  final tomorrow = Day(2026, 12, 25);

  test('a new one with no repetition is an ordinary task', () async {
    final scene = await routineFormScene(target: const NewTaskTarget());

    expect(await _saveAs(scene, RepetitionKind.none), TaskFormOutcome.saved);

    expect(await scene.parts(), [samplePart()]);
    final [created] = [
      for (final task in await scene.tasksOf(today))
        if (task.title == 'Podar') task,
    ];
    expect(created.isRoutine, isFalse);
    expect(scene.board.announced, isEmpty);
  });

  test('a new one that repeats is a routine', () async {
    final scene = await routineFormScene(target: const NewTaskTarget());

    expect(
      await _saveAs(scene, RepetitionKind.workdays),
      TaskFormOutcome.saved,
    );

    final created = await scene.newPart();
    expect(created.content.title, 'Podar');
    expect(created.content.weekdays, Weekdays.workdays);
    expect(scene.board.toasts, ['tarefa fixa criada: seg a sex']);
  });

  test('an ordinary one with no repetition stays so', () async {
    final scene = await routineFormScene(target: const TaskTarget('t1'));

    expect(await _saveAs(scene, RepetitionKind.none), TaskFormOutcome.saved);

    expect(await scene.parts(), [samplePart()]);
    expect(await scene.board.find('t1'), sampleTask().copyWith(title: 'Podar'));
    expect(scene.board.announced, isEmpty);
  });

  test('an ordinary one that repeats becomes the first of a routine', () async {
    final scene = await routineFormScene(target: const TaskTarget('t1'));

    expect(
      await _saveAs(scene, RepetitionKind.everyDay),
      TaskFormOutcome.saved,
    );

    final created = await scene.newPart();
    expect((await scene.board.find('t1'))?.routineId, created.routineId);
    expect(scene.board.toasts, ['virou tarefa fixa: todo dia']);
  });

  test('the one of a routine is saved on all its days', () async {
    final scene = await routineFormScene();

    expect(
      await _saveAs(scene, RepetitionKind.workdays),
      TaskFormOutcome.saved,
    );

    final [before, after] = await scene.parts();
    expect(before.content.title, 'Regar as plantas');
    expect(after.content.title, 'Podar');
    expect(after.content.weekdays, Weekdays.workdays);
    expect(scene.board.message?.text, 'salvo em todos');
  });

  test('the one of a routine with no repetition ends it', () async {
    final scene = await routineFormScene();

    expect(await _saveAs(scene, RepetitionKind.none), TaskFormOutcome.saved);

    expect(await scene.parts(), [samplePart(untilDay: Day(2026, 12, 23))]);
    final titles = [for (final task in await scene.tasksOf(today)) task.title];
    expect(titles, unorderedEquals(['Regar as plantas', 'Podar']));
    expect(await scene.tasksOf(tomorrow), isEmpty);
  });

  for (final target in const [
    NewTaskTarget(),
    TaskTarget('t1'),
    TaskTarget(todayRoutineId),
  ]) {
    testWidgets('with the days to be chosen and none marked, $target is not '
        'saved, and the status bar says why for 2,6 s', (tester) async {
      final scene = await pumpUntilDone(
        tester,
        () => routineFormScene(target: target),
      );
      scene.form
        ..setTitle('Podar')
        ..chooseRepetition(RepetitionKind.chosen)
        ..toggleWeekday(DateTime.thursday);
      final written = scene.state;

      final outcome = await pumpUntilDone(tester, scene.form.save);

      expect(outcome, TaskFormOutcome.daysMissing);
      expect(scene.state, written);
      final [parts, tasks] = await pumpUntilDone(
        tester,
        () => Future.wait([scene.parts(), scene.tasksOf(today)]),
      );
      expect(parts, [samplePart()]);
      expect(tasks, hasLength(2));
      expect(scene.board.message?.text, _missingDays);
      expect(scene.board.message?.kind, StatusMessageKind.failure);
      await tester.pump(const Duration(milliseconds: 2599));
      expect(scene.board.message, isNotNull);
      await tester.pump(const Duration(milliseconds: 1));
      expect(scene.board.message, isNull);
    });
  }

  test('the title is missed before the days, and the days may be put '
      'right', () async {
    final scene = await routineFormScene(target: const NewTaskTarget());
    scene.form
      ..chooseRepetition(RepetitionKind.chosen)
      ..toggleWeekday(DateTime.thursday);

    expect(await scene.form.save(), TaskFormOutcome.titleMissing);
    expect(scene.board.message, isNull);

    scene.form.setTitle('Podar');
    expect(await scene.form.save(), TaskFormOutcome.daysMissing);
    scene.form.toggleWeekday(DateTime.monday);
    expect(await scene.form.save(), TaskFormOutcome.saved);
    expect(await scene.parts(), hasLength(2));
  });
}
