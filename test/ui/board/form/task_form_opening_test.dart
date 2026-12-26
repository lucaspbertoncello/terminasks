import 'package:flutter_riverpod/misc.dart' show ProviderException;
import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/categories/category.dart';
import 'package:terminasks/domain/categories/category_color.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/domain/tasks/task_status.dart';
import 'package:terminasks/ui/agenda/agenda_provider.dart';
import 'package:terminasks/ui/board/categories/categories_provider.dart';
import 'package:terminasks/ui/board/day/open_day_provider.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/tasks/sample_task.dart';

final Day _saturday = Day(2026, 12, 26);
final Day _nextWeek = Day(2026, 12, 29);
final Day _lastWeek = Day(2026, 12, 17);

Category _category(String id, CategoryColor color) {
  return Category(id: id, name: 'Assunto $id', color: color);
}

void main() {
  final garden = _category('c1', CategoryColor.green);
  final kitchen = _category('c2', CategoryColor.red);

  test('a new one opens blank, on the open day, at any time, medium and with '
      'the first category', () async {
    final scene = await FormScene.of(
      [],
      categories: [garden, kitchen],
      openDay: _saturday,
    );

    final state = scene.state;
    expect(state.task, isNull);
    expect(state.title, isEmpty);
    expect(state.description, isEmpty);
    expect(state.day, _saturday);
    expect(state.start, ClockTime(8, 0));
    expect(state.end, ClockTime(23, 59));
    expect(state.priority, TaskPriority.medium);
    expect(state.category, garden);
    expect(state.isTitleMissing, isFalse);
    expect(state.failure, isNull);
  });

  test('a new one opens with no category when there is none', () async {
    final scene = await FormScene.of([], categories: []);

    expect(scene.state.category, isNull);
  });

  test('an edited one opens with what the task has, on the day of its '
      'deadline', () async {
    final task = sampleTask().copyWith(
      description: 'Só as da varanda.',
      dueDay: Day(2026, 12, 22),
      status: TaskStatus.late,
      priority: TaskPriority.extreme,
      categoryId: () => 'c2',
    );
    final scene = await FormScene.of(
      [task],
      target: const TaskTarget('t1'),
      categories: [garden, kitchen],
    );

    final state = scene.state;
    expect(state.task, task);
    expect(state.title, 'Regar as plantas');
    expect(state.description, 'Só as da varanda.');
    expect(state.day, Day(2026, 12, 22));
    expect(state.start, ClockTime(9, 0));
    expect(state.end, ClockTime(10, 0));
    expect(state.priority, TaskPriority.extreme);
    expect(state.category, kitchen);
  });

  test('a task with no time opens from 08:00 to 23:59', () async {
    final task = sampleTask().copyWith(hasNoTime: true, startTime: () => null);
    final scene = await FormScene.of([task], target: const TaskTarget('t1'));

    expect(scene.state.start, ClockTime(8, 0));
    expect(scene.state.end, ClockTime(23, 59));
  });

  test('a task with only a deadline opens with no start', () async {
    final task = sampleTask().copyWith(startTime: () => null);
    final scene = await FormScene.of([task], target: const TaskTarget('t1'));

    expect(scene.state.start, isNull);
    expect(scene.state.end, ClockTime(10, 0));
  });

  test('a task of another day of the open week opens too', () async {
    final task = sampleTask().copyWith(day: _saturday, dueDay: _saturday);
    final scene = await FormScene.of([task], target: const TaskTarget('t1'));

    expect(scene.state.task, task);
  });

  test('a task of the open week opens when that is not the week of '
      'today', () async {
    final task = sampleTask().copyWith(day: _nextWeek, dueDay: _nextWeek);
    final scene = await FormScene.of(
      [task],
      target: const TaskTarget('t1'),
      openDay: _nextWeek,
    );

    expect(scene.state.task, task);
  });

  test('a task whose category is gone opens with none, and is saved '
      'so', () async {
    final scene = await FormScene.of(
      [sampleTask().copyWith(categoryId: () => 'c2')],
      target: const TaskTarget('t1'),
      categories: [garden, kitchen],
      overrides: [
        categoriesProvider.overrideWith((ref) => Stream.value([garden])),
      ],
    );
    expect(scene.state.category, isNull);

    await scene.form.save();

    expect((await scene.board.find('t1'))?.categoryId, isNull);
  });

  test('nothing that changes behind it touches what was written', () async {
    final scene = await FormScene.of([
      sampleTask(),
    ], target: const TaskTarget('t1'));
    final container = scene.board.container;
    scene.form.setTitle('Podar a roseira');
    final written = scene.state;

    await container
        .read(tasksRepositoryProvider)
        .save(sampleTask().copyWith(title: 'Outra', description: 'Outra'));
    await container
        .read(categoriesRepositoryProvider)
        .add(_category('c9', CategoryColor.orange));
    await pumpEventQueue();
    container.read(openDayProvider.notifier).open(_nextWeek);
    await pumpEventQueue();

    expect(container.read(categoriesProvider).value, hasLength(6));
    expect(scene.state, written);
  });

  test('one that lives in today opens over a week that is over', () async {
    final late = sampleTask().copyWith(lateFromDay: () => _lastWeek);
    final scene = await FormScene.of([late]);
    final container = scene.board.container;
    container
      ..listen(agendaProvider, (_, _) {})
      ..read(openDayProvider.notifier).open(_lastWeek);
    await pumpEventQueue();

    expect(container.read(taskFormProvider(const TaskTarget('t1'))).task, late);
  });

  test('opening a task that is not in the open week is a mistake in the '
      'code', () async {
    final scene = await FormScene.of([
      sampleTask().copyWith(day: _nextWeek, dueDay: _nextWeek),
    ]);

    for (final id in ['t1', 'gone']) {
      expect(
        () => scene.board.container.read(taskFormProvider(TaskTarget(id))),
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
}
