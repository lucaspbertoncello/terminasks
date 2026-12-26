import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/agenda/place_in_agenda.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../../../support/drag/agenda_drag_scene.dart';
import '../../../support/tasks/sample_task.dart';

final Day _friday = Day(2026, 12, 25);

final Task _before = sampleTask();
final Task _after = placeInAgenda(
  _before,
  day: _friday,
  times: hoursFrom(14, 15),
  today: Day(2026, 12, 24),
);
final _change = (before: _before, after: _after);

/// A block that was dropped on [_friday], with nothing saved yet.
Future<AgendaDragScene> _dropped() async {
  final scene = await AgendaDragScene.taken();
  scene.notifier.aimAt(_friday, hoursFrom(14, 15));
  unawaited(scene.notifier.drop());
  await pumpEventQueue();
  expect(scene.drag?.day, _friday);
  return scene;
}

void main() {
  test('it ends once it is saved and the list has the change', () async {
    final scene = await _dropped();

    await scene.answer(_change);
    expect(scene.drag, isNotNull);
    await scene.arrive([_before, sampleTask(id: 't2')]);
    expect(scene.drag, isNotNull);

    await scene.arrive([_after, sampleTask(id: 't2')]);
    expect(scene.drag, isNull);
  });

  test('it ends also when the list has a second change of the task, and never '
      'had the first', () async {
    final scene = await _dropped();
    await scene.answer(_change);

    await scene.arrive([_after.copyWith(status: TaskStatus.doing)]);

    expect(scene.drag, isNull);
  });

  test('it ends when the task is not in the list any more', () async {
    final scene = await _dropped();
    await scene.answer(_change);

    await scene.arrive([]);

    expect(scene.drag, isNull);
  });

  test('it ends with the answer when the list came before it, and not '
      'earlier', () async {
    final scene = await _dropped();

    await scene.arrive([_after]);
    expect(scene.drag, isNotNull);
    await scene.answer(_change);

    expect(scene.drag, isNull);
  });

  test('the task as the agenda had it is not the change, when the database had '
      'another one', () async {
    final scene = await _dropped();
    final renamed = _before.copyWith(title: 'Podar as plantas');

    await scene.answer((
      before: renamed,
      after: _after.copyWith(title: renamed.title),
    ));
    expect(scene.drag, isNotNull);
    await scene.arrive([renamed]);
    expect(scene.drag, isNotNull);

    await scene.arrive([_after.copyWith(title: renamed.title)]);
    expect(scene.drag, isNull);
  });

  test('it ends at once when nothing was saved', () async {
    final scene = await _dropped();

    await scene.answer(null);

    expect(scene.drag, isNull);
  });

  test('it ends when the write breaks', () async {
    final scene = await AgendaDragScene.taken();
    scene.notifier.aimAt(_friday, hoursFrom(14, 15));
    final dropped = expectLater(scene.notifier.drop(), throwsStateError);

    await scene.breakAnswer(StateError('broken'));

    await dropped;
    expect(scene.drag, isNull);
  });

  test('it ends when the list cannot be read', () async {
    final scene = await _dropped();
    await scene.answer(_change);

    await scene.failReading();

    expect(scene.drag, isNull);
  });

  for (final isAnswered in [false, true]) {
    final when = isAnswered ? 'with the list to come' : 'with nothing saved';

    test('it ends when another week opens, $when', () async {
      final scene = await _dropped();
      if (isAnswered) {
        await scene.answer(_change);
      }

      scene.container.read(openDayProvider.notifier).open(Day(2026, 12, 31));
      await pumpEventQueue();

      expect(scene.drag, isNull);
    });

    test('it ends when the agenda leaves, $when, and what comes later is not '
        'of the next drag', () async {
      final scene = await _dropped();
      if (isAnswered) {
        await scene.answer(_change);
      }
      scene.notifier.forget();
      expect(scene.drag, isNull);

      scene.take(sampleTask(id: 't2'));
      if (!isAnswered) {
        await scene.answer(_change);
      }
      await scene.arrive([_after, sampleTask(id: 't2')]);

      expect(scene.drag?.task.id, 't2');
    });
  }
}
