import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/agenda/agenda_outcome.dart';
import 'package:terminasks/domain/agenda/agenda_week.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/day/today_provider.dart';

import '../../support/database/actions_scene.dart';
import '../../support/database/board_container.dart';
import '../../support/database/save_parts.dart';
import '../../support/fakes/watched_tasks_repository.dart';
import '../../support/oracle/measured_moment.dart';
import '../../support/routines/sample_part.dart';
import '../../support/routines/water_category.dart';
import '../../support/tasks/sample_task.dart';

/// What the agenda of [container] says, watched as the screen does.
AsyncValue<AgendaWeek> Function() _watched(ProviderContainer container) {
  return container.listen(agendaProvider, (_, _) {}).read;
}

/// The ids of the blocks of each day of [week], from Monday.
List<List<String>> _blocksOf(AsyncValue<AgendaWeek> week) {
  return [
    for (final day in week.requireValue.days)
      [for (final block in day.blocks) block.task.id],
  ];
}

void main() {
  test('it loads until the tasks and the categories come', () async {
    final categories = StreamController<List<Category>>();
    addTearDown(categories.close);
    final container = await boardContainer(
      tasks: [sampleTask()],
      overrides: [categoriesProvider.overrideWith((ref) => categories.stream)],
    );
    final agenda = _watched(container);
    expect(agenda().isLoading, isTrue);

    await pumpEventQueue();
    expect(agenda().isLoading, isTrue);

    categories.add(const []);
    await pumpEventQueue();
    expect(_blocksOf(agenda())[3], ['t1']);
  });

  test('a task saved, changed or deleted changes the agenda', () async {
    final container = await boardContainer();
    final agenda = _watched(container);
    final tasks = container.read(tasksRepositoryProvider);
    await pumpEventQueue();
    expect(_blocksOf(agenda()), everyElement(isEmpty));

    await tasks.add(sampleTask());
    await pumpEventQueue();
    expect(_blocksOf(agenda())[3], ['t1']);

    await tasks.save(sampleTask().copyWith(day: Day(2026, 12, 25)));
    await pumpEventQueue();
    expect(_blocksOf(agenda())[3], isEmpty);
    expect(_blocksOf(agenda())[4], ['t1']);

    await tasks.delete('t1');
    await pumpEventQueue();
    expect(_blocksOf(agenda()), everyElement(isEmpty));
  });

  test('a part of a routine that is saved changes the agenda', () async {
    final scene = await ActionsScene.of(const [], categories: [waterCategory]);
    final agenda = _watched(scene.container);
    await pumpEventQueue();
    expect(_blocksOf(agenda()), everyElement(isEmpty));

    await saveParts(scene.database, [
      samplePart(sinceDay: Day(2026, 12, 25)),
    ], now: () => measuredMoment);
    await pumpEventQueue();

    expect(_blocksOf(agenda()).map((day) => day.length), [0, 0, 0, 0, 1, 1, 1]);
  });

  test('a failure is worth more than what was read, and goes with the next '
      'list', () async {
    final lists = StreamController<List<Task>>.broadcast();
    addTearDown(lists.close);
    final container = await boardContainer(
      overrides: [watchedTasksRepository(answer: () => lists.stream)],
    );
    final agenda = _watched(container);
    await pumpEventQueue();
    lists.add([sampleTask()]);
    await pumpEventQueue();
    expect(agenda(), isA<AsyncData<AgendaWeek>>());

    lists.addError(StateError('broken'));
    await pumpEventQueue();
    expect(agenda(), isA<AsyncError<AgendaWeek>>());

    lists.add([sampleTask().copyWith(startTime: () => ClockTime(4, 30))]);
    await pumpEventQueue();
    expect(agenda().requireValue.firstHour, 4);
  });

  test('over a week that is over, a failure reading the one of today is told '
      'too', () async {
    final ofToday = StreamController<List<Task>>();
    addTearDown(ofToday.close);
    final readings = [ofToday.stream, Stream.value(<Task>[])];
    final container = await boardContainer(
      overrides: [watchedTasksRepository(answer: () => readings.removeAt(0))],
    );
    final agenda = _watched(container);
    ofToday.add(const []);
    await pumpEventQueue();
    container.read(openDayProvider.notifier).open(Day(2026, 12, 17));
    await pumpEventQueue();
    expect(agenda().requireValue.days.first.day, Day(2026, 12, 14));

    ofToday.addError(StateError('broken'));
    await pumpEventQueue();

    expect(agenda(), isA<AsyncError<AgendaWeek>>());
  });

  test(
    'when the day turns, what was done in the one before is a plate',
    () async {
      final container = await boardContainer(
        tasks: [sampleTask().copyWith(status: TaskStatus.done)],
      );
      final agenda = _watched(container);
      await pumpEventQueue();
      AgendaOutcome? outcome() =>
          agenda().requireValue.days[3].blocks.single.outcome;
      expect(outcome(), isNull);

      container.read(todayProvider.notifier).turnTo(Day(2026, 12, 25));
      await pumpEventQueue();

      expect(outcome(), AgendaOutcome.done);
    },
  );

  test('categories that cannot be read are a failure too', () async {
    final container = await boardContainer(
      overrides: [
        categoriesRepositoryProvider.overrideWith(
          (ref) => throw StateError('broken'),
        ),
      ],
    );
    final agenda = _watched(container);
    await pumpEventQueue();

    expect(agenda(), isA<AsyncError<AgendaWeek>>());
  });
}
