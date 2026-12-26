import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/tasks/day_tasks_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/form_scene.dart';
import '../../../support/database/routine_form_scene.dart';
import '../../../support/fakes/answered_routines_repository.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';
import '../../../support/tasks/sample_task.dart';

const List<(String, TaskFormTarget)> _withNoRoutine = [
  ('a new', NewTaskTarget()),
  ('an ordinary', TaskTarget('t1')),
];

void main() {
  for (final (name, target) in _withNoRoutine) {
    test('$name task opens with no repetition', () async {
      final scene = await routineFormScene(target: target);

      expect(scene.state.repetition, Repetition.none);
      expect(scene.state.hasNewRepetition, isFalse);
      expect(scene.state.isRoutine, isFalse);
    });
  }

  test('the one of a routine opens with the repetition of the part of its '
      'day', () async {
    final days = Weekdays([2, 4]);
    final parts = [
      samplePart(id: 'q1', routineId: 'r0', weekdays: Weekdays([4])),
      samplePart(untilDay: Day(2026, 12, 23)),
      samplePart(
        id: 'p2',
        sinceDay: Day(2026, 12, 24),
        untilDay: Day(2026, 12, 25),
        weekdays: days,
      ),
      samplePart(
        id: 'p3',
        sinceDay: Day(2026, 12, 26),
        weekdays: Weekdays.workdays,
      ),
    ];

    final today = await routineFormScene(parts: parts);
    expect(today.state.isRoutine, isTrue);
    expect(today.state.repetition, Repetition.of(days));
    expect(today.state.hasNewRepetition, isFalse);

    final before = await routineFormScene(
      target: const TaskTarget('r1@2026-12-23'),
      parts: parts,
    );
    expect(before.state.repetition, Repetition.of(Weekdays.everyDay));
  });

  test('the one of a routine that has no part left opens with no '
      'repetition', () async {
    final done = occurrenceOf(
      samplePart(),
      Day(2026, 12, 24),
    ).copyWith(status: TaskStatus.done, doneOnDay: () => Day(2026, 12, 24));
    final scene = await FormScene.of(
      [done],
      target: TaskTarget(done.id),
      parts: [samplePart()],
      categories: [waterCategory],
      overrides: [answeredRoutinesRepository(watched: () => Stream.value([]))],
    );

    expect(scene.state.isRoutine, isTrue);
    expect(scene.state.repetition, Repetition.none);
    expect(scene.state.hasNewRepetition, isFalse);
  });

  test('a part that changes behind the form does not touch it', () async {
    final scene = await routineFormScene();
    final opened = scene.state;

    await scene.board.routineActions.saveAll(
      todayRoutineId,
      opened.draft,
      Weekdays.workdays,
    );
    await pumpEventQueue();

    expect(scene.state, opened);
  });

  group('before the parts of the routines come', () {
    late ActionsScene board;

    setUp(() async {
      board = await ActionsScene.of(
        [sampleTask()],
        parts: [samplePart()],
        categories: [waterCategory],
        overrides: [
          answeredRoutinesRepository(watched: () => const Stream.empty()),
        ],
      );
      await pumpEventQueue();
      expect(board.container.read(dayTasksProvider).value, hasLength(2));
    });

    for (final (name, target) in _withNoRoutine) {
      test('the form of $name task opens', () {
        final state = board.container.read(taskFormProvider(target));

        expect(state.repetition, Repetition.none);
      });
    }

    test('the one of a routine is a mistake in the code', () {
      final form = taskFormProvider(const TaskTarget(todayRoutineId));
      expect(
        () => board.container.read(form),
        throwsA(
          isA<ProviderException>().having(
            (error) => error.exception,
            'exception',
            isStateError,
          ),
        ),
      );
    });
  });

  test('the chosen days start with the weekday of the day in the '
      'form', () async {
    final scene = await FormScene.of([]);
    scene.form.chooseRepetition(RepetitionKind.chosen);
    expect(scene.state.repetition, Repetition.of(Weekdays([4])));

    scene.form
      ..chooseRepetition(RepetitionKind.none)
      ..setDay(Day(2026, 12, 26))
      ..chooseRepetition(RepetitionKind.chosen);
    expect(scene.state.repetition, Repetition.of(Weekdays([6])));

    scene.form
      ..toggleWeekday(1)
      ..toggleWeekday(6);
    expect(scene.state.repetition, Repetition.of(Weekdays([1])));
  });

  test('they start with the day that took the place of the one of the '
      'task', () async {
    final scene = await routineFormScene(target: const TaskTarget('t1'));

    scene.form
      ..setDay(Day(2026, 12, 26))
      ..chooseRepetition(RepetitionKind.chosen);

    expect(scene.state.repetition, Repetition.of(Weekdays([6])));
  });

  test('a repetition is new until it is again the one the form opened '
      'with', () async {
    final scene = await routineFormScene();

    scene.form.chooseRepetition(RepetitionKind.workdays);
    expect(scene.state.hasNewRepetition, isTrue);
    scene.form.chooseRepetition(RepetitionKind.everyDay);
    expect(scene.state.hasNewRepetition, isFalse);

    // The seven days, one by one, are another choice.
    scene.form.chooseRepetition(RepetitionKind.chosen);
    for (final weekday in [1, 2, 3, 5, 6, 7]) {
      scene.form.toggleWeekday(weekday);
    }
    expect(scene.state.repetition.weekdays, Weekdays.everyDay);
    expect(scene.state.hasNewRepetition, isTrue);
  });

  test('a repetition is new also when only the chosen days '
      'change', () async {
    final scene = await routineFormScene(
      parts: [
        samplePart(weekdays: Weekdays([2, 4])),
      ],
    );

    scene.form.toggleWeekday(DateTime.friday);
    expect(scene.state.hasNewRepetition, isTrue);
    scene.form.toggleWeekday(DateTime.friday);
    expect(scene.state.hasNewRepetition, isFalse);
  });
}
