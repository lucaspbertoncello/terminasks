import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/refused_writes.dart';
import '../../../support/tasks/sample_task.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

void main() {
  test('delete takes the task away and says so in a toast', () async {
    final scene = await FormScene.of([
      sampleTask(),
    ], target: const TaskTarget('t1'));

    expect(await scene.form.delete(), isTrue);

    expect(await scene.board.find('t1'), isNull);
    expect(scene.board.toasts, ['tarefa excluída']);
    expect(scene.board.message, isNull);
  });

  test('a refused delete leaves the form as it was, with the reason, and may '
      'be asked again', () async {
    final scene = await FormScene.of([
      sampleTask(),
    ], target: const TaskTarget('t1'));
    final database = scene.board.database;
    scene.form.setTitle('Podar a roseira');
    final written = scene.state;
    await refuseWrites(database, 'tasks');

    expect(await scene.form.delete(), isFalse);
    expect(scene.state, written.copyWith(failure: () => _refused));
    expect(await scene.board.find('t1'), sampleTask());
    expect(scene.board.announced, [_refused]);

    await acceptWrites(database);
    expect(await scene.form.delete(), isTrue);
    expect(await scene.board.find('t1'), isNull);
  });

  test('a second delete is the same one, before and after it ends: a single '
      'toast', () async {
    final scene = await FormScene.of([
      sampleTask(),
    ], target: const TaskTarget('t1'));

    final first = scene.form.delete();
    expect(scene.form.delete(), same(first));
    await first;
    expect(await scene.form.delete(), isTrue);

    expect(scene.board.toasts, hasLength(1));
  });

  test('delete of a new task is a mistake in the code', () async {
    final scene = await FormScene.of([]);

    await expectLater(scene.form.delete(), throwsStateError);
  });
}
