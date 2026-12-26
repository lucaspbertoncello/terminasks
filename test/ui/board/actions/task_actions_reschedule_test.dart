import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/routines/occurrence.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/domain/tasks/task_times.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';
import 'package:terminasks/ui/views/initial_view_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/pump/pump_until_done.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/routines/water_category.dart';
import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);
final Day _friday = Day(2026, 12, 25);
final Day _tuesday = Day(2026, 12, 22);
final TaskTimes _afternoon = TaskTimes(ClockTime(14, 0), ClockTime(15, 0));

final _onAgenda = initialViewProvider.overrideWithValue(AppView.agenda);

Future<ActionsScene> _agendaWith(List<Task> tasks) {
  return ActionsScene.of(tasks, overrides: [_onAgenda]);
}

void main() {
  test(
    'it takes a task to the day and the hours, in the place that it had, and '
    'only announces them',
    () async {
      final before = sampleTask().copyWith(position: 7);
      final scene = await _agendaWith([
        before,
        sampleTask(id: 't2').copyWith(day: _friday, position: 2),
      ]);

      final change = await scene.actions.reschedule(
        't1',
        day: _friday,
        times: _afternoon,
      );

      final after = before.copyWith(
        day: _friday,
        dueDay: _friday,
        startTime: () => ClockTime(14, 0),
        endTime: ClockTime(15, 0),
      );
      expect(change, (before: before, after: after));
      expect(await scene.find('t1'), after);
      expect(scene.announced, [
        'Regar as plantas: sexta-feira, das 14:00 às 15:00.',
      ]);
      expect(scene.toasts, isEmpty);
      expect(scene.message, isNull);
    },
  );

  test('one of a routine changes its hours, and only on that day', () async {
    final scene = await ActionsScene.of(
      const [],
      parts: [samplePart()],
      categories: [waterCategory],
      overrides: [_onAgenda],
    );
    final id = occurrenceId((routineId: 'r1', day: _today));
    final next = occurrenceId((routineId: 'r1', day: _friday));
    final nextBefore = await scene.find(next);

    final change = await scene.actions.reschedule(
      id,
      day: _friday,
      times: _afternoon,
    );

    final saved = await scene.find(id);
    expect(saved, change?.after);
    expect(saved?.day, _today);
    expect(saved?.dueDay, _today);
    expect(saved?.startTime, ClockTime(14, 0));
    expect(await scene.find(next), nextBefore);
    // Where it is, and not where it was asked to go.
    expect(scene.announced.single, contains(': quinta-feira, das 14:00'));
  });

  test('on a day that is gone it goes to the late ones of today, and a toast '
      'says so', () async {
    final scene = await _agendaWith([sampleTask().copyWith(position: 7)]);

    await scene.actions.reschedule('t1', day: _tuesday, times: _afternoon);

    final after = await scene.find('t1');
    expect(after?.day, _today);
    expect(after?.dueDay, _tuesday);
    expect(after?.lateFromDay, _tuesday);
    expect(after?.status, TaskStatus.late);
    expect(after?.position, 7);
    expect(scene.toasts, [
      'esse dia já passou: a tarefa foi para o atraso de hoje',
    ]);
    // The day where it was dropped, and nothing of the column.
    expect(scene.announced, [
      'Regar as plantas: terça-feira, das 14:00 às 15:00.',
      scene.toasts.single,
    ]);
  });

  test('08:00 to 23:59 are its hours, and not any time', () async {
    final scene = await _agendaWith([sampleTask()]);

    await scene.actions.reschedule(
      't1',
      day: _today,
      times: TaskTimes(ClockTime(8, 0), ClockTime(23, 59)),
    );

    final after = await scene.find('t1');
    expect(after?.hasNoTime, isFalse);
    expect(after?.endTime, ClockTime(23, 59));
  });

  for (final (name, tasks, times) in [
    ('one that is gone', <Task>[], _afternoon),
    (
      'one that is done',
      [sampleTask().copyWith(status: TaskStatus.done)],
      _afternoon,
    ),
    (
      'one that would stay the same',
      [sampleTask()],
      TaskTimes(ClockTime(9, 0), ClockTime(10, 0)),
    ),
  ]) {
    test('$name is not saved, and nothing is said', () async {
      final scene = await _agendaWith(tasks);

      final change = await scene.actions.reschedule(
        't1',
        day: _today,
        times: times,
      );

      expect(change, isNull);
      expect(scene.saved, isEmpty);
      expect(scene.announced, isEmpty);
      expect(scene.toasts, isEmpty);
    });
  }

  test('the task is the one that the writes before left', () async {
    final scene = await _agendaWith([sampleTask()]);
    final ahead = Completer<void>();
    unawaited(scene.container.read(writeQueueProvider).run(() => ahead.future));
    final completed = scene.actions.toggle('t1');

    final change = scene.actions.reschedule(
      't1',
      day: _friday,
      times: _afternoon,
    );
    ahead.complete();

    expect((await completed)?.after.status, TaskStatus.done);
    expect(await change, isNull);
    expect((await scene.find('t1'))?.day, _today);
  });

  testWidgets('a refused write gives null, and its reason for 7 s', (
    tester,
  ) async {
    final scene = await pumpUntilDone(
      tester,
      () => _agendaWith([sampleTask()]),
    );
    await pumpUntilDone(tester, () => scene.refuseChangesOf('t1'));

    final change = await pumpUntilDone(
      tester,
      () => scene.actions.reschedule('t1', day: _friday, times: _afternoon),
    );

    const refused = 'o banco recusou a gravação; a mudança foi desfeita';
    expect(change, isNull);
    expect(scene.announced, [refused]);
    expect(scene.message?.kind, StatusMessageKind.failure);
    await tester.pump(const Duration(milliseconds: 6999));
    expect(scene.message?.text, refused);
    await tester.pump(const Duration(milliseconds: 1));
    expect(scene.message, isNull);
  });
}
