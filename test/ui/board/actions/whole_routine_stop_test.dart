import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/ui/board/actions/routine_actions.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/whole_routine_scene.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/routines/sample_part.dart';

void main() {
  for (final (name, stop) in <(String, Future<void> Function(RoutineActions))>[
    ('stopWhole', (actions) => actions.stopWhole('r1')),
    ('stopFromList', (actions) => actions.stopFromList('r1')),
  ]) {
    test('$name takes away what was to do from today on, and leaves what was '
        'done and what is of before', () async {
      final before = routineTaskOn(wholeYesterday);
      final doneAhead = routineTaskOn(wholeMonday, isDone: true);
      final scene = await wholeRoutineScene(
        tasks: [
          before,
          routineTaskOn(wholeToday),
          routineTaskOn(wholeTomorrow),
          doneAhead,
        ],
      );

      await stop(scene.routineActions);

      expect(await readParts(scene.database), [
        samplePart(untilDay: wholeYesterday),
      ]);
      expect(await scene.tasksOn(wholeYesterday), [before]);
      expect(await scene.tasksOn(wholeToday), isEmpty);
      expect(await scene.tasksOn(wholeTomorrow), isEmpty);
      expect(await scene.tasksOn(wholeMonday), [doneAhead]);
    });

    test('$name leaves another routine of the same day, ahead of it, as it '
        'is', () async {
      final scene = await twoRoutinesScene();

      await stop(scene.routineActions);

      expect(await readParts(scene.database), [
        sweepPart,
        samplePart(untilDay: wholeYesterday),
      ]);
      expect(await scene.tasksOn(wholeToday), [sweepToday]);
    });

    test('$name takes the whole of one that did not start', () async {
      final scene = await wholeRoutineScene(
        parts: [samplePart(sinceDay: wholeMonday)],
        tasks: [routineTaskOn(wholeMonday)],
      );

      await stop(scene.routineActions);

      expect(await readParts(scene.database), isEmpty);
      expect(await scene.tasksOn(wholeMonday), isEmpty);
    });

    test('$name stops one that does not fall on today, and one whose day of '
        'today was deleted', () async {
      final today = routineTaskOn(wholeToday);
      for (final scene in [
        await wholeRoutineScene(
          parts: [
            samplePart(weekdays: Weekdays([1])),
          ],
        ),
        await wholeRoutineScene(tasks: [today], removed: {today.id}),
      ]) {
        await stop(scene.routineActions);

        final [part] = await readParts(scene.database);
        expect(part.untilDay, wholeYesterday);
        expect(await scene.tasksOn(wholeMonday), isEmpty);
      }
    });
  }

  test('stopWhole says so in a toast', () async {
    final scene = await wholeRoutineScene();

    expect(await scene.routineActions.stopWhole('r1'), isNull);

    expect(scene.toasts, ['a tarefa fixa parou de repetir']);
    expect(scene.message, isNull);
  });

  testWidgets('stopFromList says so on the status bar for 1,8 s', (
    tester,
  ) async {
    final scene = await pumpUntilDone(tester, wholeRoutineScene);

    expect(
      await pumpUntilDone(
        tester,
        () => scene.routineActions.stopFromList('r1'),
      ),
      isTrue,
    );

    expect(scene.message?.text, 'tarefa fixa parada');
    expect(scene.message?.kind, StatusMessageKind.success);
    expect(scene.toasts, isEmpty);
    await tester.pump(const Duration(milliseconds: 1799));
    expect(scene.message, isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.message, isNull);
  });

  test('two stopFromList in a row stop it once, and say it once', () async {
    final scene = await wholeRoutineScene();
    final actions = scene.routineActions;

    final stopped = await Future.wait([
      actions.stopFromList('r1'),
      actions.stopFromList('r1'),
    ]);

    expect(stopped, [true, true]);
    expect(await readParts(scene.database), [
      samplePart(untilDay: wholeYesterday),
    ]);
    expect(scene.announced, ['tarefa fixa parada']);
  });
}
