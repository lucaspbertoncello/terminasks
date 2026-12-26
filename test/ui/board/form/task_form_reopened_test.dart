import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:terminasks/data/shared/write_queue/write_queue_provider.dart';
import 'package:terminasks/domain/routines/repetition.dart';
import 'package:terminasks/ui/board/form/task_form_changes.dart';
import 'package:terminasks/ui/board/form/task_form_provider.dart';
import 'package:terminasks/ui/board/layer/task_form_target.dart';
import 'package:terminasks/ui/status_bar/status_message.dart';

import '../../../support/database/form_scene.dart';
import '../../../support/database/refused_writes.dart';

const String _refused = 'o banco recusou a gravação; a mudança foi desfeita';

/// Holds the queue of writes, does [act] in the form of a new task, and opens
/// another one in its place, as the board does. Gives what lets the queue go.
Completer<void> _reopenDuring(FormScene scene, void Function() act) {
  final container = scene.board.container;
  final ahead = Completer<void>();
  unawaited(container.read(writeQueueProvider).run(() => ahead.future));
  act();
  container.invalidate(taskFormProvider(const NewTaskTarget()));
  return ahead;
}

void main() {
  for (final (name, kind) in [
    ('task', RepetitionKind.none),
    ('routine', RepetitionKind.everyDay),
  ]) {
    test('a new $name refused after another form opened is told on the status '
        'bar, and the other form is not touched', () async {
      final scene = await FormScene.of([]);
      final table = kind == RepetitionKind.none ? 'tasks' : 'routines';
      await refuseWrites(scene.board.database, table);
      scene.form
        ..setTitle('Podar')
        ..chooseRepetition(kind);

      late final Future<TaskFormOutcome> outcome;
      final ahead = _reopenDuring(scene, () => outcome = scene.form.save());
      scene.form.setTitle('Regar');
      final written = scene.state;
      ahead.complete();

      expect(await outcome, TaskFormOutcome.refused);
      expect(scene.state, written);
      expect(scene.state.failure, isNull);
      expect(scene.board.message?.text, _refused);
      expect(scene.board.message?.kind, StatusMessageKind.failure);
      expect(scene.board.announced, [_refused]);
    });
  }

  test('a refusal of the form before does not let the one under way be asked '
      'twice', () async {
    final scene = await FormScene.of([]);
    await refuseWrites(scene.board.database, 'tasks');
    scene.form.setTitle('Podar');
    late final Future<TaskFormOutcome> before;
    final ahead = _reopenDuring(scene, () => before = scene.form.save());
    scene.form.setTitle('Regar');
    final after = scene.form.save();
    expect(after, isNot(same(before)));

    unawaited(before.then((_) => expect(scene.form.save(), same(after))));
    ahead.complete();

    expect(await before, TaskFormOutcome.refused);
    expect(await after, TaskFormOutcome.refused);
    expect(scene.state.failure, _refused);
  });

  test('a category created for the form before is not chosen in the '
      'other', () async {
    final scene = await FormScene.of([]);
    late final Future<bool> created;
    final ahead = _reopenDuring(
      scene,
      () => created = scene.form.createCategory('Jardim'),
    );
    final written = scene.state;
    ahead.complete();

    expect(await created, isTrue);
    expect(scene.state, written);
    await pumpEventQueue();
    expect(scene.categories.last.name, 'Jardim');
  });
}
