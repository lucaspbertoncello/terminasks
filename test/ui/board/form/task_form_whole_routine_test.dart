import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/form_scene.dart';
import '../../../support/database/whole_routine_form.dart';
import '../../../support/database/whole_routine_scene.dart';
import '../../../support/fakes/answered_routines_repository.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';

const TaskFormTarget _whole = RoutineTarget('r1');

void main() {
  test('a new fixed task opens as a new one, with todo dia chosen', () async {
    final scene = await FormScene.of(
      [],
      target: const NewTaskTarget(isRepeated: true),
      categories: [waterCategory],
      openDay: wholeMonday,
    );

    final state = scene.state;
    expect(state.repetition, Repetition.of(Weekdays.everyDay));
    expect(state.task, isNull);
    expect(state.title, isEmpty);
    expect(state.day, wholeMonday);
    expect(state.category, waterCategory);
    expect(state.isWholeRoutine, isFalse);
  });

  test('a whole routine opens with what it asks for from today on, on '
      'today', () async {
    final days = Weekdays([2, 4]);
    final current = samplePart(
      untilDay: Day(2026, 12, 27),
      weekdays: days,
      title: 'Podar',
    );

    final scene = await wholeRoutineForm(
      parts: [
        current,
        samplePart(id: 'p2', sinceDay: wholeMonday),
      ],
      openDay: Day(2027, 1, 14),
    );

    final state = scene.state;
    expect(state.isWholeRoutine, isTrue);
    expect(state.isRoutine, isTrue);
    expect(state.task, occurrenceOf(current, wholeToday));
    expect(state.title, 'Podar');
    expect(state.description, 'As da varanda.');
    expect(state.day, wholeToday);
    expect(state.category, waterCategory);
    expect(state.repetition, Repetition.of(days));
    expect(state.hasNewRepetition, isFalse);
  });

  test('it opens on today also when it does not fall on it', () async {
    final scene = await wholeRoutineForm(
      parts: [
        samplePart(weekdays: Weekdays([1])),
      ],
    );

    expect(scene.state.day, wholeToday);
    expect(scene.state.repetition, Repetition.of(Weekdays([1])));
  });

  test('it opens on its first day when it is to start', () async {
    final scene = await wholeRoutineForm(
      parts: [samplePart(sinceDay: wholeMonday)],
    );

    expect(scene.state.day, wholeMonday);
  });

  for (final isRemoved in [false, true]) {
    test('what was changed on today alone, which was '
        '${isRemoved ? 'deleted' : 'kept'}, does not count', () async {
      final part = samplePart();
      final changed = occurrenceOf(part, wholeToday).copyWith(title: 'Só hoje');

      final scene = await wholeRoutineForm(
        parts: [part],
        tasks: [changed],
        removed: {if (isRemoved) changed.id},
      );

      expect(scene.state.title, 'Regar as plantas');
    });
  }

  test('opening a routine that is over, or whose parts did not come, is a '
      'mistake in the code', () async {
    final over = await FormScene.of(
      [],
      parts: [samplePart(untilDay: wholeYesterday)],
      categories: [waterCategory],
    );
    final early = await ActionsScene.of(
      [],
      parts: [samplePart()],
      categories: [waterCategory],
      overrides: [
        answeredRoutinesRepository(watched: () => const Stream.empty()),
      ],
    );
    await pumpEventQueue();

    for (final container in [over.board.container, early.container]) {
      expect(
        () => container.read(taskFormProvider(_whole)),
        throwsA(
          isA<ProviderException>().having(
            (error) => error.exception,
            'exception',
            isStateError,
          ),
        ),
      );
    }
  });

  test('it has no single day to save or to delete', () async {
    for (final act in <Future<Object> Function(TaskFormNotifier)>[
      (form) => form.saveOnlyThisDay(),
      (form) => form.delete(),
    ]) {
      final scene = await wholeRoutineForm();

      await expectLater(act(scene.form), throwsStateError);
    }
  });
}
