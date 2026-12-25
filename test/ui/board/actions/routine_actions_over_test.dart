import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/shared/write_failure/write_failure.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/actions/routine_actions.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/routine_tables.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';
import '../../../support/tasks/sample_draft.dart';

final _draft = sampleDraft(categoryId: 'c1');

/// The routine that ended on 22/12, two days ago.
final _over = samplePart(untilDay: Day(2026, 12, 22));

/// The one of its last day.
final Task _last = occurrenceOf(_over, Day(2026, 12, 22));

/// The one of tomorrow, which was done before the routine stopped.
final Task _doneTomorrow = occurrenceOf(
  _over,
  Day(2026, 12, 25),
).copyWith(status: TaskStatus.done, doneOnDay: () => Day(2026, 12, 24));

Future<ActionsScene> _sceneOf() {
  return ActionsScene.of(
    [_doneTomorrow],
    parts: [_over],
    categories: [waterCategory],
  );
}

void main() {
  for (final (repetition, weekdays) in [
    ('every day', Weekdays.everyDay),
    ('no repetition', null),
  ]) {
    for (final task in [_last, _doneTomorrow]) {
      test('saveAll of a routine that is over, with $repetition, saves only '
          'the open day, ${task.day}, and says so', () async {
        final scene = await _sceneOf();
        final before = await routineTables(scene.database);

        final failure = await scene.routineActions.saveAll(
          task.id,
          _draft,
          weekdays,
        );

        expect(failure, isNull);
        final after = await routineTables(scene.database);
        for (final table in before.keys.where((name) => name != 'tasks')) {
          expect(after[table], before[table], reason: table);
        }
        final saved = await scene.find(task.id);
        expect(saved?.title, 'Regar tudo');
        expect(saved?.startTime, _draft.times.start);
        expect(saved?.day, task.day);
        expect(saved?.status, task.status);
        expect(after['tasks'], hasLength(task == _last ? 2 : 1));
        expect(scene.message?.text, 'salvo só neste dia');
        expect(scene.message?.kind, StatusMessageKind.success);
        expect(scene.toasts, isEmpty);
      });
    }
  }

  testWidgets('and says so for 1,6 s', (tester) async {
    final scene = await pumpUntilDone(tester, _sceneOf);

    await pumpUntilDone(
      tester,
      () => scene.routineActions.saveAll(_last.id, _draft, Weekdays.everyDay),
    );

    await tester.pump(const Duration(milliseconds: 1599));
    expect(scene.message, isNotNull);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.message, isNull);
  });

  for (final (name, act)
      in <(String, Future<WriteFailure?> Function(RoutineActions, String))>[
        (
          'repeat',
          (actions, id) => actions.repeat(id, _draft, Weekdays.workdays),
        ),
        ('saveAll', (actions, id) => actions.saveAll(id, _draft, null)),
        (
          'saveOnlyThisDay',
          (actions, id) => actions.saveOnlyThisDay(id, _draft),
        ),
        ('stop', (actions, id) => actions.stop(id)),
      ]) {
    test('$name of a task that is gone saves nothing and says '
        'nothing', () async {
      final scene = await _sceneOf();
      final before = await routineTables(scene.database);

      // The routine was over by then.
      expect(await act(scene.routineActions, 'r1@2026-12-24'), isNull);

      expect(await routineTables(scene.database), before);
      expect(scene.announced, isEmpty);
    });
  }
}
