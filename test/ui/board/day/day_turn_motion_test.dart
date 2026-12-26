import 'dart:async';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/board/day/day_turning_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/layer/board_layer.dart';
import 'package:terminasks/ui/board/layer/open_layer_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/board/motion/card_flight.dart';
import 'package:terminasks/ui/board/motion/card_flights_provider.dart';

import '../../../support/database/day_turn_scene.dart';
import '../../../support/fakes/fake_turn_motion.dart';
import '../../../support/routines/sample_part.dart';
import '../../../support/tasks/sample_task.dart';
import '../../../support/tasks/tasks_in_a_row.dart';

final Day _thursday = Day(2026, 12, 24);
final Day _friday = Day(2026, 12, 25);
final DateTime _midnight = DateTime(2026, 12, 25);

/// Two open tasks and one that is done. The day also has an open one, of a
/// routine.
final List<Task> _tasks = [
  ...tasksInARow(TaskStatus.todo, 1),
  ...tasksInARow(TaskStatus.doing, 1, name: 'doing'),
  ...tasksInARow(TaskStatus.done, 1, name: 'done'),
];

void main() {
  test('the open cards that are not of a routine leave first, then the turn is '
      'saved, and the late ones are asked for before the new day '
      'opens', () async {
    final scene = await DayTurnScene.of(_tasks, parts: [samplePart()]);
    final asked = <(String, Day, Day)>[];
    final motion = FakeTurnMotion(
      onAsked: (name) => asked.add((name, scene.today, scene.openDay)),
    );
    scene.container.read(dayTurningProvider.notifier).attach(motion);

    await scene.reach(_midnight);
    expect(motion.left?.ids, ['task0', 'doing0']);
    expect(motion.left?.to, _friday);
    expect((await scene.board.find('task0'))?.day, _thursday);
    expect(scene.isTurning, isTrue);

    motion.endLeaving();
    await scene.settle();
    expect(motion.arrived, unorderedEquals(['task0', 'doing0']));
    expect(asked, [
      ('leave', _thursday, _thursday),
      ('arrive', _friday, _thursday),
    ]);
    expect((scene.today, scene.openDay), (_friday, _friday));
    expect((await scene.board.find('task0'))?.day, _friday);
    expect(scene.isTurning, isTrue);
    expect(scene.board.toasts, isEmpty);

    motion.endArriving();
    await scene.settle();
    expect(scene.isTurning, isFalse);
    expect(scene.board.toasts, hasLength(1));
  });

  test('the calendar closes as the turn begins, and the help does '
      'not', () async {
    for (final (layer, stays) in [
      (const MonthCalendarLayer(), isNull),
      (const HelpLayer(), isA<HelpLayer>()),
    ]) {
      final scene = await DayTurnScene.of(_tasks, parts: [samplePart()]);
      scene.container
          .read(dayTurningProvider.notifier)
          .attach(FakeTurnMotion());
      scene.container.read(openLayerProvider.notifier).open(layer);

      await scene.reach(_midnight);

      expect(scene.isTurning, isTrue);
      expect(scene.container.read(openLayerProvider), stays);
    }
  });

  test('another day opened in the middle holds nothing, and at the end the new '
      'today is open', () async {
    final scene = await DayTurnScene.of(_tasks, parts: [samplePart()]);
    final motion = FakeTurnMotion();
    scene.container.read(dayTurningProvider.notifier).attach(motion);
    await scene.reach(_midnight);

    scene.container.read(openDayProvider.notifier).open(Day(2026, 12, 28));
    motion
      ..endLeaving()
      ..endArriving();
    await scene.settle();

    expect(scene.openDay, _friday);
  });

  final quiet = <(String, void Function(DayTurnScene scene))>[
    (
      'with the form open',
      (scene) => scene.container
          .read(openLayerProvider.notifier)
          .open(const TaskFormLayer(NewTaskTarget())),
    ),
    (
      'with another day open',
      (scene) => scene.container.read(openDayProvider.notifier).open(_friday),
    ),
    (
      'with a card in the air',
      (scene) => unawaited(
        scene.container
            .read(cardFlightsProvider.notifier)
            .fly(
              task: sampleTask(),
              isNarrow: false,
              from: Rect.zero,
              kind: FlightKind.toColumn,
            ),
      ),
    ),
    (
      'with a stage that left the screen',
      (scene) {
        final motion = FakeTurnMotion();
        scene.container.read(dayTurningProvider.notifier)
          ..attach(motion)
          ..detach(motion);
      },
    ),
  ];
  for (final (name, arrange) in quiet) {
    test('$name nothing is asked of the stage, and the turn is saved and '
        'told', () async {
      final scene = await DayTurnScene.of(_tasks, parts: [samplePart()]);
      final motion = FakeTurnMotion();
      scene.container.read(dayTurningProvider.notifier).attach(motion);
      arrange(scene);

      await scene.reach(_midnight);

      expect(motion.left, isNull);
      expect(motion.arrived, isNull);
      expect(scene.today, _friday);
      expect((await scene.board.find('task0'))?.day, _friday);
      expect(scene.board.toasts, hasLength(1));
      expect(scene.isTurning, isFalse);
    });
  }

  test('a stage that leaves does not take away the one that came after '
      'it', () async {
    final scene = await DayTurnScene.of(_tasks, parts: [samplePart()]);
    final (first, second) = (FakeTurnMotion(), FakeTurnMotion());
    scene.container.read(dayTurningProvider.notifier)
      ..attach(first)
      ..attach(second)
      ..detach(first);

    await scene.reach(_midnight);

    expect(first.left, isNull);
    expect(second.left, isNotNull);
  });
}
