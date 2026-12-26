import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/categories/categories_repository_provider.dart';
import 'package:terminasks/data/routines/routines_repository_provider.dart';
import 'package:terminasks/data/tasks/tasks_repository_provider.dart';
import 'package:terminasks/domain/routines/weekdays.dart';
import 'package:terminasks/domain/views/app_view.dart';
import 'package:terminasks/ui/board/categories/category_actions_provider.dart';

import '../../../support/database/actions_scene.dart';
import '../../../support/database/board_container.dart';
import '../../../support/database/create_by_command_scene.dart';
import '../../../support/database/whole_routine_scene.dart';
import '../../../support/sound/recorded_sounds.dart';
import '../../../support/tasks/sample_draft.dart';
import '../../../support/tasks/sample_task.dart';

/// The board with the category `c1`, which the task `t1` and the routine `r1`
/// have.
Future<ActionsScene> _scene() async {
  final scene = await wholeRoutineScene(
    tasks: [
      sampleTask().copyWith(categoryId: () => 'c1'),
      routineTaskOn(wholeToday),
    ],
  );
  await boardLoaded(scene.container);
  return scene;
}

/// Asks to delete the category [id], which the next write waits for.
void _delete(ActionsScene scene, String id) {
  unawaited(scene.container.read(categoryActionsProvider).delete(id));
}

void main() {
  const chosen = 'c1';

  test('a task is created with no category when the one that was chosen is '
      'gone', () async {
    final scene = await _scene();
    _delete(scene, chosen);

    final failure = await scene.actions.create(sampleDraft(categoryId: chosen));

    expect(failure, isNull);
    expect((await scene.find('new1'))?.categoryId, isNull);
  });

  test('a task is edited with no category when its own is gone', () async {
    final scene = await _scene();
    _delete(scene, chosen);

    final failure = await scene.actions.edit(
      't1',
      sampleDraft(categoryId: chosen),
    );

    expect(failure, isNull);
    final task = await scene.find('t1');
    expect((task?.title, task?.categoryId), ('Regar tudo', null));
  });

  test('every day of a routine is saved with no category when its own is '
      'gone', () async {
    final scene = await _scene();
    _delete(scene, chosen);

    final failure = await scene.routineActions.saveAll(
      'r1@2026-12-24',
      sampleDraft(categoryId: chosen),
      Weekdays.workdays,
    );

    expect(failure, isNull);
    final parts = await scene.container
        .read(routinesRepositoryProvider)
        .partsOf('r1');
    expect([for (final part in parts) part.content.categoryId], [null, null]);
    expect((await scene.find('r1@2026-12-24'))?.categoryId, isNull);
  });

  test('a command creates the task with no category when the one that it read '
      'is gone', () async {
    final scene = await createByCommandScene(
      AppView.board,
      sounds: RecordedSounds(),
    );
    final categories = scene.container.read(categoriesRepositoryProvider);
    final first = (await categories.all()).first.id;
    _delete(scene, first);

    await createByCommand(scene, sampleDraft(categoryId: first));

    final task = await scene.find('new');
    expect((task?.title, task?.categoryId), ('Regar tudo', null));
  });

  test('the note of a draft stays when its category is gone, the new one and '
      'the one that exists', () async {
    final scene = await _scene();
    _delete(scene, chosen);

    for (final isNew in [true, false]) {
      await scene.actions.create(
        sampleDraft(categoryId: chosen, note: (id: 'n1', isNew: isNew)),
      );
    }

    for (final id in ['new1', 'new2']) {
      final task = await scene.find(id);
      expect((task?.noteId, task?.categoryId), ('n1', null), reason: id);
    }
  });

  test('a creation that the app does not wait for is saved all the '
      'same', () async {
    final scene = await _scene();
    // A note that exists, which is looked for before the category.
    await scene.actions.create(
      sampleDraft(categoryId: chosen, note: (id: 'n1', isNew: true)),
    );
    // Nothing of the app can be read after it is gone.
    final tasks = scene.container.read(tasksRepositoryProvider);
    final held = Completer<void>();
    final ahead = scene.database.transaction(() => held.future);
    final saved = scene.actions.create(
      sampleDraft(categoryId: chosen, note: (id: 'n1', isNew: false)),
    );
    await pumpEventQueue();

    scene.container.dispose();
    held.complete();
    await ahead;

    expect(await saved, isNull);
    final task = await tasks.find('new2');
    expect((task?.noteId, task?.categoryId), ('n1', chosen));
  });

  test('the category that counts is the one of the database when the turn of '
      'the save comes', () async {
    final scene = await _scene();
    _delete(scene, chosen);
    final born = scene.container.read(categoryActionsProvider).create('Horta');

    await scene.actions.create(sampleDraft(categoryId: 'new1'));
    await scene.actions.create(sampleDraft(categoryId: chosen));

    expect((await born)?.id, 'new1');
    expect((await scene.find('new2'))?.categoryId, 'new1');
    final last = await scene.find('new3');
    expect((last?.title, last?.categoryId), ('Regar tudo', null));
  });
}
