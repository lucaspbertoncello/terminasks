import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag.dart';
import 'package:terminasks/ui/agenda/drag/agenda_drag_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/drag/agenda_drag_scene.dart';
import '../../../support/tasks/sample_task.dart';

final Day _today = Day(2026, 12, 24);
final Day _friday = Day(2026, 12, 25);

void main() {
  test('a block that is taken is where it was', () async {
    final scene = await AgendaDragScene.taken();

    expect(scene.drag, (
      task: sampleTask(),
      from: (start: 540, end: 600),
      day: _today,
      times: hoursFrom(9, 10),
      isStretching: false,
    ));
  });

  test('it changes only when the day or the hours do', () async {
    final scene = await AgendaDragScene.taken();
    final told = <AgendaDrag?>[];
    scene.container.listen(agendaDragProvider, (_, drag) => told.add(drag));

    scene.notifier
      ..aimAt(_today, hoursFrom(9, 10))
      ..aimAt(_today, hoursFrom(11, 12))
      ..aimAt(_today, hoursFrom(11, 12))
      ..aimAt(_friday, hoursFrom(11, 12));

    expect(
      [for (final drag in told) (drag?.day, drag?.times)],
      [(_today, hoursFrom(11, 12)), (_friday, hoursFrom(11, 12))],
    );
    expect(told.last?.from, (start: 540, end: 600));
  });

  test('there is one at a time', () async {
    final scene = await AgendaDragScene.taken();

    scene.take(sampleTask(id: 't2'));

    expect(scene.drag?.task.id, 't1');
  });

  test('cancelled, it is over, and nothing is asked to be saved', () async {
    final scene = await AgendaDragScene.taken();
    scene.notifier.aimAt(_friday, hoursFrom(11, 12));
    expect(scene.drag?.day, _friday);
    scene.notifier.cancel();
    expect(scene.drag, isNull);

    // With nothing in the hand, none of these do anything.
    scene.notifier
      ..aimAt(_friday, hoursFrom(11, 12))
      ..cancel();
    await scene.notifier.drop();
    expect(scene.drag, isNull);
  });

  test('dropped in the place that it had, it is over at once', () async {
    final scene = await AgendaDragScene.taken();
    scene.notifier
      ..aimAt(_friday, hoursFrom(11, 12))
      ..aimAt(_today, hoursFrom(9, 10));
    expect(scene.drag?.day, _today);

    final dropped = scene.notifier.drop();

    // The write of this scene never ends: it was not asked for.
    expect(scene.drag, isNull);
    await dropped;
  });

  test('once dropped, it neither moves nor goes back', () async {
    final scene = await AgendaDragScene.taken();
    scene.notifier.aimAt(_friday, hoursFrom(11, 12));
    unawaited(scene.notifier.drop());
    final dropped = scene.drag;

    scene.notifier
      ..aimAt(_today, hoursFrom(20, 21))
      ..cancel();

    expect(dropped?.day, _friday);
    expect(scene.drag, dropped);
  });

  test('another week that opens ends a drag in the middle', () async {
    final scene = await AgendaDragScene.taken();
    final openDay = scene.container.read(openDayProvider.notifier)
      ..open(_friday);
    expect(scene.drag, isNotNull);

    openDay.open(Day(2026, 12, 31));
    expect(scene.container.read(openDayProvider), Day(2026, 12, 31));

    expect(scene.drag, isNull);
  });

  test('with the database, what is saved is where it was dropped, and the drag '
      'ends', () async {
    final scene = await ActionsScene.of([sampleTask()]);
    final notifier = scene.container.read(agendaDragProvider.notifier)
      ..start(
        sampleTask(),
        from: (start: 540, end: 600),
        day: _today,
        isStretching: false,
      )
      ..aimAt(_friday, hoursFrom(14, 15));

    await notifier.drop();

    expect(scene.container.read(agendaDragProvider), isNull);
    final saved = await scene.container
        .read(tasksRepositoryProvider)
        .find('t1');
    expect(saved?.day, _friday);
    expect(saved?.startTime, hoursFrom(14, 15).start);
    expect(scene.announced, hasLength(1));
  });
}
