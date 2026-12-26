import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/routines/part_rows.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/tasks/create_task.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/week/day_pulse_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/whole_routine_scene.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_draft.dart';

const String _ended = 'a repetição parou; este dia ficou como tarefa normal';
const String _stopped = 'a tarefa fixa parou de repetir';

/// Saves the routine with no repetition, by a draft of another day.
Future<void> _end(ActionsScene scene) async {
  final draft = sampleDraft(categoryId: 'c1', day: Day(2026, 12, 20));
  expect(await scene.routineActions.saveWhole('r1', draft, null), isNull);
}

/// The ordinary task that is born on [day].
Task? _bornOn(Day day) {
  return createTask(
    sampleDraft(categoryId: 'c1', day: day),
    id: 'new1',
    today: wholeToday,
  );
}

void main() {
  final today = routineTaskOn(wholeToday);
  final untilYesterday = samplePart(untilDay: wholeYesterday);

  for (final (name, tasks, removed) in [
    ('nobody touched', <Task>[], <String>{}),
    ('was saved', [today], <String>{}),
    ('was an ordinary task', [routineTaskOn(wholeToday, id: 't1')], <String>{}),
    ('was deleted', [today], {today.id}),
  ]) {
    test('when the one of today $name, today is left with an ordinary task '
        'alone', () async {
      final scene = await wholeRoutineScene(tasks: tasks, removed: removed);

      await _end(scene);

      expect(await scene.tasksOn(wholeToday), [_bornOn(wholeToday)]);
      expect(await scene.tasksOn(wholeTomorrow), isEmpty);
      expect(await scene.titlesOn(wholeYesterday), ['Regar as plantas']);
      expect(await readParts(scene.database), [untilYesterday]);
      expect(scene.toasts, [_ended]);
      expect(scene.message, isNull);
    });
  }

  test('one that does not fall on today leaves its task there all the '
      'same', () async {
    final mondays = samplePart(weekdays: Weekdays([1]));
    final scene = await wholeRoutineScene(parts: [mondays]);

    await _end(scene);

    expect(await scene.tasksOn(wholeToday), [_bornOn(wholeToday)]);
    expect(await scene.tasksOn(wholeMonday), isEmpty);
    expect(scene.toasts, [_ended]);
  });

  test('one that is to start leaves its task on the day it would start, and '
      'tells which', () async {
    final scene = await wholeRoutineScene(
      parts: [samplePart(sinceDay: wholeMonday)],
    );

    await _end(scene);

    expect(await scene.tasksOn(wholeMonday), [_bornOn(wholeMonday)]);
    expect(await scene.tasksOn(wholeToday), isEmpty);
    expect(await readParts(scene.database), isEmpty);
    expect(scene.toasts, ['tarefa marcada para seg, 28 de dezembro', _ended]);
    expect(scene.container.read(dayPulseProvider), (
      count: 1,
      day: wholeMonday,
    ));
  });

  for (final (name, parts, born) in [
    ('today', [samplePart()], wholeToday),
    ('its first day', [samplePart(sinceDay: wholeMonday)], wholeMonday),
  ]) {
    test('asked for with $name open, where its task is born, it does not tell '
        'the day', () async {
      final scene = await wholeRoutineScene(parts: parts);
      final openDay = scene.container.read(openDayProvider.notifier)
        ..open(born);

      final ended = _end(scene);
      openDay.open(Day(2026, 12, 30));
      await ended;

      expect(await scene.tasksOn(born), [_bornOn(born)]);
      expect(scene.toasts, [_ended]);
      expect(scene.container.read(dayPulseProvider), isNull);
    });
  }

  test('asked for on another day, it tells that its task is of '
      'today', () async {
    final scene = await wholeRoutineScene();
    scene.container.read(openDayProvider.notifier).open(wholeMonday);

    await _end(scene);

    expect(scene.toasts, ['tarefa marcada para qui, 24 de dezembro', _ended]);
    expect(scene.container.read(dayPulseProvider)?.day, wholeToday);
  });

  test('the new task goes on top of the ordinary ones of the day', () async {
    final other = routineTaskOn(
      wholeToday,
      id: 't1',
    ).copyWith(routineId: () => null, position: 5);
    final scene = await wholeRoutineScene(tasks: [other]);

    await _end(scene);

    expect((await scene.find('new1'))?.position, lessThan(5));
  });

  test('when the one of today is done, no task is born, and it stays as it '
      'is', () async {
    final done = routineTaskOn(wholeToday, isDone: true);
    final scene = await wholeRoutineScene(tasks: [done]);

    await _end(scene);

    expect(await scene.tasksOn(wholeToday), [done]);
    expect(await scene.tasksOn(wholeTomorrow), isEmpty);
    expect(await readParts(scene.database), [untilYesterday]);
    expect(scene.toasts, [_stopped]);
    expect(scene.message, isNull);
  });
}
