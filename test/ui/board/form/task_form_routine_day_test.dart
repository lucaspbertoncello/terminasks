import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/oracle_store_rows.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/database/routine_form_scene.dart';
import '../../../support/oracle/oracle_saves.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

void main() {
  final today = occurrenceOf(samplePart(), Day(2026, 12, 24));

  test('saveOnlyThisDay changes the day and leaves the routine', () async {
    final scene = await routineFormScene();
    scene.form.setTitle('Podar');

    expect(await scene.form.saveOnlyThisDay(), TaskFormOutcome.saved);

    expect(
      await scene.board.find(todayRoutineId),
      today.copyWith(title: 'Podar'),
    );
    expect(await readParts(scene.board.database), [samplePart()]);
    expect(scene.board.message?.text, 'salvo só neste dia');
  });

  test('saveOnlyThisDay misses no days: they are of the routine', () async {
    final scene = await routineFormScene();
    scene.form
      ..setTitle('Podar')
      ..chooseRepetition(RepetitionKind.chosen)
      ..toggleWeekday(DateTime.thursday);
    expect(scene.state.repetition.isMissingDays, isTrue);

    expect(await scene.form.saveOnlyThisDay(), TaskFormOutcome.saved);

    expect((await scene.board.find(todayRoutineId))?.title, 'Podar');
    expect(await readParts(scene.board.database), [samplePart()]);
  });

  test('saveOnlyThisDay with no title saves nothing', () async {
    final scene = await routineFormScene();
    scene.form.setTitle('  ');

    expect(await scene.form.saveOnlyThisDay(), TaskFormOutcome.titleMissing);

    expect(scene.state.isTitleMissing, isTrue);
    expect(await scene.board.find(todayRoutineId), today);
    expect(scene.board.announced, isEmpty);
  });

  test('stopRepeating ends the routine and says so', () async {
    final scene = await routineFormScene();

    expect(await scene.form.stopRepeating(), isTrue);

    expect(await readParts(scene.board.database), [
      samplePart(untilDay: Day(2026, 12, 23)),
    ]);
    expect(scene.board.toasts, ['a tarefa fixa parou de repetir']);
  });

  for (final (name, table, act, refusal, done)
      in <
        (
          String,
          String,
          Future<Object> Function(TaskFormNotifier),
          Object,
          Object,
        )
      >[
        (
          'saveOnlyThisDay',
          'tasks',
          (form) => form.saveOnlyThisDay(),
          TaskFormOutcome.refused,
          TaskFormOutcome.saved,
        ),
        (
          'save',
          'routines',
          (form) => form.save(),
          TaskFormOutcome.refused,
          TaskFormOutcome.saved,
        ),
        ('delete', 'tasks', (form) => form.delete(), false, true),
        (
          'stopRepeating',
          'routines',
          (form) => form.stopRepeating(),
          false,
          true,
        ),
      ]) {
    test('a refused $name leaves the form of a routine as it was, with the '
        'reason, and may be asked again', () async {
      final scene = await routineFormScene();
      final database = scene.board.database;
      scene.form.setTitle('Podar');
      final written = scene.state;
      await refuseWrites(database, table);

      expect(await act(scene.form), refusal);
      expect(scene.state, written.copyWith(failure: () => _refused));
      expect(scene.board.announced, [_refused]);

      await acceptWrites(database);
      expect(await act(scene.form), done);
      expect(scene.board.announced, hasLength(2));
    });
  }

  for (final (name, change) in <(String, void Function(TaskFormChanges))>[
    ('repetition', (form) => form.chooseRepetition(RepetitionKind.workdays)),
    ('weekdays', (form) => form.toggleWeekday(1)),
  ]) {
    test('a change of the $name takes the failure away', () async {
      final scene = await routineFormScene();
      await refuseWrites(scene.board.database, 'routines');
      await scene.form.save();
      expect(scene.state.failure, isNotNull);

      change(scene.form);

      expect(scene.state.failure, isNull);
    });
  }

  for (final save in oracleSaves(OracleSaveAction.onlyThisDayOut)) {
    test('delete takes only the day of a routine away, as today app does: '
        '${save.name}', () async {
      final scene = await FormScene.of(
        [for (final (:task, isRemoved: _) in save.before.tasks) task],
        target: switch (save.open) {
          final open? => TaskTarget(open.id),
          null => const NewTaskTarget(),
        },
        parts: save.before.parts,
        removed: {
          for (final (:task, :isRemoved) in save.before.tasks)
            if (isRemoved) task.id,
        },
        categories: [waterCategory],
      );

      expect(await scene.form.delete(), isTrue);

      expect(await readParts(scene.board.database), save.after.parts);
      expect(
        await oracleTasksOf(scene.board.database),
        unorderedEquals(save.after.tasks),
      );
      expect(scene.board.toasts, [save.notice]);
      expect(scene.board.message, isNull);
    });
  }

  testWidgets('and says so for 3 s', (tester) async {
    final scene = await pumpUntilDone(tester, routineFormScene);

    await pumpUntilDone(tester, scene.form.delete);

    await tester.pump(const Duration(milliseconds: 2999));
    expect(scene.board.toasts, ['removida só deste dia']);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.board.toasts, isEmpty);
  });

  test('only a routine has a single day to save and may stop', () async {
    for (final act in <Future<Object> Function(TaskFormNotifier)>[
      (form) => form.saveOnlyThisDay(),
      (form) => form.stopRepeating(),
    ]) {
      final scene = await routineFormScene(target: const TaskTarget('t1'));

      await expectLater(act(scene.form), throwsStateError);
    }
  });
}
