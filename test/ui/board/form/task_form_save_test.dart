import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/calendar/clock_time.dart';
import 'package:terminasks/domain/calendar/day.dart';
import 'package:terminasks/domain/tasks/task.dart';
import 'package:terminasks/domain/tasks/task_priority.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/tasks/sample_task.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

final Day _today = Day(2026, 12, 24);

extension on FormScene {
  Future<List<Task>> tasksOfToday() {
    return board.container.read(tasksRepositoryProvider).ofDay(_today);
  }
}

void main() {
  for (final title in ['', '   ']) {
    test('the title "$title" is missing: nothing is saved', () async {
      final scene = await FormScene.of([
        sampleTask(),
      ], target: const TaskTarget('t1'));
      scene.form
        ..setTitle(title)
        ..setDescription('A alta.');

      expect(await scene.form.save(), TaskFormOutcome.titleMissing);

      expect(scene.state.isTitleMissing, isTrue);
      expect(scene.state.description, 'A alta.');
      expect(await scene.board.find('t1'), sampleTask());
      expect(scene.board.announced, isEmpty);
    });
  }

  test('a form with the title put right is saved', () async {
    final scene = await FormScene.of([]);
    await scene.form.save();
    scene.form.setTitle('Podar');

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect(await scene.tasksOfToday(), hasLength(1));
  });

  test('a new task is saved with all that was written, once it says '
      'saved', () async {
    final scene = await FormScene.of([]);
    final category = scene.categories.last;
    scene.form
      ..setTitle(' Podar a roseira ')
      ..setDescription(' A alta. ')
      ..setStart(ClockTime(14, 0))
      ..setEnd(ClockTime(15, 0))
      ..setPriority(TaskPriority.high)
      ..setCategory(category);

    expect(await scene.form.save(), TaskFormOutcome.saved);

    final [task] = await scene.tasksOfToday();
    expect(
      task,
      sampleTask(id: task.id).copyWith(
        title: 'Podar a roseira',
        description: 'A alta.',
        startTime: () => ClockTime(14, 0),
        endTime: ClockTime(15, 0),
        priority: TaskPriority.high,
        categoryId: () => category.id,
      ),
    );
  });

  test('an edited task is changed, and no other is born', () async {
    final scene = await FormScene.of([
      sampleTask(),
    ], target: const TaskTarget('t1'));
    scene.form.setTitle('Podar a roseira');

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect(await scene.tasksOfToday(), [
      sampleTask().copyWith(title: 'Podar a roseira'),
    ]);
  });

  for (final (name, target) in [
    ('new', const NewTaskTarget()),
    ('edited', const TaskTarget('t1')),
  ]) {
    test('a refused $name task leaves the form as it was, with the reason, '
        'and may be saved later', () async {
      final scene = await FormScene.of([sampleTask()], target: target);
      final database = scene.board.database;
      scene.form.setTitle('Podar a roseira');
      final written = scene.state;
      await refuseWrites(database, 'tasks');

      expect(await scene.form.save(), TaskFormOutcome.refused);
      expect(scene.state, written.copyWith(failure: () => _refused));
      expect(scene.board.announced, [_refused]);

      await acceptWrites(database);
      expect(await scene.form.save(), TaskFormOutcome.saved);
      final titles = (await scene.tasksOfToday()).map((task) => task.title);
      expect(titles, contains('Podar a roseira'));
    });
  }

  test('a second refusal with nothing edited is told to the screen reader '
      'again', () async {
    final scene = await FormScene.of([]);
    scene.form.setTitle('Podar');
    await refuseWrites(scene.board.database, 'tasks');

    await scene.form.save();
    await scene.form.save();

    expect(scene.board.announced, [_refused, _refused]);
  });

  test('a second save before the first ends is the same one: a single '
      'task', () async {
    final scene = await FormScene.of([]);
    scene.form.setTitle('Podar');

    final first = scene.form.save();
    final second = scene.form.save();

    expect(second, same(first));
    expect(await first, TaskFormOutcome.saved);
    expect(await scene.tasksOfToday(), hasLength(1));
  });

  test('a save after the form was saved makes no other task', () async {
    final scene = await FormScene.of([]);
    scene.form.setTitle('Podar');
    await scene.form.save();

    expect(await scene.form.save(), TaskFormOutcome.saved);

    expect(await scene.tasksOfToday(), hasLength(1));
  });

  test('a form opened after another was saved is a new one', () async {
    final scene = await FormScene.of([]);
    final container = scene.board.container;
    scene.form.setTitle('Podar');
    await scene.form.save();

    container.invalidate(taskFormProvider(const NewTaskTarget()));
    expect(scene.state.title, isEmpty);
    scene.form.setTitle('Regar');
    await scene.form.save();

    expect(await scene.tasksOfToday(), hasLength(2));
  });
}
